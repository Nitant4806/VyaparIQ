import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/data_sheet_csv.dart';
import '../../../core/utils/restaurant_purchase_model.dart';
import '../../providers/shopkeeper_providers.dart';
import 'purchase_setup_dialog.dart';

const Color _excelGreen = Color(0xFF107C41);

/// Restaurant-only Excel-style Daily Kitchen Purchase & Raw Material Cost Sheet.
///
/// Layout:
///   # | Date       | Paneer (kg / ₹) | Onion (kg / ₹) | ... | =Total kg | =Total ₹ | Food Cost %
///   1 | 2027-01-02 | 3 kg · ₹900     | 5 kg · ₹200    | ... | 8 kg      | ₹1,100   | 31%
///
/// One row = one day. Owners can add/remove/rename ingredient columns anytime.
class RestaurantPurchaseTab extends ConsumerStatefulWidget {
  final String businessId;
  final Map<String, int> netSalesByDatePaise;

  const RestaurantPurchaseTab({
    super.key,
    required this.businessId,
    this.netSalesByDatePaise = const {},
  });

  @override
  ConsumerState<RestaurantPurchaseTab> createState() =>
      _RestaurantPurchaseTabState();
}

class _RestaurantPurchaseTabState extends ConsumerState<RestaurantPurchaseTab> {
  PurchaseSheetConfig? _config;
  List<PurchaseDayRow> _rows = [];
  bool _loading = true;
  bool _saving = false;
  bool _showLiveGraphs = true;
  bool _hasUnsaved = false;

  String get _todayIso {
    final now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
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
    var cfg = await PurchaseLocalStore.loadConfig(widget.businessId);
    final rows = await PurchaseLocalStore.loadRows(widget.businessId);

    // Hydrate from cloud if restaurant_purchase_* tables are live
    try {
      final client = Supabase.instance.client;
      if (!cfg.setupCompleted) {
        final cloudCfg = await client
            .from('restaurant_purchase_configs')
            .select('config_json')
            .eq('business_id', widget.businessId)
            .maybeSingle();
        if (cloudCfg != null && cloudCfg['config_json'] is Map) {
          final parsed = PurchaseSheetConfig.fromJson(
            Map<String, dynamic>.from(cloudCfg['config_json'] as Map),
          );
          if (parsed.columns.isNotEmpty) {
            cfg = parsed;
            await PurchaseLocalStore.saveConfig(widget.businessId, cfg);
          }
        }
      }
      final cloudDays = await client
          .from('restaurant_purchase_days')
          .select('purchase_date, entries_json, note')
          .eq('business_id', widget.businessId)
          .order('purchase_date', ascending: false)
          .limit(60);

      final localByDate = {for (final r in rows) r.date: r};
      for (final d in cloudDays) {
        final iso = (d['purchase_date']?.toString() ?? '').split('T').first;
        if (iso.isEmpty || localByDate.containsKey(iso)) {
          continue;
        }
        final parsed = PurchaseDayRow.fromJson({
          'date': iso,
          'entries': d['entries_json'] ?? const {},
          'note': d['note'] ?? '',
        });
        rows.add(parsed);
        localByDate[iso] = parsed;
      }
    } catch (_) {
      // Offline, uninitialized client, or SQL migration 20270102000003 not applied yet — stay local-first.
    }

    // Ensure today's row exists right away so owners can type immediately
    if (!rows.any((final r) => r.date == _todayIso)) {
      rows.insert(0, PurchaseDayRow(date: _todayIso));
    }
    rows.sort((final a, final b) => b.date.compareTo(a.date));

    if (!mounted) {
      return;
    }
    setState(() {
      _config = cfg;
      _rows = rows;
      _loading = false;
    });

    if (!cfg.setupCompleted) {
      WidgetsBinding.instance.addPostFrameCallback((final _) {
        if (mounted) {
          _openSetupDialog();
        }
      });
    }
  }

  Future<void> _persistLocal() async {
    if (_config != null) {
      await PurchaseLocalStore.saveConfig(widget.businessId, _config!);
    }
    await PurchaseLocalStore.saveRows(widget.businessId, _rows);
  }

  Future<void> _openSetupDialog() async {
    final current = _config ?? PurchaseSheetConfig.defaultIndianRestaurant();
    final updated = await showPurchaseSetupDialog(
      context: context,
      initialConfig: current,
    );
    if (updated == null) {
      return;
    }
    setState(() {
      _config = updated;
      _hasUnsaved = true;
    });
    await PurchaseLocalStore.saveConfig(widget.businessId, updated);
    try {
      await Supabase.instance.client.rpc(
        'save_restaurant_purchase_config_rpc',
        params: {
          'p_business_id': widget.businessId,
          'p_config_json': updated.toJson(),
        },
      );
    } on Exception {
      // Saved locally; will sync when online / migration applied.
    }
  }

  Future<void> _addDayRow() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked == null) {
      return;
    }
    final iso =
        '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    if (_rows.any((final r) => r.date == iso)) {
      _showToast('Row for $iso already exists.', AppColors.warning);
      return;
    }
    setState(() {
      _rows.add(PurchaseDayRow(date: iso, dirty: true));
      _rows.sort((final a, final b) => b.date.compareTo(a.date));
      _hasUnsaved = true;
    });
    await _persistLocal();
  }

  Future<void> _removeDayRow(final PurchaseDayRow row) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (final ctx) => AlertDialog(
        title: Text('Remove ${row.date}?'),
        content: const Text(
          'This removes this day from your kitchen purchase sheet.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirm != true) {
      return;
    }
    setState(() {
      _rows.removeWhere((final r) => r.date == row.date);
      _hasUnsaved = true;
    });
    await _persistLocal();
  }

  Future<void> _editCell(final PurchaseDayRow row, final PurchaseColumn col) async {
    final existing = row.entries[col.id] ?? const PurchaseCellEntry();
    final result = await showDialog<PurchaseCellEntry>(
      context: context,
      builder: (final _) => _PurchaseCellDialog(
        title: '${col.name} • ${row.date}',
        unit: col.unit,
        initial: existing,
      ),
    );
    if (result == null) {
      return;
    }
    setState(() {
      if (result.isEmpty) {
        row.entries.remove(col.id);
      } else {
        row.entries[col.id] = result;
      }
      row.dirty = true;
      _hasUnsaved = true;
    });
    await _persistLocal();
  }

  Future<void> _editNote(final PurchaseDayRow row) async {
    final updated = await showDialog<String>(
      context: context,
      builder: (final _) => _PurchaseNoteDialog(
        date: row.date,
        initialNote: row.note,
      ),
    );
    if (updated == null) {
      return;
    }
    setState(() {
      row.note = updated;
      row.dirty = true;
      _hasUnsaved = true;
    });
    await _persistLocal();
  }

  Future<void> _saveAndSync() async {
    final cfg = _config;
    if (cfg == null) {
      return;
    }
    setState(() => _saving = true);
    await _persistLocal();

    final toSync = _rows.where((final r) => r.dirty || r.date == _todayIso).toList();
    var syncedCount = 0;
    var migrationPending = false;
    String? syncError;

    for (final r in toSync) {
      try {
        await Supabase.instance.client.rpc(
          'sync_restaurant_purchase_day_rpc',
          params: {
            'p_business_id': widget.businessId,
            'p_purchase_date': r.date,
            'p_config_json': cfg.toJson(),
            'p_entries_json': r.toJson()['entries'],
            'p_note': r.note,
          },
        );
        r.dirty = false;
        syncedCount++;
      } on PostgrestException catch (e) {
        if (e.code == 'PGRST202' || e.code == '42883') {
          migrationPending = true;
          break;
        }
        syncError = e.message;
      } on Exception catch (e) {
        syncError = e.toString();
      }
    }

    if (syncedCount > 0) {
      await _persistLocal();
      await ref
          .read(shopkeeperDashboardProvider.notifier)
          .refreshDashboard(widget.businessId);
    }

    if (!mounted) {
      return;
    }
    setState(() {
      _saving = false;
      _hasUnsaved = _rows.any((final r) => r.dirty);
    });

    if (migrationPending) {
      _showToast(
        'Saved on this device! Run 20270102000003_restaurant_purchase_sheet.sql on Supabase to enable cloud expense sync.',
        AppColors.warning,
      );
    } else if (syncError != null) {
      _showToast('Saved locally; cloud sync issue: $syncError', AppColors.warning);
    } else {
      _showToast(
        'Synced $syncedCount day(s) of kitchen purchases & updated Raw Materials expenses!',
        _excelGreen,
      );
    }
  }

  Future<void> _exportCsv() async {
    final cfg = _config;
    if (cfg == null) {
      return;
    }
    final csv = exportPurchasesToCsv(config: cfg, rows: _rows);
    final fileName = 'vyapariq_kitchen_purchases_$_todayIso.csv';
    if (kIsWeb) {
      await Clipboard.setData(ClipboardData(text: csv));
      _showToast('Kitchen purchase CSV copied to clipboard — paste into Excel!', _excelGreen);
      return;
    }
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(utf8.encode(csv));
      await OpenFilex.open(file.path);
      _showToast('Exported $fileName', _excelGreen);
    } on Exception catch (e) {
      _showToast('Export error: $e', AppColors.danger);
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

  Color _foodCostColor(final double pct) {
    if (pct <= 35) {
      return AppColors.success;
    }
    if (pct <= 42) {
      return AppColors.warning;
    }
    return AppColors.danger;
  }

  @override
  Widget build(final BuildContext context) {
    if (_loading || _config == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final cfg = _config!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = isDark ? const Color(0xFF2D394B) : const Color(0xFFD0D7DE);
    final headerBg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF3F4F6);
    final summary = PurchaseSheetSummary.compute(config: cfg, rows: _rows);

    final totalSalesForPeriod = _rows.fold<int>(
      0,
      (final s, final r) => s + (widget.netSalesByDatePaise[r.date] ?? 0),
    );
    final overallFoodCostPct = PurchaseSheetSummary.computeFoodCostPercent(
      purchaseCostPaise: summary.totalCostPaise,
      netSalesPaise: totalSalesForPeriod,
    );

    var colIdx = 0;
    return Column(
      children: [
        // 1. Top action toolbar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(bottom: BorderSide(color: borderColor)),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                onPressed: _addDayRow,
                icon: const Icon(Icons.add_rounded, size: 16, color: _excelGreen),
                label: const Text('Add Day'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                onPressed: _openSetupDialog,
                icon: const Icon(Icons.view_column_rounded, size: 16, color: _excelGreen),
                label: const Text('Columns'),
              ),
              IconButton(
                tooltip: _showLiveGraphs ? 'Hide summary graphs' : 'Show summary graphs',
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  _showLiveGraphs ? Icons.bar_chart_rounded : Icons.bar_chart_outlined,
                  color: _showLiveGraphs ? _excelGreen : null,
                ),
                onPressed: () => setState(() => _showLiveGraphs = !_showLiveGraphs),
              ),
              IconButton(
                tooltip: 'Export Excel CSV',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.download_rounded),
                onPressed: _exportCsv,
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _hasUnsaved ? _excelGreen : AppColors.primaryTeal,
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: _saving ? null : _saveAndSync,
                icon: _saving
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.cloud_upload_rounded, size: 16),
                label: Text(_hasUnsaved ? 'Save & Sync*' : 'Save & Sync'),
              ),
            ],
          ),
        ),

        // 2. Live Insights & Cost Summary Strip
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0F261A) : const Color(0xFFEBF7EF),
            border: Border(bottom: BorderSide(color: borderColor)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 14,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Total: ${CurrencyFormatter.formatPaise(summary.totalCostPaise, showDecimals: false)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: _excelGreen,
                      fontSize: 13.5,
                    ),
                  ),
                  Text(
                    '${summary.dayCount} day(s) • ${PurchaseSheetSummary.formatWeight(summary.totalKg)} kg',
                    style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  if (overallFoodCostPct != null)
                    _MiniTag(
                      icon: Icons.pie_chart_outline_rounded,
                      text:
                          'Food Cost: ${overallFoodCostPct.toStringAsFixed(0)}% (target 28–35%)',
                      color: _foodCostColor(overallFoodCostPct),
                    ),
                  if (summary.topSpendItem != null)
                    _MiniTag(
                      icon: Icons.local_fire_department_rounded,
                      text:
                          'Top spend: ${summary.topSpendItem!.name} (${CurrencyFormatter.formatPaise(summary.topSpendItem!.totalCostPaise, showDecimals: false)})',
                      color: AppColors.warning,
                    ),
                  if (summary.biggestRateSpike != null)
                    _MiniTag(
                      icon: Icons.trending_up_rounded,
                      text:
                          'Rate jump: ${summary.biggestRateSpike!.name} +${summary.biggestRateSpike!.latestSpikePercent!.toStringAsFixed(0)}%',
                      color: AppColors.danger,
                    ),
                ],
              ),
              if (_showLiveGraphs && summary.topSpendItem != null) ...[
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildSpendBarsCard(theme, borderColor, summary),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),

        // 3. Helper bar
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          color: headerBg,
          child: Text(
            '1 row = 1 day • Tap any item cell to enter weight (kg) & price (₹) — rate/kg calculates live!',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),

        // 4. Authentic Excel Grid
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: 40 + 104 + (cfg.columns.length * 116) + 88 + 98 + 88 + 140 + 48,
              child: Column(
                children: [
                  // A/B/C letter header row
                  Container(
                    height: 24,
                    color: headerBg,
                    child: Row(
                      children: [
                        _hdrBox('', 40, borderColor),
                        _hdrBox(_colLetter(colIdx++), 104, borderColor),
                        ...cfg.columns.map(
                          (final _) => _hdrBox(_colLetter(colIdx++), 116, borderColor),
                        ),
                        _hdrBox(_colLetter(colIdx++), 88, borderColor),
                        _hdrBox(_colLetter(colIdx++), 98, borderColor),
                        _hdrBox(_colLetter(colIdx++), 88, borderColor),
                        _hdrBox(_colLetter(colIdx++), 140, borderColor),
                        _hdrBox('', 48, borderColor),
                      ],
                    ),
                  ),
                  // Column title row
                  Container(
                    height: 44,
                    color: headerBg,
                    child: Row(
                      children: [
                        _hdrBox('#', 40, borderColor, bold: true),
                        _titleBox('Date', '1 row/day', 104, borderColor),
                        ...cfg.columns.map(
                          (final c) => _titleBox(c.name, '${c.unit} • ₹', 116, borderColor),
                        ),
                        _titleBox('= Total kg', 'auto', 88, borderColor, accent: true),
                        _titleBox('= Total ₹', 'auto', 98, borderColor, accent: true),
                        _titleBox('Food Cost', 'vs sales', 88, borderColor, accent: true),
                        _titleBox('Note', 'mandi/info', 140, borderColor),
                        _hdrBox('', 48, borderColor),
                      ],
                    ),
                  ),
                  // Day rows
                  Expanded(
                    child: ListView.builder(
                      itemCount: _rows.length,
                      itemBuilder: (final ctx, final idx) {
                        final r = _rows[idx];
                        final dayTotal = r.dayTotalCostPaise(cfg.columns);
                        final dayKg = r.dayTotalKg(cfg.columns);
                        final daySales = widget.netSalesByDatePaise[r.date] ?? 0;
                        final dayFcPct = PurchaseSheetSummary.computeFoodCostPercent(
                          purchaseCostPaise: dayTotal,
                          netSalesPaise: daySales,
                        );
                        return Container(
                          height: 48,
                          color: idx.isOdd
                              ? theme.colorScheme.surfaceContainerLowest
                              : theme.colorScheme.surface,
                          child: Row(
                            children: [
                              _rowNumBox('${idx + 1}', 40, headerBg, borderColor),
                              // Date cell
                              Container(
                                width: 104,
                                height: 48,
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                decoration: BoxDecoration(
                                  border: Border(
                                    right: BorderSide(color: borderColor),
                                    bottom: BorderSide(color: borderColor),
                                  ),
                                ),
                                child: Text(
                                  r.date,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: r.date == _todayIso
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: r.date == _todayIso ? _excelGreen : null,
                                  ),
                                ),
                              ),
                              // Ingredient cells
                              ...cfg.columns.map((final c) {
                                final e = r.entries[c.id];
                                final hasData = e != null && !e.isEmpty;
                                final rate = e?.ratePerUnitPaise;
                                return InkWell(
                                  onTap: () => _editCell(r, c),
                                  child: Container(
                                    width: 116,
                                    height: 48,
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                    alignment: Alignment.centerRight,
                                    decoration: BoxDecoration(
                                      color: hasData
                                          ? _excelGreen.withValues(alpha: 0.08)
                                          : null,
                                      border: Border(
                                        right: BorderSide(color: borderColor),
                                        bottom: BorderSide(color: borderColor),
                                      ),
                                    ),
                                    child: hasData
                                        ? Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            crossAxisAlignment: CrossAxisAlignment.end,
                                            children: [
                                              Text(
                                                '${PurchaseSheetSummary.formatWeight(e.weightKg)} ${c.unit} · ${CurrencyFormatter.formatPaise(e.costPaise, showDecimals: false)}',
                                                style: const TextStyle(
                                                  fontSize: 10.5,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              if (rate != null)
                                                Text(
                                                  '${CurrencyFormatter.formatPaise(rate, showDecimals: false)}/${c.unit}',
                                                  style: TextStyle(
                                                    fontSize: 9.5,
                                                    color: theme.colorScheme.onSurfaceVariant,
                                                  ),
                                                ),
                                            ],
                                          )
                                        : Text(
                                            '—',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: theme.colorScheme.onSurfaceVariant
                                                  .withValues(alpha: 0.45),
                                            ),
                                          ),
                                  ),
                                );
                              }),
                              // Auto total kg
                              _autoBox(
                                '${PurchaseSheetSummary.formatWeight(dayKg)} kg',
                                88,
                                borderColor,
                                muted: dayKg <= 0,
                              ),
                              // Auto total ₹
                              _autoBox(
                                CurrencyFormatter.formatPaise(dayTotal, showDecimals: false),
                                98,
                                borderColor,
                                highlight: dayTotal > 0,
                              ),
                              // Food cost %
                              Container(
                                width: 88,
                                height: 48,
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                decoration: BoxDecoration(
                                  border: Border(
                                    right: BorderSide(color: borderColor),
                                    bottom: BorderSide(color: borderColor),
                                  ),
                                ),
                                child: Text(
                                  dayFcPct != null
                                      ? '${dayFcPct.toStringAsFixed(0)}%'
                                      : '—',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: dayFcPct != null
                                        ? _foodCostColor(dayFcPct)
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              // Note cell
                              InkWell(
                                onTap: () => _editNote(r),
                                child: Container(
                                  width: 140,
                                  height: 48,
                                  alignment: Alignment.centerLeft,
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  decoration: BoxDecoration(
                                    border: Border(
                                      right: BorderSide(color: borderColor),
                                      bottom: BorderSide(color: borderColor),
                                    ),
                                  ),
                                  child: Text(
                                    r.note.isEmpty ? 'Add note…' : r.note,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: r.note.isEmpty
                                          ? theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5)
                                          : null,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              // Delete day button
                              SizedBox(
                                width: 48,
                                child: IconButton(
                                  tooltip: 'Remove day',
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 16,
                                    color: AppColors.danger,
                                  ),
                                  onPressed: () => _removeDayRow(r),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  // Pinned Σ Totals footer
                  Container(
                    height: 44,
                    color: headerBg,
                    child: Row(
                      children: [
                        _footerBox('Σ', 40, borderColor, bold: true),
                        _footerBox('${_rows.length} day(s)', 104, borderColor),
                        ...cfg.columns.map((final c) {
                          final st = summary.stats.firstWhere(
                            (final s) => s.columnId == c.id,
                            orElse: () => IngredientStat(
                              columnId: c.id,
                              name: c.name,
                              unit: c.unit,
                              totalWeight: 0,
                              totalCostPaise: 0,
                            ),
                          );
                          return Container(
                            width: 116,
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            alignment: Alignment.centerRight,
                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(color: borderColor, width: 1.5),
                                right: BorderSide(color: borderColor),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${PurchaseSheetSummary.formatWeight(st.totalWeight)} ${c.unit}',
                                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
                                ),
                                Text(
                                  CurrencyFormatter.formatPaise(st.totalCostPaise, showDecimals: false),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: _excelGreen,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        _footerBox(
                          '${PurchaseSheetSummary.formatWeight(summary.totalKg)} kg',
                          88,
                          borderColor,
                        ),
                        _footerBox(
                          CurrencyFormatter.formatPaise(summary.totalCostPaise, showDecimals: false),
                          98,
                          borderColor,
                          highlight: true,
                        ),
                        _footerBox(
                          overallFoodCostPct != null
                              ? '${overallFoodCostPct.toStringAsFixed(0)}%'
                              : '—',
                          88,
                          borderColor,
                        ),
                        _footerBox(
                          'Avg ${CurrencyFormatter.formatPaise(summary.avgDailyCostPaise, showDecimals: false)}/d',
                          140,
                          borderColor,
                        ),
                        _footerBox('', 48, borderColor),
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

  Widget _buildSpendBarsCard(
    final ThemeData theme,
    final Color borderColor,
    final PurchaseSheetSummary summary,
  ) {
    final top = summary.stats.where((final s) => s.totalCostPaise > 0).toList()
      ..sort((final a, final b) => b.totalCostPaise.compareTo(a.totalCostPaise));
    final visible = top.take(5).toList();
    final maxCost = visible.isEmpty ? 1 : visible.first.totalCostPaise;

    return Container(
      width: 280,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Top Ingredient Spend (avg ₹/unit)',
            style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          ...visible.map((final s) {
            final ratio = (s.totalCostPaise / maxCost).clamp(0.05, 1.0);
            final avgText = s.avgRatePerUnitPaise != null
                ? ' @ ${CurrencyFormatter.formatPaise(s.avgRatePerUnitPaise!, showDecimals: false)}/${s.unit}'
                : '';
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  SizedBox(
                    width: 82,
                    child: Text(
                      s.name,
                      style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 7,
                        color: _excelGreen,
                        backgroundColor: _excelGreen.withValues(alpha: 0.14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${CurrencyFormatter.formatPaise(s.totalCostPaise, showDecimals: false)}$avgText',
                    style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _hdrBox(final String label, final double width, final Color border, {final bool bold = false}) {
    return Container(
      width: width,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(color: border),
          bottom: BorderSide(color: border),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: bold ? FontWeight.w900 : FontWeight.w600),
      ),
    );
  }

  Widget _titleBox(
    final String title,
    final String sub,
    final double width,
    final Color border, {
    final bool accent = false,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(color: border),
          bottom: BorderSide(color: border, width: 1.5),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: accent ? _excelGreen : null,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            sub,
            style: const TextStyle(fontSize: 9.5, color: Colors.grey),
            maxLines: 1,
          ),
        ],
      ),
    );
  }

  Widget _rowNumBox(final String text, final double width, final Color bg, final Color border) {
    return Container(
      width: width,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        border: Border(
          right: BorderSide(color: border),
          bottom: BorderSide(color: border),
        ),
      ),
      child: Text(text, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }

  Widget _autoBox(
    final String text,
    final double width,
    final Color border, {
    final bool highlight = false,
    final bool muted = false,
  }) {
    return Container(
      width: width,
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.centerRight,
      decoration: BoxDecoration(
        color: highlight ? _excelGreen.withValues(alpha: 0.08) : null,
        border: Border(
          right: BorderSide(color: border),
          bottom: BorderSide(color: border),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: highlight ? _excelGreen : (muted ? Colors.grey : null),
        ),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _footerBox(
    final String text,
    final double width,
    final Color border, {
    final bool bold = false,
    final bool highlight = false,
  }) {
    return Container(
      width: width,
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: bold ? Alignment.center : Alignment.centerRight,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: border, width: 1.5),
          right: BorderSide(color: border),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: highlight ? _excelGreen : null,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _PurchaseCellDialog extends StatefulWidget {
  final String title;
  final String unit;
  final PurchaseCellEntry initial;

  const _PurchaseCellDialog({
    required this.title,
    required this.unit,
    required this.initial,
  });

  @override
  State<_PurchaseCellDialog> createState() => _PurchaseCellDialogState();
}

class _PurchaseCellDialogState extends State<_PurchaseCellDialog> {
  late final TextEditingController _weightCtrl;
  late final TextEditingController _costCtrl;
  late final TextEditingController _rateCtrl;

  @override
  void initState() {
    super.initState();
    _weightCtrl = TextEditingController(
      text: widget.initial.weightKg > 0
          ? PurchaseSheetSummary.formatWeight(widget.initial.weightKg)
          : '',
    );
    _costCtrl = TextEditingController(
      text: widget.initial.costPaise > 0
          ? DataSheetCsv.formatPaisePlain(widget.initial.costPaise)
          : '',
    );
    _rateCtrl = TextEditingController(
      text: widget.initial.ratePerUnitPaise != null
          ? DataSheetCsv.formatPaisePlain(widget.initial.ratePerUnitPaise!)
          : '',
    );
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    _costCtrl.dispose();
    _rateCtrl.dispose();
    super.dispose();
  }

  void _recalcCostFromRate() {
    final w = double.tryParse(_weightCtrl.text.trim()) ?? 0;
    final rateP = DataSheetCsv.parseRupeesToPaise(_rateCtrl.text) ?? 0;
    if (w > 0 && rateP > 0) {
      _costCtrl.text = DataSheetCsv.formatPaisePlain((w * rateP).round());
    }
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
            controller: _weightCtrl,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Quantity / Weight (${widget.unit})',
              hintText: 'e.g. 5.5',
              suffixText: widget.unit,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _costCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Total Price Paid (₹)',
              hintText: 'e.g. 1650',
              prefixText: '₹',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _rateCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (final _) => _recalcCostFromRate(),
            decoration: InputDecoration(
              labelText: 'OR Price per ${widget.unit} (auto-fills total)',
              hintText: 'e.g. 300',
              prefixText: '₹',
              suffixText: '/${widget.unit}',
            ),
          ),
        ],
      ),
      actions: [
        if (!widget.initial.isEmpty)
          TextButton(
            onPressed: () => Navigator.pop(context, const PurchaseCellEntry()),
            child: const Text('Clear', style: TextStyle(color: AppColors.danger)),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: _excelGreen),
          onPressed: () {
            final w = double.tryParse(_weightCtrl.text.trim()) ?? 0;
            var costP = DataSheetCsv.parseRupeesToPaise(_costCtrl.text) ?? 0;
            if (costP <= 0 && w > 0) {
              final rateP = DataSheetCsv.parseRupeesToPaise(_rateCtrl.text) ?? 0;
              if (rateP > 0) {
                costP = (w * rateP).round();
              }
            }
            Navigator.pop(
              context,
              PurchaseCellEntry(
                weightKg: w < 0 ? 0 : w,
                costPaise: costP < 0 ? 0 : costP,
              ),
            );
          },
          child: const Text('Save Cell'),
        ),
      ],
    );
  }
}

class _PurchaseNoteDialog extends StatefulWidget {
  final String date;
  final String initialNote;

  const _PurchaseNoteDialog({
    required this.date,
    required this.initialNote,
  });

  @override
  State<_PurchaseNoteDialog> createState() => _PurchaseNoteDialogState();
}

class _PurchaseNoteDialogState extends State<_PurchaseNoteDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialNote);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    return AlertDialog(
      title: Text('Note • ${widget.date}'),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        maxLines: 2,
        decoration: const InputDecoration(
          hintText: 'e.g. Mandi rate high, wedding catering bulk order',
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: _excelGreen),
          onPressed: () => Navigator.pop(context, _ctrl.text.trim()),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _MiniTag extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _MiniTag({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(final BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
          ),
        ],
      ),
    );
  }
}
