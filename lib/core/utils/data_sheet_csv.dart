/// Pure Dart spreadsheet formulas, validators, and Excel-compatible CSV codec
/// (UTF-8 BOM so Microsoft Excel displays ₹, Hindi, and Gujarati cleanly).
class DataSheetCsv {
  DataSheetCsv._();

  // ---- Formulas (strictly integer paise to avoid floating-point drift) ----

  static int computeNetSalesPaise({
    required final int grossPaise,
    final int discountsPaise = 0,
    final int refundsPaise = 0,
  }) =>
      grossPaise - discountsPaise - refundsPaise;

  static int computeAovPaise({
    required final int netSalesPaise,
    required final int orders,
  }) =>
      orders > 0 ? netSalesPaise ~/ orders : 0;

  static int? computeUnitMarginPaise({
    required final int sellingPricePaise,
    required final int? unitCostPaise,
  }) =>
      unitCostPaise == null ? null : sellingPricePaise - unitCostPaise;

  static double? computeUnitMarginPercent({
    required final int sellingPricePaise,
    required final int? unitCostPaise,
  }) {
    if (unitCostPaise == null || sellingPricePaise <= 0) {
      return null;
    }
    return ((sellingPricePaise - unitCostPaise) / sellingPricePaise) * 100.0;
  }

  /// Validates a daily sales row. Returns null when valid, or a user-facing error.
  static String? validateDailyRow({
    required final String isoDate,
    required final int grossPaise,
    required final int orders,
    required final int discountsPaise,
    required final int refundsPaise,
    final DateTime? referenceToday,
  }) {
    final parsed = DateTime.tryParse(isoDate);
    if (parsed == null) {
      return 'Invalid date ($isoDate). Use YYYY-MM-DD.';
    }
    final now = referenceToday ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final rowDay = DateTime(parsed.year, parsed.month, parsed.day);
    if (rowDay.isAfter(today)) {
      return 'Future date ($isoDate) is not allowed.';
    }
    if (grossPaise < 0 || orders < 0 || discountsPaise < 0 || refundsPaise < 0) {
      return 'Values cannot be negative.';
    }
    if (discountsPaise + refundsPaise > grossPaise) {
      return 'Discounts + refunds exceed gross sales on $isoDate.';
    }
    return null;
  }

  // ---- Parsing helpers (handles ₹, commas, spaces, rupees or paise columns) ----

  static int? parseRupeesToPaise(final String raw) {
    final cleaned = raw
        .replaceAll('₹', '')
        .replaceAll('Rs.', '')
        .replaceAll('Rs', '')
        .replaceAll(',', '')
        .trim();
    if (cleaned.isEmpty) {
      return 0;
    }
    final value = double.tryParse(cleaned);
    if (value == null || !value.isFinite) {
      return null;
    }
    return (value * 100).round();
  }

  static int? parseIntField(final String raw) {
    final cleaned = raw.replaceAll(',', '').trim();
    if (cleaned.isEmpty) {
      return 0;
    }
    return int.tryParse(cleaned) ?? double.tryParse(cleaned)?.round();
  }

  static String formatPaisePlain(final int paise) {
    final rupees = paise / 100.0;
    if (rupees == rupees.roundToDouble()) {
      return rupees.round().toString();
    }
    return rupees.toStringAsFixed(2);
  }

  // ---- RFC-4180 CSV Encoding / Decoding ----

  static String escapeCsvCell(final Object? value) {
    final s = value?.toString() ?? '';
    if (s.contains(',') || s.contains('"') || s.contains('\n') || s.contains('\r')) {
      return '"${s.replaceAll('"', '""')}"';
    }
    return s;
  }

  /// Encodes headers + rows as UTF-8 CSV prefixed with BOM for Excel compatibility.
  static String encode(
    final List<String> headers,
    final List<List<Object?>> rows, {
    final bool includeUtf8Bom = true,
  }) {
    final buf = StringBuffer();
    if (includeUtf8Bom) {
      buf.write('\uFEFF');
    }
    buf.writeln(headers.map(escapeCsvCell).join(','));
    for (final row in rows) {
      buf.writeln(row.map(escapeCsvCell).join(','));
    }
    return buf.toString();
  }

  /// Decodes RFC-4180 CSV text (strips UTF-8 BOM if present).
  static List<List<String>> decode(final String input) {
    final text = input.startsWith('\uFEFF') ? input.substring(1) : input;
    final rows = <List<String>>[];
    var row = <String>[];
    final cell = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < text.length; i++) {
      final ch = text[i];
      if (inQuotes) {
        if (ch == '"') {
          if (i + 1 < text.length && text[i + 1] == '"') {
            cell.write('"');
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          cell.write(ch);
        }
      } else {
        if (ch == '"') {
          inQuotes = true;
        } else if (ch == ',') {
          row.add(cell.toString());
          cell.clear();
        } else if (ch == '\r') {
          continue;
        } else if (ch == '\n') {
          row.add(cell.toString());
          if (row.any((final c) => c.trim().isNotEmpty)) {
            rows.add(row);
          }
          row = <String>[];
          cell.clear();
        } else {
          cell.write(ch);
        }
      }
    }

    if (cell.isNotEmpty || row.isNotEmpty) {
      row.add(cell.toString());
      if (row.any((final c) => c.trim().isNotEmpty)) {
        rows.add(row);
      }
    }
    return rows;
  }

  /// Returns missing YYYY-MM-DD dates inside `[startDate, endDate]`.
  static List<String> findMissingDates({
    required final DateTime startDate,
    required final DateTime endDate,
    required final Set<String> existingIsoDates,
  }) {
    final missing = <String>[];
    var cursor = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    while (!cursor.isAfter(end)) {
      final iso =
          '${cursor.year.toString().padLeft(4, '0')}-${cursor.month.toString().padLeft(2, '0')}-${cursor.day.toString().padLeft(2, '0')}';
      if (!existingIsoDates.contains(iso)) {
        missing.add(iso);
      }
      cursor = cursor.add(const Duration(days: 1));
    }
    return missing;
  }
}
