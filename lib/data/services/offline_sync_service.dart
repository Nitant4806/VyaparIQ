import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Lightweight offline queue for manual daily-summary entries entered while
/// network connectivity is unavailable. Flushes idempotently via
/// `shopkeeper_upsert_daily_summary_rpc` when online.
class OfflineSyncService {
  OfflineSyncService._();

  static const String _storageKey = 'vyapariq_offline_daily_queue_v1';

  static Future<List<Map<String, dynamic>>> getQueuedEntries(
    final String businessId,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .where((final item) => item['business_id'] == businessId)
          .toList();
    } on Exception catch (_) {
      return [];
    }
  }

  static Future<int> getPendingCount(final String businessId) async {
    final entries = await getQueuedEntries(businessId);
    return entries.length;
  }

  static Future<void> enqueueDailySummary(
    final Map<String, dynamic> entry,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    final all = <Map<String, dynamic>>[];
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      all.addAll(decoded.whereType<Map<String, dynamic>>());
    }
    // Deduplicate by (business_id, p_summary_date) keeping latest edit
    all.removeWhere(
      (final e) =>
          e['business_id'] == entry['business_id'] &&
          e['p_summary_date'] == entry['p_summary_date'],
    );
    all.add(entry);
    await prefs.setString(_storageKey, jsonEncode(all));
  }

  /// Attempts to flush queued entries for [businessId]. Returns count synced.
  static Future<int> flushQueue(final String businessId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return 0;

    final all = (jsonDecode(raw) as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .toList();
    final remaining = <Map<String, dynamic>>[];
    var synced = 0;

    for (final entry in all) {
      if (entry['business_id'] != businessId) {
        remaining.add(entry);
        continue;
      }
      try {
        await Supabase.instance.client.rpc(
          'shopkeeper_upsert_daily_summary_rpc',
          params: {
            'p_business_id': entry['business_id'],
            'p_summary_date': entry['p_summary_date'],
            'p_total_sales_paise': entry['p_total_sales_paise'],
            'p_total_orders': entry['p_total_orders'],
            'p_total_discounts_paise': entry['p_total_discounts_paise'] ?? 0,
            'p_total_refunds_paise': entry['p_total_refunds_paise'] ?? 0,
            'p_total_customers': entry['p_total_customers'],
          },
        );
        synced++;
      } on Exception catch (_) {
        remaining.add(entry);
      }
    }

    await prefs.setString(_storageKey, jsonEncode(remaining));
    return synced;
  }
}
