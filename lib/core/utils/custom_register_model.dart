import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'data_sheet_csv.dart';

/// One configurable item / service column (e.g. "Hair Cut" @ ₹300).
class RegisterColumn {
  final String id;
  String name;
  int pricePaise;

  RegisterColumn({
    required this.id,
    required this.name,
    required this.pricePaise,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price_paise': pricePaise,
      };

  factory RegisterColumn.fromJson(final Map<String, dynamic> json) =>
      RegisterColumn(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        pricePaise: (json['price_paise'] as num?)?.toInt() ?? 0,
      );

  RegisterColumn copy() => RegisterColumn(
        id: id,
        name: name,
        pricePaise: pricePaise,
      );
}

/// One configurable staff / server column (e.g. "Kanubhai", "Jayeshbhai").
class RegisterStaff {
  final String id;
  String name;

  RegisterStaff({
    required this.id,
    required this.name,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
      };

  factory RegisterStaff.fromJson(final Map<String, dynamic> json) =>
      RegisterStaff(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
      );

  RegisterStaff copy() => RegisterStaff(id: id, name: name);
}

/// Saved per-business column schema (works offline immediately + syncs to DB).
class RegisterSheetConfig {
  final List<RegisterColumn> items;
  final List<RegisterStaff> staff;
  final bool setupCompleted;

  const RegisterSheetConfig({
    required this.items,
    required this.staff,
    this.setupCompleted = false,
  });

  Map<String, dynamic> toJson() => {
        'items': items.map((final e) => e.toJson()).toList(),
        'staff': staff.map((final e) => e.toJson()).toList(),
        'setup_completed': setupCompleted,
      };

  factory RegisterSheetConfig.fromJson(final Map<String, dynamic> json) =>
      RegisterSheetConfig(
        items: (json['items'] as List? ?? const [])
            .whereType<Map<dynamic, dynamic>>()
            .map((final m) => RegisterColumn.fromJson(Map<String, dynamic>.from(m)))
            .toList(),
        staff: (json['staff'] as List? ?? const [])
            .whereType<Map<dynamic, dynamic>>()
            .map((final m) => RegisterStaff.fromJson(Map<String, dynamic>.from(m)))
            .toList(),
        setupCompleted: json['setup_completed'] == true,
      );

  factory RegisterSheetConfig.defaultForCategory(final String? category) {
    switch ((category ?? '').toLowerCase()) {
      case 'salon':
        return RegisterSheetConfig(
          items: [
            RegisterColumn(id: 'svc_haircut', name: 'Hair Cut', pricePaise: 30000),
            RegisterColumn(id: 'svc_wash', name: 'Hair Wash', pricePaise: 10000),
            RegisterColumn(id: 'svc_beard', name: 'Beard Trim', pricePaise: 15000),
            RegisterColumn(id: 'svc_color', name: 'Hair Color', pricePaise: 120000),
            RegisterColumn(id: 'svc_facial', name: 'Facial', pricePaise: 80000),
          ],
          staff: [
            RegisterStaff(id: 'stf_1', name: 'Kanubhai'),
            RegisterStaff(id: 'stf_2', name: 'Jayeshbhai'),
          ],
        );
      case 'cafe':
        return RegisterSheetConfig(
          items: [
            RegisterColumn(id: 'itm_coffee', name: 'Coffee', pricePaise: 16000),
            RegisterColumn(id: 'itm_cold', name: 'Cold Brew', pricePaise: 19000),
            RegisterColumn(id: 'itm_tea', name: 'Tea', pricePaise: 10000),
            RegisterColumn(id: 'itm_sand', name: 'Sandwich', pricePaise: 22000),
            RegisterColumn(id: 'itm_pastry', name: 'Pastry', pricePaise: 14000),
          ],
          staff: [
            RegisterStaff(id: 'stf_1', name: 'Barista 1'),
            RegisterStaff(id: 'stf_2', name: 'Barista 2'),
          ],
        );
      default:
        return RegisterSheetConfig(
          items: [
            RegisterColumn(id: 'itm_thali', name: 'Gujarati Thali', pricePaise: 25000),
            RegisterColumn(id: 'itm_punjabi', name: 'Punjabi Thali', pricePaise: 28000),
            RegisterColumn(id: 'itm_paneer', name: 'Paneer Sabji', pricePaise: 22000),
            RegisterColumn(id: 'itm_dal', name: 'Dal Fry', pricePaise: 16000),
            RegisterColumn(id: 'itm_roti', name: 'Butter Naan', pricePaise: 5000),
            RegisterColumn(id: 'itm_rice', name: 'Jeera Rice', pricePaise: 15000),
            RegisterColumn(id: 'itm_bev', name: 'Lassi / Chaas', pricePaise: 6000),
          ],
          staff: [
            RegisterStaff(id: 'stf_1', name: 'Rameshbhai'),
            RegisterStaff(id: 'stf_2', name: 'Sureshbhai'),
          ],
        );
    }
  }
}

/// One bill row inside the custom Excel-like register.
/// Each item stores quantity (default 0; tap toggles 0 -> 1, + increments).
/// Each staff stores 0 or 1 (did this staff serve this bill?).
class RegisterRow {
  final String id;
  String time; // HH:mm (24h, powers hourly rush!)
  String customerRef; // optional Name or Phone for zero-QR repeat tracking
  final Map<String, int> itemQty;
  int discountPaise;
  final Map<String, int> staffWorked; // staffId -> 0 or 1
  String paymentMethod; // upi | cash | card
  String orderChannel; // dine_in | takeaway | delivery (used for restaurants)
  String note;

  RegisterRow({
    required this.id,
    required this.time,
    this.customerRef = '',
    final Map<String, int>? itemQty,
    this.discountPaise = 0,
    final Map<String, int>? staffWorked,
    this.paymentMethod = 'upi',
    this.orderChannel = 'dine_in',
    this.note = '',
  })  : itemQty = itemQty ?? {},
        staffWorked = staffWorked ?? {};

  int grossPaise(final List<RegisterColumn> cols) {
    var sum = 0;
    for (final c in cols) {
      final qty = itemQty[c.id] ?? 0;
      if (qty > 0) {
        sum += qty * c.pricePaise;
      }
    }
    return sum;
  }

  int netPaise(final List<RegisterColumn> cols) {
    final g = grossPaise(cols);
    final d = discountPaise.clamp(0, g);
    return g - d;
  }

  int get hourBucket {
    final parts = time.split(':');
    final h = parts.isNotEmpty ? int.tryParse(parts.first) : null;
    return (h != null && h >= 0 && h <= 23) ? h : 12;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'time': time,
        'customer_ref': customerRef,
        'item_qty': itemQty,
        'discount_paise': discountPaise,
        'staff_worked': staffWorked,
        'payment_method': paymentMethod,
        'order_channel': orderChannel,
        'note': note,
      };

  factory RegisterRow.fromJson(final Map<String, dynamic> json) => RegisterRow(
        id: json['id']?.toString() ?? '',
        time: json['time']?.toString() ?? '12:00',
        customerRef: json['customer_ref']?.toString() ?? '',
        itemQty: (json['item_qty'] as Map? ?? const {}).map(
          (final k, final v) => MapEntry(k.toString(), (v as num?)?.toInt() ?? 0),
        ),
        discountPaise: (json['discount_paise'] as num?)?.toInt() ?? 0,
        staffWorked: (json['staff_worked'] as Map? ?? const {}).map(
          (final k, final v) => MapEntry(k.toString(), (v as num?)?.toInt() ?? 0),
        ),
        paymentMethod: json['payment_method']?.toString() ?? 'upi',
        orderChannel: (json['order_channel']?.toString().trim().isNotEmpty ?? false)
            ? json['order_channel'].toString().trim().toLowerCase()
            : 'dine_in',
        note: json['note']?.toString() ?? '',
      );

  /// Normalizes phone digits (last 10) or lowercased name for matching repeats.
  static String normalizeCustomerKey(final String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return '';
    }
    final digits = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 10) {
      return digits.substring(digits.length - 10);
    }
    return trimmed.toLowerCase();
  }
}

class StaffStat {
  final String staffId;
  final String name;
  final int billsServed;
  final int attributedRevenuePaise;

  const StaffStat({
    required this.staffId,
    required this.name,
    required this.billsServed,
    required this.attributedRevenuePaise,
  });
}

class ItemStat {
  final String itemId;
  final String name;
  final int qty;
  final int revenuePaise;

  const ItemStat({
    required this.itemId,
    required this.name,
    required this.qty,
    required this.revenuePaise,
  });
}

class RegisterDaySummary {
  final int billCount;
  final int grossPaise;
  final int discountPaise;
  final int netPaise;
  final int aovPaise;
  final List<ItemStat> itemStats;
  final List<StaffStat> staffStats;
  final Map<int, int> hourlyBills;
  final Map<int, int> hourlyRevenuePaise;
  final Map<String, int> paymentMixPaise;
  final Map<String, int> channelMixPaise;
  final String? topChannel;
  final ItemStat? topItem;
  final ItemStat? lowestItem;
  final StaffStat? topStaff;
  final StaffStat? lowestStaff;
  final int? peakHour;
  final int newCustomers;
  final int returningCustomers;
  final int guestBills;
  final double repeatRatePercent;

  const RegisterDaySummary({
    required this.billCount,
    required this.grossPaise,
    required this.discountPaise,
    required this.netPaise,
    required this.aovPaise,
    required this.itemStats,
    required this.staffStats,
    required this.hourlyBills,
    required this.hourlyRevenuePaise,
    required this.paymentMixPaise,
    this.channelMixPaise = const {},
    this.topChannel,
    this.topItem,
    this.lowestItem,
    this.topStaff,
    this.lowestStaff,
    this.peakHour,
    this.newCustomers = 0,
    this.returningCustomers = 0,
    this.guestBills = 0,
    this.repeatRatePercent = 0,
  });

  static RegisterDaySummary compute({
    required final RegisterSheetConfig config,
    required final List<RegisterRow> rows,
    final Set<String> previouslySeenCustomerKeys = const {},
  }) {
    var gross = 0;
    var disc = 0;
    var net = 0;
    var bills = 0;
    final seenNew = <String>{};
    final seenReturning = <String>{};
    var guestBills = 0;

    final itemQty = <String, int>{for (final c in config.items) c.id: 0};
    final itemRev = <String, int>{for (final c in config.items) c.id: 0};
    final staffBills = <String, int>{for (final s in config.staff) s.id: 0};
    final staffRev = <String, int>{for (final s in config.staff) s.id: 0};
    final hourlyBills = <int, int>{};
    final hourlyRev = <int, int>{};
    final paymentMix = <String, int>{};
    final channelMix = <String, int>{};

    for (final r in rows) {
      final rg = r.grossPaise(config.items);
      if (rg <= 0) {
        continue;
      }
      final rd = r.discountPaise.clamp(0, rg);
      final rn = rg - rd;
      bills++;
      gross += rg;
      disc += rd;
      net += rn;

      final cKey = RegisterRow.normalizeCustomerKey(r.customerRef);
      if (cKey.isEmpty) {
        guestBills++;
      } else if (previouslySeenCustomerKeys.contains(cKey) || seenNew.contains(cKey)) {
        seenReturning.add(cKey);
        seenNew.remove(cKey);
      } else {
        seenNew.add(cKey);
      }

      for (final c in config.items) {
        final q = r.itemQty[c.id] ?? 0;
        if (q > 0) {
          itemQty[c.id] = (itemQty[c.id] ?? 0) + q;
          itemRev[c.id] = (itemRev[c.id] ?? 0) + (q * c.pricePaise);
        }
      }

      // Split bill revenue equally when multiple staff collaborated on one bill
      final activeStaff = config.staff
          .where((final s) => (r.staffWorked[s.id] ?? 0) > 0)
          .toList();
      if (activeStaff.isNotEmpty) {
        final share = rn ~/ activeStaff.length;
        for (final s in activeStaff) {
          staffBills[s.id] = (staffBills[s.id] ?? 0) + 1;
          staffRev[s.id] = (staffRev[s.id] ?? 0) + share;
        }
      }

      final hr = r.hourBucket;
      hourlyBills[hr] = (hourlyBills[hr] ?? 0) + 1;
      hourlyRev[hr] = (hourlyRev[hr] ?? 0) + rn;
      paymentMix[r.paymentMethod] = (paymentMix[r.paymentMethod] ?? 0) + rn;
      channelMix[r.orderChannel] = (channelMix[r.orderChannel] ?? 0) + rn;
    }

    final itemStats = config.items
        .map(
          (final c) => ItemStat(
            itemId: c.id,
            name: c.name,
            qty: itemQty[c.id] ?? 0,
            revenuePaise: itemRev[c.id] ?? 0,
          ),
        )
        .toList()
      ..sort((final a, final b) => b.revenuePaise.compareTo(a.revenuePaise));

    final staffStats = config.staff
        .map(
          (final s) => StaffStat(
            staffId: s.id,
            name: s.name,
            billsServed: staffBills[s.id] ?? 0,
            attributedRevenuePaise: staffRev[s.id] ?? 0,
          ),
        )
        .toList()
      ..sort((final a, final b) => b.billsServed.compareTo(a.billsServed));

    final activeItems = itemStats.where((final e) => e.qty > 0).toList();
    final activePeak = hourlyBills.entries.toList()
      ..sort((final a, final b) => b.value.compareTo(a.value));

    final totalIdentified = seenNew.length + seenReturning.length;
    final repeatRate = totalIdentified > 0
        ? (seenReturning.length / totalIdentified) * 100.0
        : 0.0;

    final sortedChannels = channelMix.entries.toList()
      ..sort((final a, final b) => b.value.compareTo(a.value));

    return RegisterDaySummary(
      billCount: bills,
      grossPaise: gross,
      discountPaise: disc,
      netPaise: net,
      aovPaise: DataSheetCsv.computeAovPaise(netSalesPaise: net, orders: bills),
      itemStats: itemStats,
      staffStats: staffStats,
      hourlyBills: hourlyBills,
      hourlyRevenuePaise: hourlyRev,
      paymentMixPaise: paymentMix,
      channelMixPaise: channelMix,
      topChannel: sortedChannels.isNotEmpty ? sortedChannels.first.key : null,
      topItem: activeItems.isNotEmpty ? activeItems.first : null,
      lowestItem: activeItems.length >= 2 ? activeItems.last : null,
      topStaff: staffStats.isNotEmpty && staffStats.first.billsServed > 0 ? staffStats.first : null,
      lowestStaff: staffStats.length >= 2 ? staffStats.last : null,
      peakHour: activePeak.isNotEmpty ? activePeak.first.key : null,
      newCustomers: seenNew.length,
      returningCustomers: seenReturning.length,
      guestBills: guestBills,
      repeatRatePercent: repeatRate,
    );
  }

  static String formatChannel(final String channel) {
    switch (channel.toLowerCase()) {
      case 'takeaway':
        return 'Takeaway';
      case 'delivery':
        return 'Delivery';
      case 'dine_in':
      default:
        return 'Dine-in';
    }
  }

  static String formatHour(final int hour) {
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final suffix = hour < 12 ? 'AM' : 'PM';
    return '$h12 $suffix';
  }
}

/// Export the custom register day as an Excel-ready UTF-8 CSV with BOM.
String exportRegisterDayToCsv({
  required final String isoDate,
  required final RegisterSheetConfig config,
  required final List<RegisterRow> rows,
  final bool includeChannel = false,
}) {
  final headers = <String>[
    'Date',
    'Time',
    'Customer',
    if (includeChannel) 'Channel',
    ...config.items.map((final c) => '${c.name} (${DataSheetCsv.formatPaisePlain(c.pricePaise)})'),
    'Discount (INR)',
    ...config.staff.map((final s) => s.name),
    'Payment',
    'Total (INR)',
  ];
  final dataRows = rows.map((final r) {
    return <Object?>[
      isoDate,
      r.time,
      r.customerRef.trim().isEmpty ? 'Guest' : r.customerRef.trim(),
      if (includeChannel) RegisterDaySummary.formatChannel(r.orderChannel),
      ...config.items.map((final c) => r.itemQty[c.id] ?? 0),
      DataSheetCsv.formatPaisePlain(r.discountPaise),
      ...config.staff.map((final s) => (r.staffWorked[s.id] ?? 0) > 0 ? 1 : 0),
      r.paymentMethod.toUpperCase(),
      DataSheetCsv.formatPaisePlain(r.netPaise(config.items)),
    ];
  }).toList();
  return DataSheetCsv.encode(headers, dataRows);
}

/// Zero-latency local storage for custom register configs & daily rows
/// (works immediately on day 1 before any extra SQL migration is run!).
class RegisterLocalStore {
  RegisterLocalStore._();

  static String _configKey(final String businessId) =>
      'vyapariq_reg_config_v1_$businessId';

  static String _dayKey(final String businessId, final String isoDate) =>
      'vyapariq_reg_day_v1_${businessId}_$isoDate';

  static Future<RegisterSheetConfig> loadConfig(
    final String businessId,
    final String? category,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_configKey(businessId));
    if (raw == null || raw.isEmpty) {
      return RegisterSheetConfig.defaultForCategory(category);
    }
    try {
      return RegisterSheetConfig.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
    } on Exception catch (_) {
      return RegisterSheetConfig.defaultForCategory(category);
    }
  }

  static Future<void> saveConfig(
    final String businessId,
    final RegisterSheetConfig config,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_configKey(businessId), jsonEncode(config.toJson()));
  }

  static Future<List<RegisterRow>> loadDayRows(
    final String businessId,
    final String isoDate,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_dayKey(businessId, isoDate));
    if (raw == null || raw.isEmpty) {
      return [];
    }
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<dynamic, dynamic>>()
          .map((final m) => RegisterRow.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    } on Exception catch (_) {
      return [];
    }
  }

  static Future<void> saveDayRows(
    final String businessId,
    final String isoDate,
    final List<RegisterRow> rows,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _dayKey(businessId, isoDate),
      jsonEncode(rows.map((final r) => r.toJson()).toList()),
    );
  }

  /// Loads normalized keys + display labels of customers seen on OTHER dates
  /// so owners get instant zero-QR, zero-3rd-party New vs Returning detection.
  static Future<Map<String, String>> loadPriorCustomers(
    final String businessId, {
    required final String excludeIsoDate,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final prefix = 'vyapariq_reg_day_v1_${businessId}_';
    final result = <String, String>{};
    for (final key in prefs.getKeys()) {
      if (!key.startsWith(prefix) || key.endsWith('_$excludeIsoDate')) {
        continue;
      }
      final raw = prefs.getString(key);
      if (raw == null || raw.isEmpty) {
        continue;
      }
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        for (final item in list.whereType<Map<dynamic, dynamic>>()) {
          final ref = item['customer_ref']?.toString().trim() ?? '';
          final norm = RegisterRow.normalizeCustomerKey(ref);
          if (norm.isNotEmpty) {
            result[norm] = ref;
          }
        }
      } on Exception catch (_) {}
    }
    return result;
  }
}
