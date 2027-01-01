import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'data_sheet_csv.dart';

/// One configurable raw-material / purchase column for Indian restaurants
/// (e.g. Paneer [kg], Chicken [kg], Onion [kg], Cooking Oil [L], LPG Gas [cyl]).
class PurchaseColumn {
  final String id;
  String name;
  String unit; // kg | L | pcs | pkt | cyl

  PurchaseColumn({
    required this.id,
    required this.name,
    this.unit = 'kg',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'unit': unit,
      };

  factory PurchaseColumn.fromJson(final Map<String, dynamic> json) =>
      PurchaseColumn(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        unit: (json['unit']?.toString().trim().isNotEmpty ?? false)
            ? json['unit'].toString().trim()
            : 'kg',
      );

  PurchaseColumn copy() => PurchaseColumn(id: id, name: name, unit: unit);
}

/// One cell value: weight/quantity purchased + total price paid (integer paise).
class PurchaseCellEntry {
  final double weightKg; // quantity in column's unit (default kg)
  final int costPaise;

  const PurchaseCellEntry({
    this.weightKg = 0,
    this.costPaise = 0,
  });

  bool get isEmpty => weightKg <= 0 && costPaise <= 0;

  /// Implied price per unit (e.g. ₹/kg) in paise, or null if weight is 0.
  int? get ratePerUnitPaise =>
      weightKg > 0 && costPaise > 0 ? (costPaise / weightKg).round() : null;

  Map<String, dynamic> toJson() => {
        'weight_kg': weightKg,
        'cost_paise': costPaise,
      };

  factory PurchaseCellEntry.fromJson(final Map<String, dynamic> json) =>
      PurchaseCellEntry(
        weightKg: (json['weight_kg'] as num?)?.toDouble() ?? 0,
        costPaise: (json['cost_paise'] as num?)?.toInt() ?? 0,
      );
}

/// One row = ONE DAY of restaurant raw material purchases.
class PurchaseDayRow {
  String date; // YYYY-MM-DD
  final Map<String, PurchaseCellEntry> entries; // columnId -> weight + cost
  String note;
  bool dirty;

  PurchaseDayRow({
    required this.date,
    final Map<String, PurchaseCellEntry>? entries,
    this.note = '',
    this.dirty = false,
  }) : entries = entries ?? {};

  int dayTotalCostPaise(final List<PurchaseColumn> cols) {
    var sum = 0;
    for (final c in cols) {
      sum += entries[c.id]?.costPaise ?? 0;
    }
    return sum;
  }

  /// Sums weight strictly for columns measured in kg (so L/pcs/cyl aren't mixed).
  double dayTotalKg(final List<PurchaseColumn> cols) {
    var sum = 0.0;
    for (final c in cols) {
      if (c.unit.toLowerCase() == 'kg') {
        sum += entries[c.id]?.weightKg ?? 0;
      }
    }
    return sum;
  }

  Map<String, dynamic> toJson() => {
        'date': date,
        'entries': entries.map((final k, final v) => MapEntry(k, v.toJson())),
        'note': note,
      };

  factory PurchaseDayRow.fromJson(final Map<String, dynamic> json) =>
      PurchaseDayRow(
        date: (json['date']?.toString() ?? '').split('T').first,
        entries: (json['entries'] as Map? ?? const {}).map(
          (final k, final v) => MapEntry(
            k.toString(),
            v is Map
                ? PurchaseCellEntry.fromJson(Map<String, dynamic>.from(v))
                : const PurchaseCellEntry(),
          ),
        ),
        note: json['note']?.toString() ?? '',
      );
}

/// Saved per-restaurant column setup.
class PurchaseSheetConfig {
  final List<PurchaseColumn> columns;
  final bool setupCompleted;

  const PurchaseSheetConfig({
    required this.columns,
    this.setupCompleted = false,
  });

  Map<String, dynamic> toJson() => {
        'columns': columns.map((final c) => c.toJson()).toList(),
        'setup_completed': setupCompleted,
      };

  factory PurchaseSheetConfig.fromJson(final Map<String, dynamic> json) =>
      PurchaseSheetConfig(
        columns: (json['columns'] as List? ?? const [])
            .whereType<Map<dynamic, dynamic>>()
            .map((final m) => PurchaseColumn.fromJson(Map<String, dynamic>.from(m)))
            .where((final c) => c.id.isNotEmpty && c.name.isNotEmpty)
            .toList(),
        setupCompleted: json['setup_completed'] == true,
      );

  /// Practical Indian restaurant starter columns (editable anytime).
  factory PurchaseSheetConfig.defaultIndianRestaurant() => PurchaseSheetConfig(
        columns: [
          PurchaseColumn(id: 'ing_paneer', name: 'Paneer', unit: 'kg'),
          PurchaseColumn(id: 'ing_onion', name: 'Onion', unit: 'kg'),
          PurchaseColumn(id: 'ing_tomato', name: 'Tomato', unit: 'kg'),
          PurchaseColumn(id: 'ing_potato', name: 'Potato', unit: 'kg'),
          PurchaseColumn(id: 'ing_oil', name: 'Cooking Oil', unit: 'L'),
          PurchaseColumn(id: 'ing_milk', name: 'Milk / Dairy', unit: 'L'),
          PurchaseColumn(id: 'ing_flour', name: 'Atta / Maida', unit: 'kg'),
          PurchaseColumn(id: 'ing_rice', name: 'Rice / Dal', unit: 'kg'),
          PurchaseColumn(id: 'ing_spices', name: 'Masala / Spices', unit: 'kg'),
          PurchaseColumn(id: 'ing_gas', name: 'LPG Gas', unit: 'cyl'),
        ],
      );
}

class IngredientStat {
  final String columnId;
  final String name;
  final String unit;
  final double totalWeight;
  final int totalCostPaise;
  final int? avgRatePerUnitPaise;
  final int? latestRatePerUnitPaise;
  final double? latestSpikePercent; // >0 means latest day cost/kg jumped vs prior avg

  const IngredientStat({
    required this.columnId,
    required this.name,
    required this.unit,
    required this.totalWeight,
    required this.totalCostPaise,
    this.avgRatePerUnitPaise,
    this.latestRatePerUnitPaise,
    this.latestSpikePercent,
  });
}

class PurchaseSheetSummary {
  final int dayCount;
  final int totalCostPaise;
  final double totalKg;
  final int avgDailyCostPaise;
  final List<IngredientStat> stats;
  final IngredientStat? topSpendItem;
  final IngredientStat? biggestRateSpike;

  const PurchaseSheetSummary({
    required this.dayCount,
    required this.totalCostPaise,
    required this.totalKg,
    required this.avgDailyCostPaise,
    required this.stats,
    this.topSpendItem,
    this.biggestRateSpike,
  });

  static PurchaseSheetSummary compute({
    required final PurchaseSheetConfig config,
    required final List<PurchaseDayRow> rows,
  }) {
    final sortedRows = [...rows]..sort((final a, final b) => b.date.compareTo(a.date));
    final activeDays = sortedRows
        .where((final r) => r.dayTotalCostPaise(config.columns) > 0)
        .toList();

    var grandCost = 0;
    var grandKg = 0.0;
    final stats = <IngredientStat>[];

    for (final col in config.columns) {
      var colWeight = 0.0;
      var colCost = 0;
      var priorWeight = 0.0;
      var priorCost = 0;
      int? latestRate;
      var sawLatest = false;

      for (final r in sortedRows) {
        final e = r.entries[col.id];
        if (e == null || e.isEmpty) {
          continue;
        }
        colWeight += e.weightKg;
        colCost += e.costPaise;

        if (!sawLatest && e.ratePerUnitPaise != null) {
          latestRate = e.ratePerUnitPaise;
          sawLatest = true;
        } else if (e.weightKg > 0 && e.costPaise > 0) {
          priorWeight += e.weightKg;
          priorCost += e.costPaise;
        }
      }

      grandCost += colCost;
      if (col.unit.toLowerCase() == 'kg') {
        grandKg += colWeight;
      }

      final avgRate =
          colWeight > 0 && colCost > 0 ? (colCost / colWeight).round() : null;
      double? spikePct;
      if (latestRate != null && priorWeight > 0 && priorCost > 0) {
        final priorAvg = priorCost / priorWeight;
        if (priorAvg > 0) {
          spikePct = ((latestRate - priorAvg) / priorAvg) * 100;
        }
      }

      stats.add(
        IngredientStat(
          columnId: col.id,
          name: col.name,
          unit: col.unit,
          totalWeight: colWeight,
          totalCostPaise: colCost,
          avgRatePerUnitPaise: avgRate,
          latestRatePerUnitPaise: latestRate,
          latestSpikePercent: spikePct,
        ),
      );
    }

    final spentStats = stats.where((final s) => s.totalCostPaise > 0).toList()
      ..sort((final a, final b) => b.totalCostPaise.compareTo(a.totalCostPaise));

    final spikeCandidates = stats
        .where(
          (final s) =>
              s.latestSpikePercent != null && s.latestSpikePercent! >= 15.0,
        )
        .toList()
      ..sort(
        (final a, final b) =>
            (b.latestSpikePercent ?? 0).compareTo(a.latestSpikePercent ?? 0),
      );

    return PurchaseSheetSummary(
      dayCount: activeDays.length,
      totalCostPaise: grandCost,
      totalKg: grandKg,
      avgDailyCostPaise:
          activeDays.isEmpty ? 0 : (grandCost / activeDays.length).round(),
      stats: stats,
      topSpendItem: spentStats.isNotEmpty ? spentStats.first : null,
      biggestRateSpike:
          spikeCandidates.isNotEmpty ? spikeCandidates.first : null,
    );
  }

  static String formatWeight(final double value) {
    if (value <= 0) {
      return '0';
    }
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    final s = value.toStringAsFixed(2);
    return s.endsWith('0') ? s.substring(0, s.length - 1) : s;
  }

  /// Food Cost % = (Kitchen Purchase Cost ÷ Net Sales) × 100.
  /// Returns null when sales are missing/zero.
  static double? computeFoodCostPercent({
    required final int purchaseCostPaise,
    required final int netSalesPaise,
  }) {
    if (netSalesPaise <= 0 || purchaseCostPaise <= 0) {
      return null;
    }
    return (purchaseCostPaise / netSalesPaise) * 100;
  }
}

/// Exports the restaurant kitchen purchase workbook to RFC-4180 CSV with UTF-8 BOM.
String exportPurchasesToCsv({
  required final PurchaseSheetConfig config,
  required final List<PurchaseDayRow> rows,
}) {
  final headers = <String>['date'];
  for (final c in config.columns) {
    headers
      ..add('${c.name}_${c.unit}')
      ..add('${c.name}_inr');
  }
  headers
    ..add('day_total_kg')
    ..add('day_total_inr')
    ..add('note');

  final dataRows = <List<Object?>>[];
  final sorted = [...rows]..sort((final a, final b) => b.date.compareTo(a.date));
  for (final r in sorted) {
    final line = <Object?>[r.date];
    for (final c in config.columns) {
      final e = r.entries[c.id];
      line
        ..add(e != null && e.weightKg > 0 ? PurchaseSheetSummary.formatWeight(e.weightKg) : '0')
        ..add(e != null && e.costPaise > 0 ? DataSheetCsv.formatPaisePlain(e.costPaise) : '0');
    }
    line
      ..add(PurchaseSheetSummary.formatWeight(r.dayTotalKg(config.columns)))
      ..add(DataSheetCsv.formatPaisePlain(r.dayTotalCostPaise(config.columns)))
      ..add(r.note);
    dataRows.add(line);
  }
  return DataSheetCsv.encode(headers, dataRows);
}

/// Offline-first SharedPreferences store scoped strictly per business_id.
class PurchaseLocalStore {
  static String _cfgKey(final String businessId) =>
      'vyapar_purchase_cfg_$businessId';
  static String _rowsKey(final String businessId) =>
      'vyapar_purchase_rows_$businessId';

  static Future<PurchaseSheetConfig> loadConfig(final String businessId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cfgKey(businessId));
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          final parsed = PurchaseSheetConfig.fromJson(decoded);
          if (parsed.columns.isNotEmpty) {
            return parsed;
          }
        }
      } on FormatException {
        // Fallback to Indian restaurant defaults below.
      }
    }
    return PurchaseSheetConfig.defaultIndianRestaurant();
  }

  static Future<void> saveConfig(
    final String businessId,
    final PurchaseSheetConfig config,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cfgKey(businessId), jsonEncode(config.toJson()));
  }

  static Future<List<PurchaseDayRow>> loadRows(final String businessId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_rowsKey(businessId));
    if (raw == null || raw.isEmpty) {
      return [];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map<dynamic, dynamic>>()
            .map((final m) => PurchaseDayRow.fromJson(Map<String, dynamic>.from(m)))
            .toList()
          ..sort((final a, final b) => b.date.compareTo(a.date));
      }
    } on FormatException {
      return [];
    }
    return [];
  }

  static Future<void> saveRows(
    final String businessId,
    final List<PurchaseDayRow> rows,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _rowsKey(businessId),
      jsonEncode(rows.map((final r) => r.toJson()).toList()),
    );
  }
}
