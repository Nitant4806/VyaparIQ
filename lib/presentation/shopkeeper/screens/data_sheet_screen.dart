import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/dimensions.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/data_sheet_csv.dart';
import '../../../core/utils/industry_config.dart';
import '../../../data/services/offline_sync_service.dart';
import '../../../presentation/providers/app_providers.dart';
import '../../../presentation/providers/shopkeeper_providers.dart';
import '../../../presentation/shared/widgets/error_states.dart';
import '../../../presentation/shared/widgets/loading_states.dart';
import '../../../presentation/shared/widgets/vyapar_components.dart';
import '../widgets/custom_register_tab.dart';
import '../widgets/restaurant_purchase_tab.dart';

const Color _excelGreen = Color(0xFF107C41);
const Color _excelGreenSoft = Color(0xFF107C41);

enum _SheetType { register, purchases, dailySales, expenses, catalog }

const List<String> _expenseCategories = [
  'Rent',
  'Salaries',
  'Raw Materials',
  'Electricity',
  'Gas',
  'Internet',
  'Packaging',
  'Marketing',
  'Maintenance',
  'Software',
  'Delivery Commission',
  'Other',
];

class _DailyRow {
  String date; // YYYY-MM-DD
  int grossPaise;
  int orders;
  int discountsPaise;
  int refundsPaise;
  int? customers;
  String source; // 'manual' | 'pos' | 'new'
  bool dirty;

  _DailyRow({
    required this.date,
    required this.grossPaise,
    required this.orders,
    this.discountsPaise = 0,
    this.refundsPaise = 0,
    this.customers,
    this.source = 'manual',
    this.dirty = false,
  });

  int get netPaise => DataSheetCsv.computeNetSalesPaise(
        grossPaise: grossPaise,
        discountsPaise: discountsPaise,
        refundsPaise: refundsPaise,
      );

  int get aovPaise => DataSheetCsv.computeAovPaise(
        netSalesPaise: netPaise,
        orders: orders,
      );

  String? get validationError => DataSheetCsv.validateDailyRow(
        isoDate: date,
        grossPaise: grossPaise,
        orders: orders,
        discountsPaise: discountsPaise,
        refundsPaise: refundsPaise,
      );
}

class _ExpenseRow {
  final String? id;
  String date;
  String category;
  int amountPaise;
  String description;
  bool dirty;

  _ExpenseRow({
    this.id,
    required this.date,
    required this.category,
    required this.amountPaise,
    this.description = '',
    this.dirty = false,
  });
}

class _CatalogRow {
  final String? id;
  String name;
  String category;
  int sellingPricePaise;
  int? unitCostPaise;
  String status;
  bool dirty;

  _CatalogRow({
    this.id,
    required this.name,
    this.category = '',
    required this.sellingPricePaise,
    this.unitCostPaise,
    this.status = 'active',
    this.dirty = false,
  });

  int? get marginPaise => DataSheetCsv.computeUnitMarginPaise(
        sellingPricePaise: sellingPricePaise,
        unitCostPaise: unitCostPaise,
      );

  double? get marginPercent => DataSheetCsv.computeUnitMarginPercent(
        sellingPricePaise: sellingPricePaise,
        unitCostPaise: unitCostPaise,
      );
}

class _ColumnDef {
  final String letter;
  final String title;
  final double width;
  final bool readOnly;
  final bool numeric;

  const _ColumnDef({
    required this.letter,
    required this.title,
    required this.width,
    this.readOnly = false,
    this.numeric = false,
  });
}

/// Authentic Excel-style in-app workbook for VyaparIQ owners.
/// Flow: Step 1 (Choose Sheet Type) -> Step 2 (Exact Excel Grid with A/B/C
/// headers, 1/2/3 row gutter, fx formula bar, inline cell editing, live
/// totals, bottom sheet tabs, and instant Save syncing Home + Today's Analysis).
class DataSheetScreen extends ConsumerStatefulWidget {
  const DataSheetScreen({super.key});

  @override
  ConsumerState<DataSheetScreen> createState() => _DataSheetScreenState();
}

class _DataSheetScreenState extends ConsumerState<DataSheetScreen> {
  // Null = Step 1 (Sheet Picker). Non-null = Step 2 (Excel Workbook Grid).
  _SheetType? _activeSheet;
  int _windowDays = 30;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _autoSaveEnabled = true;
  bool _expenseRpcPending = false;
  bool _productRpcPending = false;
  String? _error;

  // Active Excel cell selection (one shared controller -> buttery inline typing)
  int? _selRow;
  int? _selCol;
  final TextEditingController _activeCellCtrl = TextEditingController();
  final FocusNode _gridFocusNode = FocusNode();

  List<_DailyRow> _dailyRows = [];
  List<_ExpenseRow> _expenseRows = [];
  List<_CatalogRow> _catalogRows = [];
  Set<String> _posBackedDates = {};

  static const double _rowNumWidth = 44;
  static const double _rowHeight = 40;

  static const List<_ColumnDef> _dailyCols = [
    _ColumnDef(letter: 'A', title: 'Date', width: 112),
    _ColumnDef(letter: 'B', title: 'Gross (₹)', width: 108, numeric: true),
    _ColumnDef(letter: 'C', title: 'Orders', width: 78, numeric: true),
    _ColumnDef(letter: 'D', title: 'Disc (₹)', width: 92, numeric: true),
    _ColumnDef(letter: 'E', title: 'Refund (₹)', width: 96, numeric: true),
    _ColumnDef(letter: 'F', title: 'Net (₹) fx', width: 108, numeric: true, readOnly: true),
    _ColumnDef(letter: 'G', title: 'AOV (₹) fx', width: 96, numeric: true, readOnly: true),
    _ColumnDef(letter: 'H', title: 'Customers', width: 90, numeric: true),
    _ColumnDef(letter: 'I', title: 'Action', width: 94, readOnly: true),
  ];

  static const List<_ColumnDef> _expenseCols = [
    _ColumnDef(letter: 'A', title: 'Date', width: 112),
    _ColumnDef(letter: 'B', title: 'Category', width: 146),
    _ColumnDef(letter: 'C', title: 'Amount (₹)', width: 116, numeric: true),
    _ColumnDef(letter: 'D', title: 'Note / Description', width: 220),
    _ColumnDef(letter: 'E', title: 'Delete', width: 64, readOnly: true),
  ];

  static const List<_ColumnDef> _catalogCols = [
    _ColumnDef(letter: 'A', title: 'Name', width: 190),
    _ColumnDef(letter: 'B', title: 'Category', width: 130),
    _ColumnDef(letter: 'C', title: 'Price (₹)', width: 104, numeric: true),
    _ColumnDef(letter: 'D', title: 'Cost (₹)', width: 100, numeric: true),
    _ColumnDef(letter: 'E', title: 'Margin (₹) fx', width: 110, numeric: true, readOnly: true),
    _ColumnDef(letter: 'F', title: 'Margin % fx', width: 96, numeric: true, readOnly: true),
    _ColumnDef(letter: 'G', title: 'Status', width: 92),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((final _) => _loadAll());
  }

  @override
  void dispose() {
    _activeCellCtrl.dispose();
    _gridFocusNode.dispose();
    super.dispose();
  }

  String _iso(final DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  int get _dirtyDaily => _dailyRows.where((final r) => r.dirty).length;
  int get _dirtyExpense => _expenseRows.where((final r) => r.dirty).length;
  int get _dirtyCatalog => _catalogRows.where((final r) => r.dirty).length;
  int get _totalDirty => _dirtyDaily + _dirtyExpense + _dirtyCatalog;

  List<_ColumnDef> get _currentCols {
    switch (_activeSheet) {
      case _SheetType.expenses:
        return _expenseCols;
      case _SheetType.catalog:
        return _catalogCols;
      case _SheetType.register:
      case _SheetType.purchases:
      case _SheetType.dailySales:
      case null:
        return _dailyCols;
    }
  }

  String get _activeCellRef {
    if (_selRow == null || _selCol == null || _selCol! >= _currentCols.length) {
      return 'A1';
    }
    return '${_currentCols[_selCol!].letter}${_selRow! + 1}';
  }

  String get _todayIso {
    final now = DateTime.now();
    return _iso(DateTime(now.year, now.month, now.day));
  }

  _DailyRow? get _todayRow {
    final idx = _dailyRows.indexWhere((final r) => r.date == _todayIso);
    return idx >= 0 ? _dailyRows[idx] : null;
  }

  Future<void> _loadAll() async {
    if (!mounted) {
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
      _selRow = null;
      _selCol = null;
    });

    var business = ref.read(selectedBusinessProvider);
    if (business == null) {
      final res = await ref.read(businessRepositoryProvider).getCurrentUserBusiness();
      res.fold((final _) {}, (final b) {
        business = b;
        ref.read(selectedBusinessProvider.notifier).state = b;
      });
    }

    if (business == null) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      return;
    }

    final now = DateTime.now();
    final end = DateTime(now.year, now.month, now.day);
    final start = end.subtract(Duration(days: _windowDays - 1));
    final startStr = _iso(start);
    final endStr = _iso(end);

    try {
      final client = Supabase.instance.client;
      final results = await Future.wait<dynamic>([
        client
            .from('daily_summaries')
            .select()
            .eq('business_id', business!.id)
            .gte('summary_date', startStr)
            .lte('summary_date', endStr)
            .order('summary_date', ascending: false),
        client
            .from('sales_transactions')
            .select('transaction_date')
            .eq('business_id', business!.id)
            .gte('transaction_date', startStr)
            .lte('transaction_date', endStr),
        client
            .from('expenses')
            .select()
            .eq('business_id', business!.id)
            .gte('expense_date', startStr)
            .lte('expense_date', endStr)
            .order('expense_date', ascending: false),
        client
            .from('products')
            .select()
            .eq('business_id', business!.id)
            .order('product_name', ascending: true),
      ]);

      final sumRows = (results[0] as List).whereType<Map<dynamic, dynamic>>().toList();
      final txRows = (results[1] as List).whereType<Map<dynamic, dynamic>>().toList();
      final expRows = (results[2] as List).whereType<Map<dynamic, dynamic>>().toList();
      final prodRows = (results[3] as List).whereType<Map<dynamic, dynamic>>().toList();

      final posDates = txRows
          .map((final r) => r['transaction_date']?.toString() ?? '')
          .where((final s) => s.isNotEmpty)
          .toSet();

      final daily = sumRows.map((final r) {
        final dateStr = (r['summary_date']?.toString() ?? '').split('T').first;
        return _DailyRow(
          date: dateStr,
          grossPaise: (r['total_sales_paise'] as num?)?.toInt() ?? 0,
          orders: (r['total_orders'] as num?)?.toInt() ?? 0,
          discountsPaise: (r['total_discounts_paise'] as num?)?.toInt() ?? 0,
          refundsPaise: (r['total_refunds_paise'] as num?)?.toInt() ?? 0,
          customers: (r['total_customers'] as num?)?.toInt(),
          source: posDates.contains(dateStr) ? 'pos' : 'manual',
        );
      }).toList();

      // Always ensure Today's row exists at Row 1 so owners can update today's analysis instantly!
      if (!daily.any((final r) => r.date == _todayIso)) {
        daily.insert(
          0,
          _DailyRow(
            date: _todayIso,
            grossPaise: 0,
            orders: 0,
            source: 'new',
          ),
        );
      }

      final expenses = expRows
          .map(
            (final r) => _ExpenseRow(
              id: r['id']?.toString(),
              date: (r['expense_date']?.toString() ?? '').split('T').first,
              category: r['expense_category']?.toString() ?? 'Other',
              amountPaise: (r['amount_paise'] as num?)?.toInt() ?? 0,
              description: r['description']?.toString() ?? '',
            ),
          )
          .toList();

      // Always keep 1 blank ready-to-type row so Expenses never looks like a dead black screen
      if (expenses.isEmpty) {
        expenses.add(
          _ExpenseRow(
            date: _todayIso,
            category: 'Raw Materials',
            amountPaise: 0,
            description: '',
          ),
        );
      }

      final catalog = prodRows
          .map(
            (final r) => _CatalogRow(
              id: r['id']?.toString(),
              name: r['product_name']?.toString() ?? '',
              category: r['category']?.toString() ?? '',
              sellingPricePaise: (r['selling_price_paise'] as num?)?.toInt() ?? 0,
              unitCostPaise: (r['unit_cost_paise'] as num?)?.toInt(),
              status: r['status']?.toString() ?? 'active',
            ),
          )
          .toList();

      // Always keep 1 blank ready-to-type row so Services / Menu Items never looks empty
      if (catalog.isEmpty) {
        catalog.add(
          _CatalogRow(
            name: '',
            category: '',
            sellingPricePaise: 0,
          ),
        );
      }

      if (mounted) {
        setState(() {
          _posBackedDates = posDates;
          _dailyRows = daily;
          _expenseRows = expenses;
          _catalogRows = catalog;
          _isLoading = false;
        });
      }
    } on Exception catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  // ---- Active Cell Reading / Writing (true Excel inline behavior) ----

  String _readCellRaw(final int row, final int col) {
    if (_activeSheet == _SheetType.dailySales && row < _dailyRows.length) {
      final r = _dailyRows[row];
      return switch (col) {
        0 => r.date,
        1 => r.grossPaise == 0 ? '' : DataSheetCsv.formatPaisePlain(r.grossPaise),
        2 => r.orders == 0 ? '' : '${r.orders}',
        3 => r.discountsPaise == 0 ? '' : DataSheetCsv.formatPaisePlain(r.discountsPaise),
        4 => r.refundsPaise == 0 ? '' : DataSheetCsv.formatPaisePlain(r.refundsPaise),
        5 => '=B${row + 1}-D${row + 1}-E${row + 1}  (${CurrencyFormatter.formatPaise(r.netPaise, showDecimals: false)})',
        6 => '=IF(C${row + 1}>0,F${row + 1}/C${row + 1},0)  (${CurrencyFormatter.formatPaise(r.aovPaise, showDecimals: false)})',
        7 => r.customers?.toString() ?? '',
        _ => '',
      };
    }
    if (_activeSheet == _SheetType.expenses && row < _expenseRows.length) {
      final r = _expenseRows[row];
      return switch (col) {
        0 => r.date,
        1 => r.category,
        2 => r.amountPaise == 0 ? '' : DataSheetCsv.formatPaisePlain(r.amountPaise),
        3 => r.description,
        _ => '',
      };
    }
    if (_activeSheet == _SheetType.catalog && row < _catalogRows.length) {
      final r = _catalogRows[row];
      final mPct = r.marginPercent;
      return switch (col) {
        0 => r.name,
        1 => r.category,
        2 => r.sellingPricePaise == 0 ? '' : DataSheetCsv.formatPaisePlain(r.sellingPricePaise),
        3 => r.unitCostPaise != null ? DataSheetCsv.formatPaisePlain(r.unitCostPaise!) : '',
        4 => r.marginPaise != null
            ? '=C${row + 1}-D${row + 1}  (${CurrencyFormatter.formatPaise(r.marginPaise!, showDecimals: false)})'
            : '=C${row + 1}-D${row + 1}  (missing cost)',
        5 => mPct != null ? '${mPct.toStringAsFixed(1)}%' : 'N/A',
        6 => r.status,
        _ => '',
      };
    }
    return '';
  }

  bool _isCellEditable(final int row, final int col) {
    if (col < 0 || col >= _currentCols.length || _currentCols[col].readOnly) {
      return false;
    }
    if (_activeSheet == _SheetType.dailySales && row < _dailyRows.length) {
      if (_dailyRows[row].source == 'pos') {
        return false; // POS-verified days stay read-only
      }
    }
    return true;
  }

  void _selectCell(final int row, final int col) {
    if (_activeSheet == _SheetType.dailySales &&
        row < _dailyRows.length &&
        _dailyRows[row].source == 'pos' &&
        !_currentCols[col].readOnly) {
      _showToast('POS-verified row is read-only. Request update from Home if needed.', AppColors.info);
    }
    setState(() {
      _selRow = row;
      _selCol = col;
      final text = _readCellRaw(row, col);
      _activeCellCtrl.value = TextEditingValue(
        text: text,
        selection: TextSelection(baseOffset: 0, extentOffset: text.length),
      );
    });
    if (_isCellEditable(row, col)) {
      WidgetsBinding.instance.addPostFrameCallback((final _) {
        if (mounted) {
          _gridFocusNode.requestFocus();
        }
      });
    }
  }

  void _applyCellValue(final int row, final int col, final String raw) {
    if (!_isCellEditable(row, col)) {
      return;
    }
    setState(() {
      if (_activeSheet == _SheetType.dailySales && row < _dailyRows.length) {
        final r = _dailyRows[row];
        switch (col) {
          case 0:
            r.date = raw.trim();
          case 1:
            r.grossPaise = DataSheetCsv.parseRupeesToPaise(raw) ?? r.grossPaise;
          case 2:
            r.orders = DataSheetCsv.parseIntField(raw) ?? r.orders;
          case 3:
            r.discountsPaise = DataSheetCsv.parseRupeesToPaise(raw) ?? r.discountsPaise;
          case 4:
            r.refundsPaise = DataSheetCsv.parseRupeesToPaise(raw) ?? r.refundsPaise;
          case 7:
            r.customers = raw.trim().isEmpty ? null : DataSheetCsv.parseIntField(raw);
        }
        r.dirty = true;
      } else if (_activeSheet == _SheetType.expenses && row < _expenseRows.length) {
        final r = _expenseRows[row];
        switch (col) {
          case 0:
            r.date = raw.trim();
          case 1:
            r.category = raw.trim().isEmpty ? 'Other' : raw.trim();
          case 2:
            r.amountPaise = DataSheetCsv.parseRupeesToPaise(raw) ?? r.amountPaise;
          case 3:
            r.description = raw;
        }
        r.dirty = true;
      } else if (_activeSheet == _SheetType.catalog && row < _catalogRows.length) {
        final r = _catalogRows[row];
        switch (col) {
          case 0:
            r.name = raw;
          case 1:
            r.category = raw;
          case 2:
            r.sellingPricePaise = DataSheetCsv.parseRupeesToPaise(raw) ?? r.sellingPricePaise;
          case 3:
            r.unitCostPaise = raw.trim().isEmpty ? null : DataSheetCsv.parseRupeesToPaise(raw);
          case 6:
            final s = raw.trim().toLowerCase();
            if (s == 'active' || s == 'inactive' || s == 'discontinued') {
              r.status = s;
            }
        }
        r.dirty = true;
      }
    });
  }

  void _commitAndMoveDown() {
    if (_selRow == null || _selCol == null) {
      return;
    }
    final nextRow = _selRow! + 1;
    final rowCount = switch (_activeSheet) {
      _SheetType.register => 0,
      _SheetType.purchases => 0,
      _SheetType.dailySales => _dailyRows.length,
      _SheetType.expenses => _expenseRows.length,
      _SheetType.catalog => _catalogRows.length,
      null => 0,
    };
    if (nextRow < rowCount) {
      _selectCell(nextRow, _selCol!);
    } else {
      _gridFocusNode.unfocus();
    }
    if (_autoSaveEnabled && _totalDirty > 0) {
      _saveAllChanges(silentIfEmpty: true);
    }
  }

  void _addBlankRow() {
    setState(() {
      if (_activeSheet == _SheetType.dailySales) {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final start = today.subtract(Duration(days: _windowDays - 1));
        final missing = DataSheetCsv.findMissingDates(
          startDate: start,
          endDate: today,
          existingIsoDates: _dailyRows.map((final r) => r.date).toSet(),
        );
        final nextDate = missing.isNotEmpty
            ? missing.last
            : _iso(today.subtract(Duration(days: _dailyRows.length)));
        _dailyRows.insert(
          0,
          _DailyRow(date: nextDate, grossPaise: 0, orders: 0, source: 'new', dirty: true),
        );
        _selectCell(0, 1);
      } else if (_activeSheet == _SheetType.expenses) {
        _expenseRows.insert(
          0,
          _ExpenseRow(
            date: _todayIso,
            category: 'Raw Materials',
            amountPaise: 0,
            description: '',
            dirty: true,
          ),
        );
        _selectCell(0, 2);
      } else if (_activeSheet == _SheetType.catalog) {
        _catalogRows.insert(
          0,
          _CatalogRow(
            name: '',
            category: '',
            sellingPricePaise: 0,
            unitCostPaise: null,
            dirty: true,
          ),
        );
        _selectCell(0, 0);
      }
    });
  }

  // ---- Save & Instantly Sync Home Dashboard + Today's Analysis + Analytics ----

  Future<void> _saveAllChanges({final bool silentIfEmpty = false}) async {
    final business = ref.read(selectedBusinessProvider);
    if (business == null || _isSaving) {
      return;
    }
    if (_totalDirty == 0) {
      if (!silentIfEmpty) {
        _showToast('All cells are already saved.', AppColors.success);
      }
      return;
    }

    for (final row in _dailyRows.where((final r) => r.dirty)) {
      final err = row.validationError;
      if (err != null) {
        _showToast(err, AppColors.danger);
        return;
      }
    }

    setState(() => _isSaving = true);
    final client = Supabase.instance.client;
    var saved = 0;
    var queuedOffline = 0;
    final errors = <String>[];

    for (final row in _dailyRows.where((final r) => r.dirty)) {
      final payload = {
        'business_id': business.id,
        'p_business_id': business.id,
        'p_summary_date': row.date,
        'p_total_sales_paise': row.grossPaise,
        'p_total_orders': row.orders,
        'p_total_discounts_paise': row.discountsPaise,
        'p_total_refunds_paise': row.refundsPaise,
        'p_total_customers': row.customers,
      };
      try {
        await client.rpc(
          'shopkeeper_upsert_daily_summary_rpc',
          params: {
            'p_business_id': business.id,
            'p_summary_date': row.date,
            'p_total_sales_paise': row.grossPaise,
            'p_total_orders': row.orders,
            'p_total_discounts_paise': row.discountsPaise,
            'p_total_refunds_paise': row.refundsPaise,
            'p_total_customers': row.customers,
          },
        );
        row.dirty = false;
        if (row.source == 'new') {
          row.source = 'manual';
        }
        saved++;
      } on PostgrestException catch (e) {
        errors.add('${row.date}: ${e.message}');
      } on Exception catch (_) {
        await OfflineSyncService.enqueueDailySummary(payload);
        row.dirty = false;
        queuedOffline++;
      }
    }

    for (final row in _expenseRows.where((final r) => r.dirty)) {
      if (row.amountPaise <= 0) {
        continue;
      }
      try {
        await client.rpc(
          'shopkeeper_upsert_expense_rpc',
          params: {
            'p_business_id': business.id,
            'p_expense_date': row.date,
            'p_expense_category': row.category,
            'p_amount_paise': row.amountPaise,
            'p_description': row.description,
            if (row.id != null) 'p_id': row.id,
          },
        );
        row.dirty = false;
        saved++;
      } on PostgrestException catch (e) {
        if (e.code == 'PGRST202' || e.code == '42883') {
          _expenseRpcPending = true;
          errors.add('Run 20270102000001_owner_data_sheet_rpcs.sql in Supabase to save Expenses.');
          break;
        }
        errors.add('Expense: ${e.message}');
      } on Exception catch (e) {
        errors.add('Expense: $e');
      }
    }

    for (final row in _catalogRows.where((final r) => r.dirty)) {
      if (row.name.trim().isEmpty) {
        continue;
      }
      try {
        await client.rpc(
          'shopkeeper_upsert_product_rpc',
          params: {
            'p_business_id': business.id,
            'p_product_name': row.name.trim(),
            'p_category': row.category.trim(),
            'p_selling_price_paise': row.sellingPricePaise,
            'p_unit_cost_paise': row.unitCostPaise,
            'p_status': row.status,
            if (row.id != null) 'p_id': row.id,
          },
        );
        row.dirty = false;
        saved++;
      } on PostgrestException catch (e) {
        if (e.code == 'PGRST202' || e.code == '42883') {
          _productRpcPending = true;
          errors.add('Run 20270102000001_owner_data_sheet_rpcs.sql in Supabase to save Catalog.');
          break;
        }
        errors.add('Item (${row.name}): ${e.message}');
      } on Exception catch (e) {
        errors.add('Item (${row.name}): $e');
      }
    }

    // Immediately sync Home Dashboard, Today's Daily Analytics & Analytics graphs!
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = today.subtract(Duration(days: _windowDays - 1));
    await Future.wait([
      ref.read(shopkeeperDashboardProvider.notifier).refreshDashboard(business.id),
      ref.read(dailyAnalyticsProvider.notifier).loadDailyAnalytics(
            businessId: business.id,
            date: today,
          ),
      ref.read(analyticsProvider.notifier).loadAnalytics(
            businessId: business.id,
            startDate: start,
            endDate: today,
          ),
    ]);

    if (mounted) {
      setState(() => _isSaving = false);
      if (errors.isEmpty) {
        final msg = queuedOffline > 0
            ? 'Saved $saved row(s); queued $queuedOffline offline.'
            : 'Saved $saved row(s) — Today’s analysis & graphs updated!';
        _showToast(msg, AppColors.success);
      } else {
        _showToast('Saved $saved · ${errors.first}', AppColors.warning);
      }
    }
  }

  Future<void> _deleteExpense(final _ExpenseRow row) async {
    if (row.id == null) {
      setState(() => _expenseRows.remove(row));
      return;
    }
    final business = ref.read(selectedBusinessProvider);
    if (business == null) {
      return;
    }
    try {
      await Supabase.instance.client.rpc(
        'shopkeeper_delete_expense_rpc',
        params: {'p_business_id': business.id, 'p_expense_id': row.id},
      );
      setState(() => _expenseRows.remove(row));
      await ref.read(shopkeeperDashboardProvider.notifier).refreshDashboard(business.id);
      _showToast('Row deleted.', AppColors.success);
    } on PostgrestException catch (e) {
      _showToast('Could not delete: ${e.message}', AppColors.danger);
    }
  }

  // ---- Export / Import Excel-compatible CSV ----

  Future<void> _exportSheet(final _SheetType sheet) async {
    final slug = (ref.read(selectedBusinessProvider)?.businessName ?? 'vyapariq')
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    late final String filename;
    late final String csv;

    if (sheet == _SheetType.dailySales) {
      filename = '${slug}_daily_sales.csv';
      csv = DataSheetCsv.encode(
        ['date', 'gross_sales_inr', 'orders', 'discounts_inr', 'refunds_inr', 'net_sales_inr', 'aov_inr', 'customers'],
        _dailyRows
            .map((final r) => [
                  r.date,
                  DataSheetCsv.formatPaisePlain(r.grossPaise),
                  r.orders,
                  DataSheetCsv.formatPaisePlain(r.discountsPaise),
                  DataSheetCsv.formatPaisePlain(r.refundsPaise),
                  DataSheetCsv.formatPaisePlain(r.netPaise),
                  DataSheetCsv.formatPaisePlain(r.aovPaise),
                  r.customers ?? '',
                ])
            .toList(),
      );
    } else if (sheet == _SheetType.expenses) {
      filename = '${slug}_expenses.csv';
      csv = DataSheetCsv.encode(
        ['date', 'category', 'amount_inr', 'description'],
        _expenseRows
            .map((final r) => [r.date, r.category, DataSheetCsv.formatPaisePlain(r.amountPaise), r.description])
            .toList(),
      );
    } else {
      filename = '${slug}_catalog.csv';
      csv = DataSheetCsv.encode(
        ['name', 'category', 'selling_price_inr', 'unit_cost_inr', 'margin_inr', 'margin_pct', 'status'],
        _catalogRows
            .map((final r) => [
                  r.name,
                  r.category,
                  DataSheetCsv.formatPaisePlain(r.sellingPricePaise),
                  r.unitCostPaise != null ? DataSheetCsv.formatPaisePlain(r.unitCostPaise!) : '',
                  r.marginPaise != null ? DataSheetCsv.formatPaisePlain(r.marginPaise!) : '',
                  r.marginPercent != null ? r.marginPercent!.toStringAsFixed(1) : '',
                  r.status,
                ])
            .toList(),
      );
    }

    await Clipboard.setData(ClipboardData(text: csv));
    if (!kIsWeb) {
      try {
        final dir = await getApplicationDocumentsDirectory();
        final file = File('${dir.path}/$filename');
        await file.writeAsString(csv, encoding: utf8);
        _showToast('Exported $filename & copied to clipboard.', AppColors.success);
        await OpenFilex.open(file.path);
        return;
      } on Exception catch (_) {}
    }
    _showToast('Excel CSV copied ($filename) — paste directly into Excel or Google Sheets.', AppColors.success);
  }

  Future<void> _importCsvIntoSheet(final _SheetType sheet) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) {
        return;
      }
      final file = result.files.first;
      final text = file.bytes != null
          ? utf8.decode(file.bytes!, allowMalformed: true)
          : (file.path != null ? await File(file.path!).readAsString() : '');
      final rows = DataSheetCsv.decode(text);
      if (rows.length < 2) {
        _showToast('CSV needs a header row + at least 1 data row.', AppColors.warning);
        return;
      }
      final headers = rows.first.map((final h) => h.trim().toLowerCase()).toList();
      int colIdx(final List<String> aliases) {
        for (final a in aliases) {
          final i = headers.indexOf(a);
          if (i >= 0) {
            return i;
          }
        }
        return -1;
      }

      var count = 0;
      if (sheet == _SheetType.dailySales) {
        final cDate = colIdx(['date', 'summary_date', 'day']);
        final cGross = colIdx(['gross_sales_inr', 'gross_sales', 'gross', 'total_sales_paise']);
        final cOrders = colIdx(['orders', 'total_orders', 'bills']);
        final cDisc = colIdx(['discounts_inr', 'discounts', 'total_discounts_paise']);
        final cRef = colIdx(['refunds_inr', 'refunds', 'total_refunds_paise']);
        final cCust = colIdx(['customers', 'total_customers']);
        if (cDate < 0 || cGross < 0) {
          _showToast('Need "date" and "gross_sales_inr" columns.', AppColors.danger);
          return;
        }
        final isPaise = headers[cGross].endsWith('_paise');
        for (final r in rows.skip(1)) {
          if (cDate >= r.length || cGross >= r.length) {
            continue;
          }
          final d = r[cDate].trim();
          if (_posBackedDates.contains(d)) {
            continue;
          }
          final gross = isPaise
              ? (DataSheetCsv.parseIntField(r[cGross]) ?? 0)
              : (DataSheetCsv.parseRupeesToPaise(r[cGross]) ?? 0);
          final ord = cOrders >= 0 && cOrders < r.length ? (DataSheetCsv.parseIntField(r[cOrders]) ?? 0) : 0;
          final disc = cDisc >= 0 && cDisc < r.length
              ? (headers[cDisc].endsWith('_paise') ? (DataSheetCsv.parseIntField(r[cDisc]) ?? 0) : (DataSheetCsv.parseRupeesToPaise(r[cDisc]) ?? 0))
              : 0;
          final refAmt = cRef >= 0 && cRef < r.length
              ? (headers[cRef].endsWith('_paise') ? (DataSheetCsv.parseIntField(r[cRef]) ?? 0) : (DataSheetCsv.parseRupeesToPaise(r[cRef]) ?? 0))
              : 0;
          final cust = cCust >= 0 && cCust < r.length && r[cCust].trim().isNotEmpty
              ? DataSheetCsv.parseIntField(r[cCust])
              : null;
          final idx = _dailyRows.indexWhere((final x) => x.date == d);
          if (idx >= 0) {
            _dailyRows[idx]
              ..grossPaise = gross
              ..orders = ord
              ..discountsPaise = disc
              ..refundsPaise = refAmt
              ..customers = cust
              ..dirty = true;
          } else {
            _dailyRows.add(_DailyRow(date: d, grossPaise: gross, orders: ord, discountsPaise: disc, refundsPaise: refAmt, customers: cust, source: 'new', dirty: true));
          }
          count++;
        }
        _dailyRows.sort((final a, final b) => b.date.compareTo(a.date));
      } else if (sheet == _SheetType.expenses) {
        final cDate = colIdx(['date', 'expense_date']);
        final cCat = colIdx(['category', 'expense_category']);
        final cAmt = colIdx(['amount_inr', 'amount', 'amount_paise']);
        final cDesc = colIdx(['description', 'notes', 'note']);
        if (cDate < 0 || cCat < 0 || cAmt < 0) {
          _showToast('Need "date", "category", and "amount_inr" columns.', AppColors.danger);
          return;
        }
        final isPaise = headers[cAmt].endsWith('_paise');
        for (final r in rows.skip(1)) {
          if (cDate >= r.length || cCat >= r.length || cAmt >= r.length) {
            continue;
          }
          final amt = isPaise ? (DataSheetCsv.parseIntField(r[cAmt]) ?? 0) : (DataSheetCsv.parseRupeesToPaise(r[cAmt]) ?? 0);
          if (amt <= 0) {
            continue;
          }
          _expenseRows.insert(0, _ExpenseRow(date: r[cDate].trim(), category: r[cCat].trim(), amountPaise: amt, description: cDesc >= 0 && cDesc < r.length ? r[cDesc].trim() : '', dirty: true));
          count++;
        }
      } else {
        final cName = colIdx(['name', 'product_name', 'service_name', 'item']);
        final cCat = colIdx(['category']);
        final cPrice = colIdx(['selling_price_inr', 'price', 'selling_price_paise']);
        final cCost = colIdx(['unit_cost_inr', 'cost', 'unit_cost_paise']);
        if (cName < 0 || cPrice < 0) {
          _showToast('Need "name" and "selling_price_inr" columns.', AppColors.danger);
          return;
        }
        final pricePaise = headers[cPrice].endsWith('_paise');
        final costPaise = cCost >= 0 && headers[cCost].endsWith('_paise');
        for (final r in rows.skip(1)) {
          if (cName >= r.length || cPrice >= r.length) {
            continue;
          }
          final name = r[cName].trim();
          if (name.isEmpty) {
            continue;
          }
          _catalogRows.insert(
            0,
            _CatalogRow(
              name: name,
              category: cCat >= 0 && cCat < r.length ? r[cCat].trim() : '',
              sellingPricePaise: pricePaise ? (DataSheetCsv.parseIntField(r[cPrice]) ?? 0) : (DataSheetCsv.parseRupeesToPaise(r[cPrice]) ?? 0),
              unitCostPaise: cCost >= 0 && cCost < r.length && r[cCost].trim().isNotEmpty
                  ? (costPaise ? DataSheetCsv.parseIntField(r[cCost]) : DataSheetCsv.parseRupeesToPaise(r[cCost]))
                  : null,
              dirty: true,
            ),
          );
          count++;
        }
      }

      setState(() => _activeSheet = sheet);
      _showToast('Loaded $count row(s) into Excel grid. Tap Save to sync!', _excelGreen);
    } on Exception catch (e) {
      _showToast('Import error: $e', AppColors.danger);
    }
  }

  void _showToast(final String msg, final Color color) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  // ---- Build ----

  @override
  Widget build(final BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final business = ref.watch(selectedBusinessProvider);
    final industry = IndustryConfig.forCategory(business?.category);

    final isRestaurant = (business?.category ?? '').toLowerCase() == 'restaurant';

    final sheetTitle = switch (_activeSheet) {
      _SheetType.register => 'Daily Register',
      _SheetType.purchases => 'Kitchen Purchases',
      _SheetType.dailySales => 'Daily Totals',
      _SheetType.expenses => 'Expenses',
      _SheetType.catalog => industry.itemPluralLabel,
      null => l10n.t('data_sheet'),
    };

    return Scaffold(
      appBar: AppBar(
        backgroundColor: _activeSheet != null ? _excelGreen : null,
        foregroundColor: _activeSheet != null ? Colors.white : null,
        title: Text(sheetTitle, overflow: TextOverflow.ellipsis),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_activeSheet != null) {
              setState(() {
                _activeSheet = null;
                _selRow = null;
                _selCol = null;
              });
            } else {
              context.go('/shopkeeper/home');
            }
          },
        ),
        actions: [
          if (_activeSheet != null &&
              _activeSheet != _SheetType.register &&
              _activeSheet != _SheetType.purchases) ...[
            PopupMenuButton<String>(
              tooltip: 'More options',
              icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
              onSelected: (final action) {
                if (action == 'autosave') {
                  setState(() => _autoSaveEnabled = !_autoSaveEnabled);
                } else if (action == 'import') {
                  _importCsvIntoSheet(_activeSheet!);
                } else if (action == 'export') {
                  _exportSheet(_activeSheet!);
                }
              },
              itemBuilder: (final _) => [
                PopupMenuItem(
                  value: 'autosave',
                  child: Text('Auto-Save: ${_autoSaveEnabled ? "ON" : "OFF"}'),
                ),
                const PopupMenuItem(value: 'import', child: Text('Import CSV into sheet')),
                const PopupMenuItem(value: 'export', child: Text('Export Excel CSV')),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _totalDirty > 0 ? Colors.white : Colors.white.withValues(alpha: 0.22),
                  foregroundColor: _totalDirty > 0 ? _excelGreen : Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: _isSaving ? null : () => _saveAllChanges(),
                icon: _isSaving
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2, color: _excelGreen),
                      )
                    : const Icon(Icons.save_rounded, size: 16),
                label: Text(_totalDirty > 0 ? 'Save ($_totalDirty)' : 'Saved'),
              ),
            ),
          ] else if (_activeSheet == null)
            IconButton(
              tooltip: 'Refresh',
              icon: const Icon(Icons.refresh),
              onPressed: _loadAll,
            ),
        ],
      ),
      body: business == null
          ? const EmptyState(
              title: 'No Business Selected',
              message: 'Please select a business to open its Excel workbook.',
            )
          : _isLoading
              ? const Padding(
                  padding: EdgeInsets.all(AppDimensions.spacingMd),
                  child: SkeletonList(itemHeight: 74),
                )
              : _error != null
                  ? ErrorBanner(message: 'Failed to load workbook: $_error', onRetry: _loadAll)
                  : _activeSheet == null
                      ? _buildSheetPicker(context, industry, isRestaurant: isRestaurant)
                      : _activeSheet == _SheetType.register
                          ? Column(
                              children: [
                                Expanded(
                                  child: CustomRegisterTab(
                                    businessId: business.id,
                                    category: business.category,
                                  ),
                                ),
                                _buildBottomSheetTabs(context, industry, isRestaurant: isRestaurant),
                              ],
                            )
                          : _activeSheet == _SheetType.purchases && isRestaurant
                              ? Column(
                                  children: [
                                    Expanded(
                                      child: RestaurantPurchaseTab(
                                        businessId: business.id,
                                        netSalesByDatePaise: {
                                          for (final r in _dailyRows) r.date: r.netPaise,
                                        },
                                      ),
                                    ),
                                    _buildBottomSheetTabs(context, industry, isRestaurant: isRestaurant),
                                  ],
                                )
                              : _buildExcelWorkbook(context, industry),
    );
  }

  // ---- STEP 1: Choose what kind of data to put or update ----

  Widget _buildSheetPicker(
    final BuildContext context,
    final IndustryConfig industry, {
    final bool isRestaurant = false,
  }) {
    final theme = Theme.of(context);
    final today = _todayRow;
    final filledCount = _dailyRows.where((final r) => r.grossPaise > 0 || r.orders > 0).length;
    final totalExp = _expenseRows.fold<int>(0, (final s, final e) => s + e.amountPaise);
    final missingCost = _catalogRows.where((final c) => c.unitCostPaise == null).length;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: ListView(
          padding: const EdgeInsets.all(AppDimensions.spacingMd),
          children: [
            VyaparSectionHeader(
              kicker: 'Excel Workbook',
              title: 'Which sheet do you want to update?',
              subtitle: 'Pick a sheet below to open the live Excel grid — saving immediately updates today’s analysis and all app graphs.',
            ),
            const SizedBox(height: 16),
            _SheetPickerCard(
              icon: Icons.grid_on_rounded,
              color: _excelGreen,
              title: 'Custom Daily Bill Register (Recommended)',
              subtitle: isRestaurant
                  ? 'Create your own columns (Dishes + Prices + Waiters like Rameshbhai / Sureshbhai + Dine-in/Takeaway/Delivery). Enter dish quantities & mark waiters (✓) to auto-calculate Totals, Top Dish, Waiter Workload & Hourly Rush!'
                  : 'Create your own columns (${industry.itemPluralLabel} + Prices + Staff names like Kanubhai / Jayeshbhai). Tap 0 → 1 per bill to auto-calculate Totals, Best Item, Staff Workload & Hourly Rush!',
              badge: 'EXCEL MODE',
              meta: 'Asks column setup on first open • Edit anytime',
              onTap: () => setState(() => _activeSheet = _SheetType.register),
              onImport: () => setState(() => _activeSheet = _SheetType.register),
            ),
            if (isRestaurant) ...[
              const SizedBox(height: 12),
              _SheetPickerCard(
                icon: Icons.kitchen_rounded,
                color: AppColors.danger,
                title: 'Kitchen Purchases Sheet (kg & ₹)',
                subtitle:
                    'Restaurant-only raw material cost sheet (1 row = 1 day). Add/remove ingredient columns (Paneer, Onion, Tomato, Oil, Gas…), enter weight (kg) & price (₹), and track live Food Cost % & rate jumps!',
                badge: 'RESTAURANT ONLY',
                meta: '1 row = 1 day • Auto-calculates ₹/kg & Food Cost %',
                onTap: () => setState(() => _activeSheet = _SheetType.purchases),
                onImport: () => setState(() => _activeSheet = _SheetType.purchases),
              ),
            ],
            const SizedBox(height: 12),
            _SheetPickerCard(
              icon: Icons.point_of_sale_rounded,
              color: AppColors.primaryTeal,
              title: 'Daily Totals Sheet',
              subtitle: 'Columns A–I: Date, Gross (₹), Orders, Disc, Refund, =Net, =AOV, Customers',
              badge: today != null && today.grossPaise > 0
                  ? 'Today: ${CurrencyFormatter.formatPaise(today.netPaise, showDecimals: false)}'
                  : 'Today not entered yet',
              meta: '$filledCount/$_windowDays days filled in last ${_windowDays}d',
              onTap: () => setState(() => _activeSheet = _SheetType.dailySales),
              onImport: () => _importCsvIntoSheet(_SheetType.dailySales),
            ),
            const SizedBox(height: 12),
            _SheetPickerCard(
              icon: Icons.receipt_long_rounded,
              color: AppColors.warning,
              title: 'Expenses Sheet',
              subtitle: 'Columns A–E: Date, Category, Amount (₹), Description / Note',
              badge: CurrencyFormatter.formatPaise(totalExp, showDecimals: false),
              meta: '${_expenseRows.length} entries in last ${_windowDays}d',
              onTap: () => setState(() => _activeSheet = _SheetType.expenses),
              onImport: () => _importCsvIntoSheet(_SheetType.expenses),
            ),
            const SizedBox(height: 12),
            _SheetPickerCard(
              icon: Icons.menu_book_rounded,
              color: AppColors.accentViolet,
              title: '${industry.itemPluralLabel} Sheet',
              subtitle: 'Columns A–G: Name, Category, Price (₹), Cost (₹), =Margin ₹, =Margin %, Status',
              badge: '${_catalogRows.length} items',
              meta: missingCost > 0
                  ? '$missingCost missing cost — add for accurate margin'
                  : 'All items have cost data',
              onTap: () => setState(() => _activeSheet = _SheetType.catalog),
              onImport: () => _importCsvIntoSheet(_SheetType.catalog),
            ),
            const SizedBox(height: 18),
            VyaparSurface(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(Icons.bolt_rounded, color: _excelGreen),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Tip: Inside any sheet, tap a cell to type right in the grid (just like Excel). Press Enter to move down — formulas recalculate live and Save updates your Home Dashboard, Analytics & Today’s Analysis instantly.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---- STEP 2: Exact Excel Workbook View ----

  Widget _buildExcelWorkbook(final BuildContext context, final IndustryConfig industry) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final today = _todayRow;

    final borderColor = isDark ? const Color(0xFF2D394B) : const Color(0xFFD0D7DE);
    final headerBg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF3F4F6);
    final gutterBg = isDark ? const Color(0xFF1A2230) : const Color(0xFFF3F4F6);

    final rowCount = switch (_activeSheet!) {
      _SheetType.register => 0,
      _SheetType.purchases => 0,
      _SheetType.dailySales => _dailyRows.length,
      _SheetType.expenses => _expenseRows.length,
      _SheetType.catalog => _catalogRows.length,
    };

    return Column(
      children: [
        // 1. Live Today's Snapshot Strip (updates live on EVERY keystroke!)
        if (_activeSheet == _SheetType.dailySales && today != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F261A) : const Color(0xFFEBF7EF),
              border: Border(bottom: BorderSide(color: borderColor)),
            ),
            child: Wrap(
              spacing: 16,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Wrap(
                  spacing: 14,
                  runSpacing: 4,
                  children: [
                    _LiveMetricPill(
                      label: 'TODAY NET',
                      value: CurrencyFormatter.formatPaise(today.netPaise, showDecimals: false),
                      color: _excelGreen,
                    ),
                    _LiveMetricPill(
                      label: 'ORDERS',
                      value: '${today.orders}',
                      color: theme.colorScheme.onSurface,
                    ),
                    _LiveMetricPill(
                      label: 'AOV',
                      value: CurrencyFormatter.formatPaise(today.aovPaise, showDecimals: false),
                      color: AppColors.primaryTeal,
                    ),
                  ],
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: _excelGreen,
                  ),
                  onPressed: () => context.go('/shopkeeper/daily-analytics?date=$_todayIso'),
                  icon: const Icon(Icons.bar_chart_rounded, size: 17),
                  label: const Text("Today's Graphs →"),
                ),
              ],
            ),
          ),

        if (_activeSheet == _SheetType.expenses && _expenseRpcPending)
          Container(
            width: double.infinity,
            color: AppColors.warning.withValues(alpha: 0.14),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: const Text(
              'Run 20270102000001_owner_data_sheet_rpcs.sql in Supabase SQL Editor to enable saving Expenses.',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        if (_activeSheet == _SheetType.catalog && _productRpcPending)
          Container(
            width: double.infinity,
            color: AppColors.warning.withValues(alpha: 0.14),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: const Text(
              'Run 20270102000001_owner_data_sheet_rpcs.sql in Supabase SQL Editor to enable saving Catalog items.',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),

        // 2. Authentic Excel Formula Bar (Cell ref box + fx + live editable input)
        Container(
          height: 44,
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(bottom: BorderSide(color: borderColor)),
          ),
          child: Row(
            children: [
              Container(
                width: 58,
                height: double.infinity,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: headerBg,
                  border: Border(right: BorderSide(color: borderColor)),
                ),
                child: Text(
                  _activeCellRef,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                ),
              ),
              Container(
                width: 36,
                height: double.infinity,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(right: BorderSide(color: borderColor)),
                ),
                child: Text(
                  'fx',
                  style: TextStyle(
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w700,
                    color: _excelGreenSoft,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: (_selRow != null && _selCol != null)
                      ? TextField(
                          controller: _activeCellCtrl,
                          readOnly: !_isCellEditable(_selRow!, _selCol!),
                          style: const TextStyle(fontSize: 13),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            hintText: 'Type value…',
                          ),
                          onChanged: (final v) => _applyCellValue(_selRow!, _selCol!, v),
                          onSubmitted: (final _) => _commitAndMoveDown(),
                        )
                      : Text(
                          'Tap any cell below to edit directly (like Excel)',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                ),
              ),
              IconButton(
                tooltip: 'Add row',
                icon: const Icon(Icons.add_box_outlined, color: _excelGreen, size: 20),
                onPressed: _addBlankRow,
              ),
            ],
          ),
        ),

        // 3. The Actual Spreadsheet Grid (A, B, C letters + 1, 2, 3 row gutter + inline editing!)
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: _rowNumWidth + _currentCols.fold<double>(0, (final s, final c) => s + c.width),
              child: Column(
                children: [
                  // Row A, B, C... Excel Column Letters
                  Container(
                    height: 24,
                    color: headerBg,
                    child: Row(
                      children: [
                        Container(
                          width: _rowNumWidth,
                          decoration: BoxDecoration(
                            border: Border(
                              right: BorderSide(color: borderColor),
                              bottom: BorderSide(color: borderColor),
                            ),
                          ),
                        ),
                        ..._currentCols.asMap().entries.map((final entry) {
                          final isSelectedCol = _selCol == entry.key;
                          return Container(
                            width: entry.value.width,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelectedCol ? _excelGreen.withValues(alpha: 0.16) : null,
                              border: Border(
                                right: BorderSide(color: borderColor),
                                bottom: BorderSide(color: borderColor),
                              ),
                            ),
                            child: Text(
                              entry.value.letter,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isSelectedCol ? _excelGreen : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  // Column Field Titles
                  Container(
                    height: 32,
                    color: headerBg,
                    child: Row(
                      children: [
                        Container(
                          width: _rowNumWidth,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border(
                              right: BorderSide(color: borderColor),
                              bottom: BorderSide(color: borderColor, width: 1.5),
                            ),
                          ),
                          child: const Text('#', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                        ),
                        ..._currentCols.map(
                          (final col) => Container(
                            width: col.width,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            alignment: col.numeric ? Alignment.centerRight : Alignment.centerLeft,
                            decoration: BoxDecoration(
                              border: Border(
                                right: BorderSide(color: borderColor),
                                bottom: BorderSide(color: borderColor, width: 1.5),
                              ),
                            ),
                            child: Text(
                              col.title,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: col.readOnly ? AppColors.primaryTeal : null,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Scrollable Data Rows
                  Expanded(
                    child: ListView.builder(
                      itemCount: rowCount,
                      itemBuilder: (final ctx, final rIdx) => _buildGridRow(
                        ctx,
                        rIdx,
                        borderColor,
                        gutterBg,
                        isDark,
                      ),
                    ),
                  ),
                  // Pinned Excel Totals Footer Row
                  _buildTotalsFooter(borderColor, headerBg),
                ],
              ),
            ),
          ),
        ),

        // 4. Classic Excel Bottom Sheet Tabs Bar
        _buildBottomSheetTabs(context, industry),
      ],
    );
  }

  Widget _buildBottomSheetTabs(
    final BuildContext context,
    final IndustryConfig industry, {
    final bool? isRestaurant,
  }) {
    final showPurchases = isRestaurant ??
        ((ref.read(selectedBusinessProvider)?.category ?? '').toLowerCase() == 'restaurant');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? const Color(0xFF2D394B) : const Color(0xFFD0D7DE);
    final headerBg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF3F4F6);
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: headerBg,
        border: Border(top: BorderSide(color: borderColor)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'All Sheets',
            icon: const Icon(Icons.apps_rounded, size: 19),
            onPressed: () => setState(() {
              _activeSheet = null;
              _selRow = null;
              _selCol = null;
            }),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _BottomSheetTab(
                    label: 'Register',
                    active: _activeSheet == _SheetType.register,
                    onTap: () => _switchTab(_SheetType.register),
                  ),
                  if (showPurchases)
                    _BottomSheetTab(
                      label: 'Purchases',
                      active: _activeSheet == _SheetType.purchases,
                      onTap: () => _switchTab(_SheetType.purchases),
                    ),
                  _BottomSheetTab(
                    label: _dirtyDaily > 0 ? 'Totals ($_dirtyDaily*)' : 'Totals',
                    active: _activeSheet == _SheetType.dailySales,
                    onTap: () => _switchTab(_SheetType.dailySales),
                  ),
                  _BottomSheetTab(
                    label: _dirtyExpense > 0 ? 'Expenses ($_dirtyExpense*)' : 'Expenses',
                    active: _activeSheet == _SheetType.expenses,
                    onTap: () => _switchTab(_SheetType.expenses),
                  ),
                  _BottomSheetTab(
                    label: _dirtyCatalog > 0
                        ? '${industry.itemPluralLabel} ($_dirtyCatalog*)'
                        : industry.itemPluralLabel,
                    active: _activeSheet == _SheetType.catalog,
                    onTap: () => _switchTab(_SheetType.catalog),
                  ),
                  if (_activeSheet != _SheetType.register && _activeSheet != _SheetType.purchases) ...[
                    const SizedBox(width: 4),
                    IconButton(
                      tooltip: 'New Row',
                      icon: const Icon(Icons.add_circle_outline_rounded, size: 19, color: _excelGreen),
                      onPressed: _addBlankRow,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _switchTab(final _SheetType sheet) {
    setState(() {
      _activeSheet = sheet;
      _selRow = null;
      _selCol = null;
      _activeCellCtrl.clear();
    });
  }

  Widget _buildGridRow(
    final BuildContext context,
    final int rIdx,
    final Color borderColor,
    final Color gutterBg,
    final bool isDark,
  ) {
    final theme = Theme.of(context);
    final isSelectedRow = _selRow == rIdx;
    final isDirty = switch (_activeSheet!) {
      _SheetType.register => false,
      _SheetType.purchases => false,
      _SheetType.dailySales => _dailyRows[rIdx].dirty,
      _SheetType.expenses => _expenseRows[rIdx].dirty,
      _SheetType.catalog => _catalogRows[rIdx].dirty,
    };

    final rowBg = isDirty
        ? AppColors.warning.withValues(alpha: isDark ? 0.14 : 0.10)
        : (rIdx.isOdd ? theme.colorScheme.surfaceContainerLowest : theme.colorScheme.surface);

    return Container(
      height: _rowHeight,
      color: rowBg,
      child: Row(
        children: [
          // Row Number Gutter (1, 2, 3...)
          Container(
            width: _rowNumWidth,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelectedRow ? _excelGreen.withValues(alpha: 0.18) : gutterBg,
              border: Border(
                right: BorderSide(color: borderColor),
                bottom: BorderSide(color: borderColor),
              ),
            ),
            child: Text(
              '${rIdx + 1}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelectedRow ? FontWeight.w800 : FontWeight.w500,
                color: isSelectedRow ? _excelGreen : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          // Cells
          ..._currentCols.asMap().entries.map((final entry) {
            final cIdx = entry.key;
            final col = entry.value;
            final isActive = _selRow == rIdx && _selCol == cIdx;
            final editable = _isCellEditable(rIdx, cIdx);

            // Special action / dropdown cells
            if (_activeSheet == _SheetType.dailySales && cIdx == 8) {
              final dRow = _dailyRows[rIdx];
              return Container(
                width: col.width,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(color: borderColor),
                    bottom: BorderSide(color: borderColor),
                  ),
                ),
                child: TextButton(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  onPressed: () => context.go('/shopkeeper/daily-analytics?date=${dRow.date}'),
                  child: const Text('Graphs →', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                ),
              );
            }

            if (_activeSheet == _SheetType.expenses && cIdx == 1) {
              final eRow = _expenseRows[rIdx];
              return Container(
                width: col.width,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isActive ? _excelGreen : borderColor,
                    width: isActive ? 2 : 0.5,
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    isDense: true,
                    value: _expenseCategories.contains(eRow.category) ? eRow.category : 'Other',
                    style: theme.textTheme.bodySmall,
                    items: _expenseCategories
                        .map((final c) => DropdownMenuItem(value: c, child: Text(c, overflow: TextOverflow.ellipsis)))
                        .toList(),
                    onChanged: (final val) {
                      if (val != null) {
                        setState(() {
                          eRow.category = val;
                          eRow.dirty = true;
                        });
                      }
                    },
                  ),
                ),
              );
            }

            if (_activeSheet == _SheetType.expenses && cIdx == 4) {
              return Container(
                width: col.width,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(color: borderColor),
                    bottom: BorderSide(color: borderColor),
                  ),
                ),
                child: IconButton(
                  tooltip: 'Delete row',
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.delete_outline_rounded, size: 17, color: AppColors.danger),
                  onPressed: () => _deleteExpense(_expenseRows[rIdx]),
                ),
              );
            }

            // Active Inline Editor right inside the Excel cell!
            if (isActive && editable) {
              return Container(
                width: col.width,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  border: Border.all(color: _excelGreen, width: 2),
                ),
                child: TextField(
                  controller: _activeCellCtrl,
                  focusNode: _gridFocusNode,
                  keyboardType: col.numeric
                      ? const TextInputType.numberWithOptions(decimal: true)
                      : TextInputType.text,
                  textAlign: col.numeric ? TextAlign.right : TextAlign.left,
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: (final val) => _applyCellValue(rIdx, cIdx, val),
                  onSubmitted: (final _) => _commitAndMoveDown(),
                ),
              );
            }

            final displayText = _displayCellText(rIdx, cIdx);
            final isPosDate = _activeSheet == _SheetType.dailySales &&
                cIdx == 0 &&
                _dailyRows[rIdx].source == 'pos';

            return InkWell(
              onTap: () => _selectCell(rIdx, cIdx),
              child: Container(
                width: col.width,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                alignment: col.numeric ? Alignment.centerRight : Alignment.centerLeft,
                decoration: BoxDecoration(
                  border: isActive
                      ? Border.all(color: _excelGreen, width: 2)
                      : Border(
                          right: BorderSide(color: borderColor),
                          bottom: BorderSide(color: borderColor),
                        ),
                ),
                child: Text(
                  isPosDate ? '$displayText 🔒' : displayText,
                  style: TextStyle(
                    fontSize: 12.2,
                    fontFeatures: col.numeric ? const [FontFeature.tabularFigures()] : null,
                    fontWeight: col.readOnly ? FontWeight.w700 : FontWeight.w500,
                    color: col.readOnly ? AppColors.primaryTeal : null,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  String _displayCellText(final int row, final int col) {
    if (_activeSheet == _SheetType.dailySales) {
      final r = _dailyRows[row];
      return switch (col) {
        0 => r.date,
        1 => CurrencyFormatter.formatPaise(r.grossPaise, showDecimals: false),
        2 => '${r.orders}',
        3 => CurrencyFormatter.formatPaise(r.discountsPaise, showDecimals: false),
        4 => CurrencyFormatter.formatPaise(r.refundsPaise, showDecimals: false),
        5 => CurrencyFormatter.formatPaise(r.netPaise, showDecimals: false),
        6 => CurrencyFormatter.formatPaise(r.aovPaise, showDecimals: false),
        7 => r.customers?.toString() ?? '—',
        _ => '',
      };
    }
    if (_activeSheet == _SheetType.expenses) {
      final r = _expenseRows[row];
      return switch (col) {
        0 => r.date,
        1 => r.category,
        2 => CurrencyFormatter.formatPaise(r.amountPaise, showDecimals: false),
        3 => r.description.isEmpty ? '—' : r.description,
        _ => '',
      };
    }
    final r = _catalogRows[row];
    final mPct = r.marginPercent;
    return switch (col) {
      0 => r.name.isEmpty ? '(tap to name)' : r.name,
      1 => r.category.isEmpty ? '—' : r.category,
      2 => CurrencyFormatter.formatPaise(r.sellingPricePaise, showDecimals: false),
      3 => r.unitCostPaise != null ? CurrencyFormatter.formatPaise(r.unitCostPaise!, showDecimals: false) : 'Add cost',
      4 => r.marginPaise != null ? CurrencyFormatter.formatPaise(r.marginPaise!, showDecimals: false) : '—',
      5 => mPct != null ? '${mPct.toStringAsFixed(0)}%' : 'N/A',
      6 => r.status.toUpperCase(),
      _ => '',
    };
  }

  Widget _buildTotalsFooter(final Color borderColor, final Color headerBg) {
    final cells = <Widget>[];
    if (_activeSheet == _SheetType.dailySales) {
      final sumGross = _dailyRows.fold<int>(0, (final s, final r) => s + r.grossPaise);
      final sumOrd = _dailyRows.fold<int>(0, (final s, final r) => s + r.orders);
      final sumDisc = _dailyRows.fold<int>(0, (final s, final r) => s + r.discountsPaise);
      final sumRef = _dailyRows.fold<int>(0, (final s, final r) => s + r.refundsPaise);
      final sumNet = _dailyRows.fold<int>(0, (final s, final r) => s + r.netPaise);
      final avgAov = DataSheetCsv.computeAovPaise(netSalesPaise: sumNet, orders: sumOrd);
      final sumCust = _dailyRows.fold<int>(0, (final s, final r) => s + (r.customers ?? 0));
      final vals = [
        'TOTAL',
        CurrencyFormatter.formatPaise(sumGross, showDecimals: false),
        '$sumOrd',
        CurrencyFormatter.formatPaise(sumDisc, showDecimals: false),
        CurrencyFormatter.formatPaise(sumRef, showDecimals: false),
        CurrencyFormatter.formatPaise(sumNet, showDecimals: false),
        CurrencyFormatter.formatPaise(avgAov, showDecimals: false),
        '$sumCust',
        '—',
      ];
      for (var i = 0; i < _dailyCols.length; i++) {
        cells.add(_footerCell(vals[i], _dailyCols[i], borderColor, highlight: i == 5 || i == 6));
      }
    } else if (_activeSheet == _SheetType.expenses) {
      final sumExp = _expenseRows.fold<int>(0, (final s, final r) => s + r.amountPaise);
      final vals = ['TOTAL', '${_expenseRows.length} rows', CurrencyFormatter.formatPaise(sumExp, showDecimals: false), '—', '—'];
      for (var i = 0; i < _expenseCols.length; i++) {
        cells.add(_footerCell(vals[i], _expenseCols[i], borderColor, highlight: i == 2));
      }
    } else {
      final withCost = _catalogRows.where((final c) => c.marginPercent != null).toList();
      final avgMargin = withCost.isNotEmpty
          ? withCost.fold<double>(0, (final s, final c) => s + c.marginPercent!) / withCost.length
          : null;
      final vals = [
        'SUMMARY',
        '${_catalogRows.length} items',
        '—',
        '—',
        '—',
        avgMargin != null ? '${avgMargin.toStringAsFixed(0)}% avg' : 'N/A',
        '—',
      ];
      for (var i = 0; i < _catalogCols.length; i++) {
        cells.add(_footerCell(vals[i], _catalogCols[i], borderColor, highlight: i == 5));
      }
    }

    return Container(
      height: 38,
      color: headerBg,
      child: Row(
        children: [
          Container(
            width: _rowNumWidth,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: borderColor, width: 1.5),
                right: BorderSide(color: borderColor),
              ),
            ),
            child: const Text('Σ', style: TextStyle(fontWeight: FontWeight.w900)),
          ),
          ...cells,
        ],
      ),
    );
  }

  Widget _footerCell(
    final String text,
    final _ColumnDef col,
    final Color borderColor, {
    final bool highlight = false,
  }) {
    return Container(
      width: col.width,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: col.numeric ? Alignment.centerRight : Alignment.centerLeft,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: borderColor, width: 1.5),
          right: BorderSide(color: borderColor),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: highlight ? _excelGreen : null,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _SheetPickerCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String badge;
  final String meta;
  final VoidCallback onTap;
  final VoidCallback onImport;

  const _SheetPickerCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.meta,
    required this.onTap,
    required this.onImport,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    return VyaparSurface(
      onTap: onTap,
      topAccentColor: color,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                    VyaparStatusBadge(label: badge, color: color),
                  ],
                ),
                const SizedBox(height: 4),
                Text(subtitle, style: theme.textTheme.bodySmall),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        meta,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                      onPressed: onImport,
                      icon: const Icon(Icons.upload_file_rounded, size: 15),
                      label: const Text('Import CSV'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveMetricPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _LiveMetricPill({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(final BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label: ',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        Text(
          value,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: color),
        ),
      ],
    );
  }
}

class _BottomSheetTab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _BottomSheetTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: active ? theme.colorScheme.surface : Colors.transparent,
          border: Border(
            top: BorderSide(
              color: active ? _excelGreen : Colors.transparent,
              width: 3,
            ),
            right: BorderSide(color: theme.dividerColor.withValues(alpha: 0.4)),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: active ? FontWeight.w800 : FontWeight.w500,
            color: active ? _excelGreen : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
