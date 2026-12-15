import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/errors/app_exceptions.dart';
import '../../core/errors/failure.dart';
import '../models/analytics_model.dart';
import '../models/transaction_model.dart';

abstract class TransactionRepository {
  Future<Result<List<TransactionModel>>> getTransactions({
    required final String businessId,
    final DateTime? startDate,
    final DateTime? endDate,
    final int? limit,
    final int? offset,
  });
  
  Future<Result<TransactionModel>> getTransactionById(final String id);
  Future<Result<TransactionModel>> createTransaction(final TransactionModel transaction);
  Future<Result<TransactionModel>> updateTransaction(final String id, final Map<String, dynamic> updates);
  Future<Result<void>> deleteTransaction(final String id);
  Future<Result<List<TransactionModel>>> getTransactionsByDate(final String businessId, final DateTime date);
  Future<Result<int>> getTransactionCount(final String businessId, {final DateTime? startDate, final DateTime? endDate});
  Future<Result<DailySummaryModel>> getDailySummary(final String businessId, final DateTime date);
  Future<Result<List<DailySummaryModel>>> getDailySummaries({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
  });
  Future<Result<void>> recalculateDailySummary(final String businessId, final DateTime date);
  Future<Result<void>> recalculateAllSummaries(final String businessId);
}

class TransactionRepositoryImpl implements TransactionRepository {
  final SupabaseClient _client;
  
  TransactionRepositoryImpl(this._client);
  
  @override
  Future<Result<List<TransactionModel>>> getTransactions({
    required final String businessId,
    final DateTime? startDate,
    final DateTime? endDate,
    final int? limit,
    final int? offset,
  }) async {
    return runCatching(() async {
      var query = _client
          .from('sales_transactions')
          .select('''
            *,
            items:sales_items(*)
          ''')
          .eq('business_id', businessId);
      
      if (startDate != null) {
        query = query.gte('transaction_date', startDate.toIso8601String().split('T').first);
      }
      if (endDate != null) {
        query = query.lte('transaction_date', endDate.toIso8601String().split('T').first);
      }
      
      var transform = query
          .order('transaction_date', ascending: false)
          .order('created_at', ascending: false);

      if (offset != null) {
        transform = transform.range(offset, offset + (limit ?? 20) - 1);
      } else if (limit != null) {
        transform = transform.limit(limit);
      }

      final response = await transform;
      return response.map((final json) => TransactionModel.fromJson(_mapTransactionJson(json))).toList();
    });
  }

  @override
  Future<Result<TransactionModel>> getTransactionById(final String id) async {
    return runCatching(() async {
      final response = await _client
          .from('sales_transactions')
          .select('''
            *,
            items:sales_items(*)
          ''')
          .eq('id', id)
          .maybeSingle();

      if (response == null) {
        throw const DataNotFoundException();
      }

      return TransactionModel.fromJson(_mapTransactionJson(response));
    });
  }

  @override
  Future<Result<TransactionModel>> createTransaction(final TransactionModel transaction) async {
    return runCatching(() async {
      final transactionData = _transactionToRow(transaction)
        ..remove('id')
        ..remove('created_at')
        ..remove('updated_at');

      final response = await _client
          .from('sales_transactions')
          .insert(transactionData)
          .select()
          .single();

      // Insert items
      if (transaction.items != null && transaction.items!.isNotEmpty) {
        final itemsData = transaction.items!.map((final item) {
          final row = _itemToRow(item)
            ..remove('id')
            ..remove('created_at');
          return {
            ...row,
            'transaction_id': response['id'],
            'business_id': transaction.businessId,
          };
        }).toList();

        await _client.from('sales_items').insert(itemsData);
      }

      return TransactionModel.fromJson(_mapTransactionJson(response));
    });
  }
  
  @override
  Future<Result<TransactionModel>> updateTransaction(final String id, final Map<String, dynamic> updates) async {
    return runCatching(() async {
      updates['updated_at'] = DateTime.now().toIso8601String();
      
      final response = await _client
          .from('sales_transactions')
          .update(updates)
          .eq('id', id)
          .select()
          .single();
      
      return TransactionModel.fromJson(_mapTransactionJson(response));
    });
  }
  
  @override
  Future<Result<void>> deleteTransaction(final String id) async {
    return runCatching(() async {
      await _client.from('sales_transactions').delete().eq('id', id);
    });
  }
  
  @override
  Future<Result<List<TransactionModel>>> getTransactionsByDate(final String businessId, final DateTime date) async {
    return runCatching(() async {
      final dateStr = date.toIso8601String().split('T').first;
      
      final response = await _client
          .from('sales_transactions')
          .select('''
            *,
            items:sales_items(*)
          ''')
          .eq('business_id', businessId)
          .eq('transaction_date', dateStr)
          .order('created_at', ascending: false);
      
      return response.map((final json) => TransactionModel.fromJson(_mapTransactionJson(json))).toList();
    });
  }

  @override
  Future<Result<int>> getTransactionCount(final String businessId, {final DateTime? startDate, final DateTime? endDate}) async {
    return runCatching(() async {
      var query = _client
          .from('sales_transactions')
          .select('id')
          .eq('business_id', businessId);
      
      if (startDate != null) {
        query = query.gte('transaction_date', startDate.toIso8601String().split('T').first);
      }
      if (endDate != null) {
        query = query.lte('transaction_date', endDate.toIso8601String().split('T').first);
      }
      
      final response = await query;
      return response.length;
    });
  }
  
  @override
  Future<Result<DailySummaryModel>> getDailySummary(final String businessId, final DateTime date) async {
    return runCatching(() async {
      final dateStr = date.toIso8601String().split('T').first;

      final response = await _client
          .from('daily_summaries')
          .select()
          .eq('business_id', businessId)
          .eq('summary_date', dateStr)
          .maybeSingle();

      if (response == null) {
        // Compute read-only summary in memory from sales_transactions without
        // writing to daily_summaries (which is admin-only under RLS).
        final transactions = await _client
            .from('sales_transactions')
            .select('transaction_reference, gross_amount_paise, discount_paise, refund_paise, net_amount_paise')
            .eq('business_id', businessId)
            .eq('transaction_date', dateStr);

        var totalSales = 0;
        var totalDiscounts = 0;
        var totalRefunds = 0;
        var netSales = 0;
        final uniqueRefs = <String>{};

        for (final t in transactions) {
          totalSales += (t['gross_amount_paise'] as int?) ?? 0;
          totalDiscounts += (t['discount_paise'] as int?) ?? 0;
          totalRefunds += (t['refund_paise'] as int?) ?? 0;
          netSales += (t['net_amount_paise'] as int?) ?? 0;
          final ref = t['transaction_reference'] as String?;
          if (ref != null && ref.isNotEmpty) uniqueRefs.add(ref);
        }

        final totalOrders = uniqueRefs.isNotEmpty ? uniqueRefs.length : transactions.length;
        return DailySummaryModel(
          id: '',
          businessId: businessId,
          summaryDate: date,
          totalSalesPaise: totalSales,
          totalOrders: totalOrders,
          totalDiscountsPaise: totalDiscounts,
          totalRefundsPaise: totalRefunds,
          netSalesPaise: netSales,
          dataCompleteness: totalOrders > 0 ? 'complete' : 'partial',
          calculatedAt: DateTime.now(),
        );
      }

      return _mapDailySummaryJson(response);
    });
  }

  @override
  Future<Result<List<DailySummaryModel>>> getDailySummaries({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
  }) async {
    return runCatching(() async {
      final startStr = startDate.toIso8601String().split('T').first;
      final endStr = endDate.toIso8601String().split('T').first;

      final response = await _client
          .from('daily_summaries')
          .select()
          .eq('business_id', businessId)
          .gte('summary_date', startStr)
          .lte('summary_date', endStr)
          .order('summary_date', ascending: true);

      return response.map(_mapDailySummaryJson).toList();
    });
  }
  
  @override
  Future<Result<void>> recalculateDailySummary(final String businessId, final DateTime date) async {
    return runCatching(() async {
      final dateStr = date.toIso8601String().split('T').first;

      // Prefer atomic server-side SQL RPC when hardening migration is applied
      try {
        await _client.rpc(
          'recalculate_daily_summary_rpc',
          params: {'p_business_id': businessId, 'p_summary_date': dateStr},
        );
        return;
      } on PostgrestException catch (_) {
        // Fallback when running against baseline schema before Migration 4
      }

      final transactions = await _client
          .from('sales_transactions')
          .select('transaction_reference, gross_amount_paise, discount_paise, refund_paise, net_amount_paise')
          .eq('business_id', businessId)
          .eq('transaction_date', dateStr);

      int totalSales = 0;
      int totalDiscounts = 0;
      int totalRefunds = 0;
      int netSales = 0;
      final uniqueRefs = <String>{};

      for (final t in transactions) {
        totalSales += t['gross_amount_paise'] as int;
        totalDiscounts += (t['discount_paise'] as int?) ?? 0;
        totalRefunds += (t['refund_paise'] as int?) ?? 0;
        netSales += (t['net_amount_paise'] as int?) ?? 0;
        final ref = t['transaction_reference'] as String?;
        if (ref != null && ref.isNotEmpty) uniqueRefs.add(ref);
      }

      final totalOrders = uniqueRefs.isNotEmpty ? uniqueRefs.length : transactions.length;
      final aov = totalOrders > 0 ? netSales ~/ totalOrders : 0;

      final summaryData = {
        'business_id': businessId,
        'summary_date': dateStr,
        'total_sales_paise': totalSales,
        'total_orders': totalOrders,
        'average_order_value_paise': aov,
        'total_discounts_paise': totalDiscounts,
        'total_refunds_paise': totalRefunds,
        'net_sales_paise': netSales,
        'total_customers': null,
        'data_completeness': totalOrders > 0 ? 'complete' : 'partial',
        'calculated_at': DateTime.now().toIso8601String(),
      };

      await _client.from('daily_summaries').upsert(
            summaryData,
            onConflict: 'business_id,summary_date',
          );
    });
  }

  @override
  Future<Result<void>> recalculateAllSummaries(final String businessId) async {
    return runCatching(() async {
      try {
        await _client.rpc(
          'recalculate_all_summaries_rpc',
          params: {'p_business_id': businessId},
        );
        return;
      } on PostgrestException catch (_) {
        // Fallback when running against baseline schema before Migration 4
      }

      final datesResult = await _client
          .from('sales_transactions')
          .select('transaction_date')
          .eq('business_id', businessId);

      final dates = datesResult
          .map((final t) => DateTime.parse(t['transaction_date'] as String))
          .toSet()
          .toList();

      for (final date in dates) {
        await recalculateDailySummary(businessId, date);
      }
    });
  }
  
  Map<String, dynamic> _mapTransactionJson(final Map<String, dynamic> json) {
    final mapped = Map<String, dynamic>.from(json);
    final nowIso = DateTime.now().toIso8601String();
    final txDate = mapped['transaction_date']?.toString();
    final rawTime = mapped['transaction_time']?.toString();
    if (rawTime != null && rawTime.isNotEmpty && !rawTime.contains('T') && txDate != null && txDate.isNotEmpty) {
      mapped['transaction_time'] = '${txDate}T$rawTime';
    }
    mapped['created_at'] = mapped['created_at'] ?? nowIso;
    mapped['updated_at'] = mapped['updated_at'] ?? mapped['created_at'] ?? nowIso;

    final rawItems = mapped['items'] as List<dynamic>?;
    if (rawItems != null) {
      mapped['items'] = rawItems.map((final item) {
        final itemMap = Map<String, dynamic>.from(item as Map);
        itemMap['transaction_id'] = itemMap['transaction_id'] ?? mapped['id'];
        itemMap['created_at'] = itemMap['created_at'] ?? nowIso;
        return itemMap;
      }).toList();
    }
    return mapped;
  }

  Map<String, dynamic> _transactionToRow(final TransactionModel t) {
    return {
      if (t.id.isNotEmpty) 'id': t.id,
      'business_id': t.businessId,
      'transaction_reference': t.transactionReference,
      'transaction_date': t.transactionDate.toIso8601String().split('T').first,
      if (t.transactionTime != null) 'transaction_time': t.transactionTime!.toIso8601String().split('T').last,
      'gross_amount_paise': t.grossAmountPaise,
      'discount_paise': t.discountPaise,
      'refund_paise': t.refundPaise,
      if (t.paymentMethod != null) 'payment_method': t.paymentMethod,
      if (t.sourceImportId != null) 'source_import_id': t.sourceImportId,
      'created_at': t.createdAt.toIso8601String(),
      'updated_at': t.updatedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> _itemToRow(final TransactionItemModel item) {
    return {
      if (item.id.isNotEmpty) 'id': item.id,
      'business_id': item.businessId,
      'transaction_id': item.transactionId,
      if (item.productId != null) 'product_id': item.productId,
      'product_name': item.productName,
      if (item.category != null) 'category': item.category,
      'quantity': item.quantity,
      'unit_price_paise': item.unitPricePaise,
      'discount_paise': item.discountPaise,
      'created_at': item.createdAt.toIso8601String(),
    };
  }

  DailySummaryModel _mapDailySummaryJson(final Map<String, dynamic> row) {
    return DailySummaryModel(
      id: row['id'] as String,
      businessId: row['business_id'] as String,
      summaryDate: DateTime.parse(row['summary_date'] as String),
      totalSalesPaise: row['total_sales_paise'] as int? ?? 0,
      totalOrders: row['total_orders'] as int? ?? 0,
      totalDiscountsPaise: row['total_discounts_paise'] as int? ?? 0,
      totalRefundsPaise: row['total_refunds_paise'] as int? ?? 0,
      netSalesPaise: row['net_sales_paise'] as int? ?? 0,
      totalCustomers: row['total_customers'] as int?,
      dataCompleteness: row['data_completeness'] as String? ?? 'complete',
      calculatedAt: row['calculated_at'] != null
          ? DateTime.parse(row['calculated_at'] as String)
          : DateTime.now(),
    );
  }
}