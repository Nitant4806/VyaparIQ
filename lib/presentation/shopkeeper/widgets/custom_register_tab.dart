import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/custom_register_model.dart';
import '../../../core/utils/data_sheet_csv.dart';
import '../../providers/shopkeeper_providers.dart';
import 'register_setup_dialog.dart';

const Color _excelGreen = Color(0xFF107C41);

/// True Excel-style Custom Daily Bill Register.
/// Example (Salon):
///   # | Time  | Hair Cut ₹300 | Hair Wash ₹100 | Disc ₹ | Kanubhai | Jayeshbhai | Pay | =Total ₹
///   1 | 10:15 |       1       |        1       |    0   |    1     |     0      | UPI |  ₹400
/// Tapping any service or staff cell toggles 0 ↔ 1 instantly, recalculates the
/// row total, best item, staff workload, and hourly rush live, and syncs directly
/// to Home Dashboard + Daily Analytics.
class CustomRegisterTab extends ConsumerStatefulWidget {
  final String businessId;
  final String? category;

  const CustomRegisterTab({
    super.key,
    required this.businessId,
    this.category,
  });

  @override
  ConsumerState<CustomRegisterTab> createState() => _CustomRegisterTabState();
}

class _CustomRegisterTabState extends ConsumerState<CustomRegisterTab> {
  RegisterSheetConfig? _config;
  List<RegisterRow> _rows = [];
  Map<String, String> _priorCustomers = {};
  DateTime _selectedDate = DateTime.now();
  bool _loading = true;
  bool _saving = false;
  bool _showLiveGraphs = true;
  bool _hasUnsaved = false;

  String get _isoDate {
    final d = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  String _nowTime() {
    final now = TimeOfDay.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  String _colLetter(final int index) {
    var n = index;
    var label = '';
    while (n >= 0) {
      label = String.fromCharCode(65 + (n % 26)) + label;
      n = (n ~/ 26) - 1;
    }
    return label;
  }

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    setState(() => _loading = true);
    var cfg = await RegisterLocalStore.loadConfig(widget.businessId, widget.category);
    final rows = await RegisterLocalStore.loadDayRows(widget.businessId, _isoDate);
    final prior = await RegisterLocalStore.loadPriorCustomers(
      widget.businessId,
      excludeIsoDate: _isoDate,
    );

    // Try hydrating cloud config/rows if migration 20270102000002 is live
    try {
      final client = Supabase.instance.client;
      if (!cfg.setupCompleted) {
        final cloudCfg = await client
            .from('business_sheet_configs')
            .select('config_json')
            .eq('business_id', widget.businessId)
            .maybeSingle();
        if (cloudCfg != null && cloudCfg['config_json'] is Map) {
          final parsed = RegisterSheetConfig.fromJson(
            Map<String, dynamic>.from(cloudCfg['config_json'] as Map),
          );
          if (parsed.items.isNotEmpty) {
            cfg = parsed;
            await RegisterLocalStore.saveConfig(widget.businessId, cfg);
          }
        }
      }
      if (rows.isEmpty) {
        final cloudDay = await client
            .from('custom_register_days')
            .select('rows_json')
            .eq('business_id', widget.businessId)
            .eq('register_date', _isoDate)
            .maybeSingle();
        if (cloudDay != null && cloudDay['rows_json'] is List) {
          final parsedRows = (cloudDay['rows_json'] as List)
              .whereType<Map<dynamic, dynamic>>()
              .map((final m) => RegisterRow.fromJson(Map<String, dynamic>.from(m)))
              .toList();
          if (parsedRows.isNotEmpty) {
            rows.addAll(parsedRows);
            await RegisterLocalStore.saveDayRows(widget.businessId, _isoDate, rows);
          }
        }
      }
    } catch (_) {
      // Pre-migration or offline — local store already works 100%
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _config = cfg;
      _priorCustomers = prior;
      _rows = rows.isNotEmpty
          ? rows
          : [RegisterRow(id: 'row_${DateTime.now().microsecondsSinceEpoch}', time: _nowTime())];
      _loading = false;
      _hasUnsaved = false;
    });

    // First-time prompt asking the shopkeeper what columns & staff they want!
    if (!cfg.setupCompleted && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((final _) => _openSetupWizard());
    }
  }

  Future<void> _openSetupWizard() async {
    final current = _config ?? RegisterSheetConfig.defaultForCategory(widget.category);
    final updated = await showRegisterSetupDialog(
      context: context,
      initialConfig: current,
      isSalon: (widget.category ?? '').toLowerCase() == 'salon',
      category: widget.category,
    );
    if (updated == null) {
      return;
    }
    setState(() => _config = updated);
    await RegisterLocalStore.saveConfig(widget.businessId, updated);
    try {
      await Supabase.instance.client.rpc(
        'save_sheet_config_rpc',
        params: {
          'p_business_id': widget.businessId,
          'p_config_json': updated.toJson(),
        },
      );
    } catch (_) {
      // Saved locally already; will sync when saving day
    }
    if (mounted) {
      final isRest = (widget.category ?? '').toLowerCase() == 'restaurant';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isRest
                ? 'Sheet columns saved! Tap any dish cell to enter quantity and calculate totals.'
                : 'Sheet columns saved! Tap any 0 cell to mark 1 and calculate totals.',
          ),
          backgroundColor: _excelGreen,
        ),
      );
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: now,
    );
    if (picked == null) {
      return;
    }
    setState(() => _selectedDate = picked);
    final rows = await RegisterLocalStore.loadDayRows(widget.businessId, _isoDate);
    final prior = await RegisterLocalStore.loadPriorCustomers(
      widget.businessId,
      excludeIsoDate: _isoDate,
    );
    if (mounted) {
      setState(() {
        _priorCustomers = prior;
        _rows = rows.isNotEmpty
            ? rows
            : [RegisterRow(id: 'row_${DateTime.now().microsecondsSinceEpoch}', time: _nowTime())];
        _hasUnsaved = false;
      });
    }
  }

  void _addRow() {
    setState(() {
      _rows.add(
        RegisterRow(
          id: 'row_${DateTime.now().microsecondsSinceEpoch}',
          time: _nowTime(),
        ),
      );
      _hasUnsaved = true;
    });
  }

  void _toggleItem(final RegisterRow row, final String itemId) {
    setState(() {
      final cur = row.itemQty[itemId] ?? 0;
      row.itemQty[itemId] = cur == 0 ? 1 : 0;
      _hasUnsaved = true;
    });
    _persistLocal();
  }

  Future<void> _editItemQty(final RegisterRow row, final RegisterColumn col) async {
    final val = await showDialog<int>(
      context: context,
      builder: (final _) => _QtyDialog(
        title: '${col.name} Qty',
        labelText: 'Quantity (₹${DataSheetCsv.formatPaisePlain(col.pricePaise)} each)',
        initialQty: row.itemQty[col.id] ?? 0,
      ),
    );
    if (val != null && mounted) {
      setState(() {
        row.itemQty[col.id] = val < 0 ? 0 : val;
        _hasUnsaved = true;
      });
      await _persistLocal();
    }
  }

  void _toggleStaff(final RegisterRow row, final String staffId) {
    setState(() {
      final cur = row.staffWorked[staffId] ?? 0;
      row.staffWorked[staffId] = cur == 0 ? 1 : 0;
      _hasUnsaved = true;
    });
    _persistLocal();
  }

  void _cyclePayment(final RegisterRow row) {
    setState(() {
      row.paymentMethod = switch (row.paymentMethod) {
        'upi' => 'cash',
        'cash' => 'card',
        _ => 'upi',
      };
      _hasUnsaved = true;
    });
    _persistLocal();
  }

  void _cycleChannel(final RegisterRow row) {
    setState(() {
      row.orderChannel = switch (row.orderChannel) {
        'dine_in' => 'takeaway',
        'takeaway' => 'delivery',
        _ => 'dine_in',
      };
      _hasUnsaved = true;
    });
    _persistLocal();
  }

  Future<void> _editDiscount(final RegisterRow row) async {
    final res = await showDialog<int>(
      context: context,
      builder: (final _) => _DiscountDialog(
        initialText: row.discountPaise > 0 ? DataSheetCsv.formatPaisePlain(row.discountPaise) : '',
      ),
    );
    if (res != null && mounted) {
      setState(() {
        row.discountPaise = res < 0 ? 0 : res;
        _hasUnsaved = true;
      });
      await _persistLocal();
    }
  }

  Future<void> _editCustomer(final RegisterRow row) async {
    // Collect known customers from prior days + current day for instant 1-tap selection
    final suggestions = <String, String>{..._priorCustomers};
    for (final r in _rows) {
      final norm = RegisterRow.normalizeCustomerKey(r.customerRef);
      if (norm.isNotEmpty) {
        suggestions[norm] = r.customerRef.trim();
      }
    }

    final result = await showDialog<String>(
      context: context,
      builder: (final _) => _CustomerDialog(
        initialCustomer: row.customerRef,
        suggestions: suggestions.values.take(8).toList(),
      ),
    );
    if (result != null && mounted) {
      setState(() {
        row.customerRef = result;
        _hasUnsaved = true;
      });
      await _persistLocal();
    }
  }

  Future<void> _editTime(final RegisterRow row) async {
    final parts = row.time.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts.isNotEmpty ? parts[0] : '') ?? 12,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '') ?? 0,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      setState(() {
        row.time =
            '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
        _hasUnsaved = true;
      });
      _persistLocal();
    }
  }

  Future<void> _persistLocal() async {
    await RegisterLocalStore.saveDayRows(widget.businessId, _isoDate, _rows);
  }

  Future<void> _saveAndSync() async {
    final cfg = _config;
    if (cfg == null || _saving) {
      return;
    }
    setState(() => _saving = true);
    await _persistLocal();
    await RegisterLocalStore.saveConfig(widget.businessId, cfg);

    final summary = RegisterDaySummary.compute(config: cfg, rows: _rows);
    final client = Supabase.instance.client;
    var syncedDetailed = false;
    String? errorMsg;

    // 1. Try full cloud sync RPC (updates transactions, line items, hourly rush, config!)
    try {
      await client.rpc(
        'sync_custom_register_day_rpc',
        params: {
          'p_business_id': widget.businessId,
          'p_register_date': _isoDate,
          'p_config_json': cfg.toJson(),
          'p_rows_json': _rows.map((final r) => r.toJson()).toList(),
        },
      );
      syncedDetailed = true;
    } on PostgrestException catch (e) {
      if (e.code != 'PGRST202' && e.code != '42883') {
        errorMsg = e.message;
      }
    } catch (_) {
      // Fallback to canonical daily summary RPC below
    }

    // 2. Fallback: push totals through live Phase 2 RPC so Home & Daily Analytics STILL update today!
    if (!syncedDetailed && errorMsg == null) {
      try {
        await client.rpc(
          'shopkeeper_upsert_daily_summary_rpc',
          params: {
            'p_business_id': widget.businessId,
            'p_summary_date': _isoDate,
            'p_total_sales_paise': summary.grossPaise,
            'p_total_orders': summary.billCount,
            'p_total_discounts_paise': summary.discountPaise,
            'p_total_refunds_paise': 0,
            'p_total_customers': summary.billCount,
          },
        );
      } on PostgrestException catch (e) {
        errorMsg = e.message;
      } catch (e) {
        errorMsg = 'Saved locally on device (offline). Will sync when online.';
      }
    }

    // Refresh Dashboard, Today's Daily Analytics & Analytics immediately!
    final targetDate = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
    await Future.wait([
      ref.read(shopkeeperDashboardProvider.notifier).refreshDashboard(widget.businessId),
      ref.read(dailyAnalyticsProvider.notifier).loadDailyAnalytics(
            businessId: widget.businessId,
            date: targetDate,
          ),
      ref.read(analyticsProvider.notifier).loadAnalytics(
            businessId: widget.businessId,
            startDate: targetDate.subtract(const Duration(days: 29)),
            endDate: targetDate,
          ),
    ]);

    if (mounted) {
      setState(() {
        _saving = false;
        _hasUnsaved = errorMsg != null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            errorMsg ??
                (syncedDetailed
                    ? 'Synced ${summary.billCount} bills (${CurrencyFormatter.formatPaise(summary.netPaise, showDecimals: false)}) — Dashboard, Items, Staff & Hourly Rush updated!'
                    : 'Saved ${summary.billCount} bills to Dashboard & Daily Summary! (Run 20270102000002 SQL to sync individual bills & hourly rush to cloud.)'),
          ),
          backgroundColor: errorMsg == null ? _excelGreen : AppColors.warning,
        ),
      );
    }
  }

  Future<void> _exportCsv() async {
    final cfg = _config;
    if (cfg == null) {
      return;
    }
    final csv = exportRegisterDayToCsv(
      isoDate: _isoDate,
      config: cfg,
      rows: _rows,
      includeChannel: (widget.category ?? '').toLowerCase() == 'restaurant',
    );
    final filename = 'register_$_isoDate.csv';
    await Clipboard.setData(ClipboardData(text: csv));
    if (!kIsWeb) {
      try {
        final dir = await getApplicationDocumentsDirectory();
        final file = File('${dir.path}/$filename');
        await file.writeAsString(csv, encoding: utf8);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Saved $filename & copied to clipboard.'), backgroundColor: _excelGreen),
          );
        }
        await OpenFilex.open(file.path);
        return;
      } catch (_) {}
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Excel CSV copied ($filename)!'), backgroundColor: _excelGreen),
      );
    }
  }

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cfg = _config;

    if (_loading || cfg == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final summary = RegisterDaySummary.compute(
      config: cfg,
      rows: _rows,
      previouslySeenCustomerKeys: _priorCustomers.keys.toSet(),
    );
    final borderColor = isDark ? const Color(0xFF2D394B) : const Color(0xFFD0D7DE);
    final headerBg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF3F4F6);

    final isRestaurant = (widget.category ?? '').toLowerCase() == 'restaurant';

    // Build column list: Time | Customer | (Type) | Item 1..N | Disc ₹ | Staff 1..M | Pay | =Total ₹ | Del
    var colIdx = 0;
    final totalWidth = 40.0 + // #
        66.0 + // Time
        122.0 + // Customer (Name/Phone)
        (isRestaurant ? 74.0 : 0.0) + // Order channel (Dine-in / Takeaway / Delivery)
        (cfg.items.length * 98.0) +
        78.0 + // Disc
        (cfg.staff.length * 88.0) +
        66.0 + // Pay
        92.0 + // Total
        44.0; // Del

    return Column(
      children: [
        // 1. Compact Toolbar: Date | Columns | Graphs | Export | Save
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(bottom: BorderSide(color: borderColor)),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_rounded, size: 15),
                    label: Text(_isoDate, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    onPressed: _openSetupWizard,
                    icon: const Icon(Icons.view_column_rounded, size: 16, color: _excelGreen),
                    label: const Text('Columns', style: TextStyle(fontSize: 12, color: _excelGreen, fontWeight: FontWeight.w700)),
                  ),
                  IconButton(
                    tooltip: _showLiveGraphs ? 'Hide live analysis' : 'Show live analysis',
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      _showLiveGraphs ? Icons.bar_chart_rounded : Icons.bar_chart_outlined,
                      color: _excelGreen,
                    ),
                    onPressed: () => setState(() => _showLiveGraphs = !_showLiveGraphs),
                  ),
                  IconButton(
                    tooltip: 'Export Excel CSV',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.download_rounded, size: 20),
                    onPressed: _exportCsv,
                  ),
                ],
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _hasUnsaved ? _excelGreen : AppColors.primaryTeal,
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                onPressed: _saving ? null : _saveAndSync,
                icon: _saving
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.cloud_done_rounded, size: 16),
                label: Text(
                  _saving ? 'Syncing…' : (_hasUnsaved ? 'Save & Sync' : 'Synced'),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),

        // 2. Live Insights & Graphs (Updates INSTANTLY on every single tap!)
        if (_showLiveGraphs)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0E2218) : const Color(0xFFEBF7EF),
              border: Border(bottom: BorderSide(color: borderColor)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 14,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Total: ${CurrencyFormatter.formatPaise(summary.netPaise, showDecimals: false)}',
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900, color: _excelGreen),
                    ),
                    Text('${summary.billCount} bills · Avg ${CurrencyFormatter.formatPaise(summary.aovPaise, showDecimals: false)}', style: theme.textTheme.bodySmall),
                    if (summary.topItem != null)
                      _InsightChip(
                        icon: Icons.star_rounded,
                        color: AppColors.warning,
                        text: 'Best: ${summary.topItem!.name} (${summary.topItem!.qty}x)',
                      ),
                    if (summary.topStaff != null &&
                        summary.lowestStaff != null &&
                        summary.lowestStaff!.staffId != summary.topStaff!.staffId &&
                        summary.topStaff!.billsServed == summary.lowestStaff!.billsServed)
                      _InsightChip(
                        icon: Icons.balance_rounded,
                        color: AppColors.primaryTeal,
                        text: 'Tied: ${summary.topStaff!.billsServed} bill(s) each',
                      )
                    else ...[
                      if (summary.topStaff != null)
                        _InsightChip(
                          icon: Icons.person_rounded,
                          color: _excelGreen,
                          text: 'More work: ${summary.topStaff!.name} (${summary.topStaff!.billsServed})',
                        ),
                      if (summary.lowestStaff != null &&
                          summary.topStaff != null &&
                          summary.lowestStaff!.staffId != summary.topStaff!.staffId)
                        _InsightChip(
                          icon: Icons.trending_down_rounded,
                          color: AppColors.info,
                          text: 'Less: ${summary.lowestStaff!.name} (${summary.lowestStaff!.billsServed})',
                        ),
                    ],
                    if (summary.peakHour != null)
                      _InsightChip(
                        icon: Icons.schedule_rounded,
                        color: AppColors.accentViolet,
                        text: 'Peak: ${RegisterDaySummary.formatHour(summary.peakHour!)}',
                      ),
                    if (summary.newCustomers > 0 || summary.returningCustomers > 0)
                      _InsightChip(
                        icon: Icons.repeat_rounded,
                        color: AppColors.primaryTeal,
                        text: 'New: ${summary.newCustomers} · Ret: ${summary.returningCustomers} (${summary.repeatRatePercent.toStringAsFixed(0)}%)',
                      ),
                    TextButton(
                      style: TextButton.styleFrom(visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 6)),
                      onPressed: () => context.go('/shopkeeper/daily-analytics?date=$_isoDate'),
                      child: const Text('Full Day Report →', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                if (summary.billCount > 0) ...[
                  const SizedBox(height: 6),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        // Hourly rush mini bar chart
                        if (summary.hourlyBills.isNotEmpty)
                          _MiniBarCard(
                            title: 'Hourly Rush (bills)',
                            entries: (summary.hourlyBills.entries.toList()..sort((final a, final b) => a.key.compareTo(b.key)))
                                .map((final e) => MapEntry(RegisterDaySummary.formatHour(e.key), e.value.toDouble()))
                                .toList(),
                            color: AppColors.accentViolet,
                          ),
                        const SizedBox(width: 8),
                        // Staff workload bars
                        if (summary.staffStats.isNotEmpty)
                          _MiniBarCard(
                            title: 'Staff Workload (bills)',
                            entries: summary.staffStats
                                .map((final s) => MapEntry(s.name, s.billsServed.toDouble()))
                                .toList(),
                            color: _excelGreen,
                          ),
                        const SizedBox(width: 8),
                        // Best service/item bars
                        _MiniBarCard(
                          title: isRestaurant ? 'Top Dishes (₹)' : 'Top Items (₹)',
                          entries: summary.itemStats
                              .where((final i) => i.revenuePaise > 0)
                              .take(5)
                              .map((final i) => MapEntry(i.name, i.revenuePaise / 100.0))
                              .toList(),
                          color: AppColors.primaryTeal,
                        ),
                        if (isRestaurant && summary.channelMixPaise.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          _MiniBarCard(
                            title: 'Order Channels (₹)',
                            entries: (summary.channelMixPaise.entries.toList()
                                  ..sort((final a, final b) => b.value.compareTo(a.value)))
                                .map(
                                  (final e) => MapEntry(
                                    RegisterDaySummary.formatChannel(e.key),
                                    e.value / 100.0,
                                  ),
                                )
                                .toList(),
                            color: AppColors.warning,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

        // 3. Quick tip bar
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          color: headerBg,
          child: Row(
            children: [
              const Icon(Icons.touch_app_rounded, size: 14, color: _excelGreen),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  isRestaurant
                      ? 'Tap any dish to enter quantity • Tap a waiter to mark served (✓). Row Total updates instantly!'
                      : 'Tap any 0 cell → turns 1 (long-press item for qty 2, 3…). Row Total updates instantly!',
                  style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 8)),
                onPressed: _addRow,
                icon: const Icon(Icons.add_rounded, size: 16, color: _excelGreen),
                label: const Text('Add Row', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: _excelGreen)),
              ),
            ],
          ),
        ),

        // 4. Exact Excel Grid (A/B/C headers + 1/2/3 rows + sticky totals!)
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: totalWidth,
              child: Column(
                children: [
                  // Letter Row (A, B, C, D...)
                  Container(
                    height: 22,
                    color: headerBg,
                    child: Row(
                      children: [
                        _hdrBox('', 40, borderColor),
                        _hdrBox(_colLetter(colIdx++), 66, borderColor),
                        _hdrBox(_colLetter(colIdx++), 122, borderColor),
                        if (isRestaurant) _hdrBox(_colLetter(colIdx++), 74, borderColor),
                        ...cfg.items.map((final _) => _hdrBox(_colLetter(colIdx++), 98, borderColor)),
                        _hdrBox(_colLetter(colIdx++), 78, borderColor),
                        ...cfg.staff.map((final _) => _hdrBox(_colLetter(colIdx++), 88, borderColor)),
                        _hdrBox(_colLetter(colIdx++), 66, borderColor),
                        _hdrBox(_colLetter(colIdx++), 92, borderColor, color: _excelGreen),
                        _hdrBox('', 44, borderColor),
                      ],
                    ),
                  ),
                  // Column Titles + Prices
                  Container(
                    height: 44,
                    color: headerBg,
                    child: Row(
                      children: [
                        _titleBox('#', null, 40, borderColor),
                        _titleBox('Time', 'rush', 66, borderColor),
                        _titleBox('Customer', 'name/ph', 122, borderColor),
                        if (isRestaurant) _titleBox('Type', 'tap', 74, borderColor),
                        ...cfg.items.map(
                          (final c) => _titleBox(
                            c.name,
                            CurrencyFormatter.formatPaise(c.pricePaise, showDecimals: false),
                            98,
                            borderColor,
                          ),
                        ),
                        _titleBox('Disc (₹)', 'minus', 78, borderColor),
                        ...cfg.staff.map(
                          (final s) => _titleBox(
                            s.name,
                            isRestaurant ? 'served' : '0 / 1',
                            88,
                            borderColor,
                          ),
                        ),
                        _titleBox('Pay', 'tap', 66, borderColor),
                        _titleBox('Total (₹)', 'fx auto', 92, borderColor, highlight: true),
                        _titleBox('', null, 44, borderColor),
                      ],
                    ),
                  ),
                  // Data Rows
                  Expanded(
                    child: ListView.builder(
                      itemCount: _rows.length,
                      itemBuilder: (final ctx, final idx) {
                        final r = _rows[idx];
                        final net = r.netPaise(cfg.items);
                        return Container(
                          height: 42,
                          color: idx.isOdd ? theme.colorScheme.surfaceContainerLowest : theme.colorScheme.surface,
                          child: Row(
                            children: [
                              // Row #
                              Container(
                                width: 40,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: headerBg,
                                  border: Border(right: BorderSide(color: borderColor), bottom: BorderSide(color: borderColor)),
                                ),
                                child: Text('${idx + 1}', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                              ),
                              // Time
                              InkWell(
                                onTap: () => _editTime(r),
                                child: _cellBox(r.time, 66, borderColor, align: Alignment.center),
                              ),
                              // Optional Customer Name / Phone (auto New / Returning ★)
                              Builder(builder: (final _) {
                                final norm = RegisterRow.normalizeCustomerKey(r.customerRef);
                                final isKnown = norm.isNotEmpty &&
                                    (_priorCustomers.containsKey(norm) ||
                                        _rows.indexWhere((final x) => RegisterRow.normalizeCustomerKey(x.customerRef) == norm) < idx);
                                final display = norm.isEmpty
                                    ? 'Guest'
                                    : (isKnown ? '${r.customerRef} ★' : r.customerRef);
                                return InkWell(
                                  onTap: () => _editCustomer(r),
                                  child: _cellBox(
                                    display,
                                    122,
                                    borderColor,
                                    bold: isKnown,
                                    textColor: norm.isEmpty
                                        ? theme.colorScheme.onSurfaceVariant
                                        : (isKnown ? AppColors.warning : AppColors.primaryTeal),
                                  ),
                                );
                              }),
                              // Restaurant-only Order Channel toggle (Dine-in / Takeaway / Delivery)
                              if (isRestaurant)
                                InkWell(
                                  onTap: () => _cycleChannel(r),
                                  child: _cellBox(
                                    switch (r.orderChannel) {
                                      'takeaway' => 'TAKE',
                                      'delivery' => 'DELIV',
                                      _ => 'DINE',
                                    },
                                    74,
                                    borderColor,
                                    align: Alignment.center,
                                    bold: true,
                                    textColor: switch (r.orderChannel) {
                                      'takeaway' => AppColors.warning,
                                      'delivery' => AppColors.accentViolet,
                                      _ => AppColors.primaryTeal,
                                    },
                                  ),
                                ),
                              // Item cells (Restaurant: tap directly for qty, no 0/1; Salon/Cafe: tap toggles 0/1, long-press for qty)
                              ...cfg.items.map((final c) {
                                final q = r.itemQty[c.id] ?? 0;
                                return InkWell(
                                  onTap: () => isRestaurant ? _editItemQty(r, c) : _toggleItem(r, c.id),
                                  onLongPress: () => _editItemQty(r, c),
                                  child: Container(
                                    width: 98,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: q > 0 ? _excelGreen.withValues(alpha: 0.16) : null,
                                      border: Border(
                                        right: BorderSide(color: borderColor),
                                        bottom: BorderSide(color: borderColor),
                                      ),
                                    ),
                                    child: Text(
                                      isRestaurant ? (q > 0 ? '${q}x' : '—') : '$q',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: q > 0 ? FontWeight.w900 : FontWeight.w400,
                                        color: q > 0
                                            ? _excelGreen
                                            : theme.colorScheme.onSurfaceVariant
                                                .withValues(alpha: isRestaurant ? 0.45 : 1.0),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                              // Discount ₹
                              InkWell(
                                onTap: () => _editDiscount(r),
                                child: _cellBox(
                                  r.discountPaise > 0
                                      ? DataSheetCsv.formatPaisePlain(r.discountPaise)
                                      : (isRestaurant ? '—' : '0'),
                                  78,
                                  borderColor,
                                  align: Alignment.centerRight,
                                  textColor: r.discountPaise > 0 ? AppColors.danger : null,
                                ),
                              ),
                              // Staff cells (Restaurant: ✓ / —, Salon/Cafe: 1 / 0)
                              ...cfg.staff.map((final s) {
                                final worked = (r.staffWorked[s.id] ?? 0) > 0;
                                return InkWell(
                                  onTap: () => _toggleStaff(r, s.id),
                                  child: Container(
                                    width: 88,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: worked ? AppColors.primaryTeal.withValues(alpha: 0.18) : null,
                                      border: Border(
                                        right: BorderSide(color: borderColor),
                                        bottom: BorderSide(color: borderColor),
                                      ),
                                    ),
                                    child: isRestaurant
                                        ? (worked
                                            ? const Icon(
                                                Icons.check_rounded,
                                                size: 18,
                                                color: AppColors.primaryTeal,
                                              )
                                            : Text(
                                                '—',
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: theme.colorScheme.onSurfaceVariant
                                                      .withValues(alpha: 0.45),
                                                ),
                                              ))
                                        : Text(
                                            worked ? '1' : '0',
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: worked ? FontWeight.w900 : FontWeight.w400,
                                              color: worked
                                                  ? AppColors.primaryTeal
                                                  : theme.colorScheme.onSurfaceVariant,
                                            ),
                                          ),
                                  ),
                                );
                              }),
                              // Payment toggle
                              InkWell(
                                onTap: () => _cyclePayment(r),
                                child: _cellBox(
                                  r.paymentMethod.toUpperCase(),
                                  66,
                                  borderColor,
                                  align: Alignment.center,
                                  bold: true,
                                ),
                              ),
                              // Auto-calculated Row Total!
                              Container(
                                width: 92,
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                alignment: Alignment.centerRight,
                                decoration: BoxDecoration(
                                  color: net > 0 ? _excelGreen.withValues(alpha: 0.08) : null,
                                  border: Border(
                                    right: BorderSide(color: borderColor),
                                    bottom: BorderSide(color: borderColor),
                                  ),
                                ),
                                child: Text(
                                  CurrencyFormatter.formatPaise(net, showDecimals: false),
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w900,
                                    color: _excelGreen,
                                  ),
                                ),
                              ),
                              // Delete Row
                              Container(
                                width: 44,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  border: Border(right: BorderSide(color: borderColor), bottom: BorderSide(color: borderColor)),
                                ),
                                child: IconButton(
                                  padding: EdgeInsets.zero,
                                  icon: const Icon(Icons.close_rounded, size: 16, color: AppColors.danger),
                                  onPressed: () {
                                    setState(() {
                                      _rows.removeAt(idx);
                                      if (_rows.isEmpty) {
                                        _rows.add(RegisterRow(id: 'row_${DateTime.now().microsecondsSinceEpoch}', time: _nowTime()));
                                      }
                                      _hasUnsaved = true;
                                    });
                                    _persistLocal();
                                  },
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  // Pinned Totals Footer Row
                  Container(
                    height: 40,
                    color: headerBg,
                    child: Row(
                      children: [
                        _footerBox('Σ', 40, borderColor),
                        _footerBox('${summary.billCount}', 66, borderColor),
                        _footerBox(
                          (summary.newCustomers + summary.returningCustomers) > 0
                              ? '${summary.returningCustomers}★ / ${summary.newCustomers}N'
                              : '${summary.guestBills}G',
                          122,
                          borderColor,
                        ),
                        if (isRestaurant)
                          _footerBox(
                            summary.topChannel != null
                                ? RegisterDaySummary.formatChannel(summary.topChannel!)
                                : '—',
                            74,
                            borderColor,
                          ),
                        ...cfg.items.map((final c) {
                          final st = summary.itemStats.firstWhere(
                            (final e) => e.itemId == c.id,
                            orElse: () => ItemStat(itemId: c.id, name: c.name, qty: 0, revenuePaise: 0),
                          );
                          return _footerBox('${st.qty}x', 98, borderColor);
                        }),
                        _footerBox(
                          CurrencyFormatter.formatPaise(summary.discountPaise, showDecimals: false),
                          78,
                          borderColor,
                          align: Alignment.centerRight,
                        ),
                        ...cfg.staff.map((final s) {
                          final st = summary.staffStats.firstWhere(
                            (final e) => e.staffId == s.id,
                            orElse: () => StaffStat(staffId: s.id, name: s.name, billsServed: 0, attributedRevenuePaise: 0),
                          );
                          return _footerBox('${st.billsServed} bill', 88, borderColor);
                        }),
                        _footerBox('—', 66, borderColor),
                        _footerBox(
                          CurrencyFormatter.formatPaise(summary.netPaise, showDecimals: false),
                          92,
                          borderColor,
                          align: Alignment.centerRight,
                          highlight: true,
                        ),
                        _footerBox('', 44, borderColor),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _hdrBox(final String text, final double w, final Color border, {final Color? color}) =>
      Container(
        width: w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: border), bottom: BorderSide(color: border)),
        ),
        child: Text(text, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: color)),
      );

  Widget _titleBox(final String title, final String? sub, final double w, final Color border, {final bool highlight = false}) =>
      Container(
        width: w,
        padding: const EdgeInsets.symmetric(horizontal: 5),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: border), bottom: BorderSide(color: border, width: 1.5)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.2,
                fontWeight: FontWeight.w800,
                color: highlight ? _excelGreen : null,
              ),
            ),
            if (sub != null)
              Text(
                sub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  color: highlight ? _excelGreen : Colors.grey,
                ),
              ),
          ],
        ),
      );

  Widget _cellBox(
    final String text,
    final double w,
    final Color border, {
    final Alignment align = Alignment.centerLeft,
    final Color? textColor,
    final bool bold = false,
  }) =>
      Container(
        width: w,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        alignment: align,
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: border), bottom: BorderSide(color: border)),
        ),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11.8,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            color: textColor,
          ),
        ),
      );

  Widget _footerBox(
    final String text,
    final double w,
    final Color border, {
    final Alignment align = Alignment.center,
    final bool highlight = false,
  }) =>
      Container(
        width: w,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        alignment: align,
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: border, width: 1.5), right: BorderSide(color: border)),
        ),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11.8,
            fontWeight: FontWeight.w900,
            color: highlight ? _excelGreen : null,
          ),
        ),
      );
}

class _InsightChip extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _InsightChip({
    required this.icon,
    required this.color,
    required this.text,
  });

  @override
  Widget build(final BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}

class _MiniBarCard extends StatelessWidget {
  final String title;
  final List<MapEntry<String, double>> entries;
  final Color color;

  const _MiniBarCard({
    required this.title,
    required this.entries,
    required this.color,
  });

  @override
  Widget build(final BuildContext context) {
    if (entries.isEmpty) {
      return const SizedBox.shrink();
    }
    final maxVal = entries.map((final e) => e.value).fold<double>(1, (final a, final b) => b > a ? b : a);
    final theme = Theme.of(context);
    return Container(
      width: 210,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          ...entries.take(4).map((final e) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(
                children: [
                  SizedBox(
                    width: 68,
                    child: Text(e.key, style: const TextStyle(fontSize: 10), overflow: TextOverflow.ellipsis),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: (e.value / maxVal).clamp(0.0, 1.0),
                        minHeight: 7,
                        backgroundColor: color.withValues(alpha: 0.12),
                        color: color,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    e.value >= 100 ? e.value.round().toString() : e.value.toStringAsFixed(0),
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _QtyDialog extends StatefulWidget {
  final String title;
  final String labelText;
  final int initialQty;

  const _QtyDialog({
    required this.title,
    required this.labelText,
    required this.initialQty,
  });

  @override
  State<_QtyDialog> createState() => _QtyDialogState();
}

class _QtyDialogState extends State<_QtyDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: '${widget.initialQty}');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _ctrl,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: widget.labelText),
            onSubmitted: (final s) => Navigator.pop(context, int.tryParse(s.trim()) ?? 0),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [1, 2, 3, 4, 5, 6]
                .map(
                  (final q) => ActionChip(
                    label: Text('${q}x', style: const TextStyle(fontWeight: FontWeight.w700)),
                    onPressed: () => Navigator.pop(context, q),
                  ),
                )
                .toList(),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, 0), child: const Text('Clear')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: _excelGreen),
          onPressed: () => Navigator.pop(context, int.tryParse(_ctrl.text.trim()) ?? 0),
          child: const Text('OK'),
        ),
      ],
    );
  }
}

class _DiscountDialog extends StatefulWidget {
  final String initialText;

  const _DiscountDialog({required this.initialText});

  @override
  State<_DiscountDialog> createState() => _DiscountDialogState();
}

class _DiscountDialogState extends State<_DiscountDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    return AlertDialog(
      title: const Text('Discount (₹)'),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(prefixText: '₹', hintText: '0'),
        onSubmitted: (final s) => Navigator.pop(context, DataSheetCsv.parseRupeesToPaise(s) ?? 0),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, 0), child: const Text('Clear')),
        FilledButton(
          onPressed: () => Navigator.pop(context, DataSheetCsv.parseRupeesToPaise(_ctrl.text) ?? 0),
          child: const Text('OK'),
        ),
      ],
    );
  }
}

class _CustomerDialog extends StatefulWidget {
  final String initialCustomer;
  final List<String> suggestions;

  const _CustomerDialog({
    required this.initialCustomer,
    required this.suggestions,
  });

  @override
  State<_CustomerDialog> createState() => _CustomerDialogState();
}

class _CustomerDialogState extends State<_CustomerDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialCustomer);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    return AlertDialog(
      title: const Text('Customer (Optional)'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _ctrl,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Name or 10-digit Phone',
                hintText: 'e.g. Rahul or 9876543210',
                helperText: 'Leave blank for Guest • Same phone/name = Returning ★',
              ),
              onSubmitted: (final s) => Navigator.pop(context, s.trim()),
            ),
            if (widget.suggestions.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Quick pick (returning customer):',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: widget.suggestions.map((final label) {
                  return ActionChip(
                    label: Text(label, style: const TextStyle(fontSize: 11.5)),
                    avatar: const Icon(Icons.star_rounded, size: 14, color: AppColors.warning),
                    onPressed: () => Navigator.pop(context, label),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, ''), child: const Text('Guest')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: _excelGreen),
          onPressed: () => Navigator.pop(context, _ctrl.text.trim()),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
