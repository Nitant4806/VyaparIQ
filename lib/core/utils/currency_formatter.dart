import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

class CurrencyFormatter {
  static final NumberFormat _indianFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: AppConstants.currencySymbol,
    decimalDigits: 2,
  );
  
  static final NumberFormat _indianFormatNoDecimal = NumberFormat.currency(
    locale: 'en_IN',
    symbol: AppConstants.currencySymbol,
    decimalDigits: 0,
  );
  
  static final NumberFormat _compactFormat = NumberFormat.compactCurrency(
    locale: 'en_IN',
    symbol: AppConstants.currencySymbol,
    decimalDigits: 1,
  );
  
  static final NumberFormat _plainFormat = NumberFormat('#,##,##0.00', 'en_IN');
  static final NumberFormat _plainFormatNoDecimal = NumberFormat('#,##,##0', 'en_IN');
  
  // Convert paise to rupees
  static double paiseToRupees(final int paise) {
    return paise / AppConstants.paisePerRupee;
  }
  
  // Convert rupees to paise
  static int rupeesToPaise(final double rupees) {
    return (rupees * AppConstants.paisePerRupee).round();
  }
  
  // Format paise as Indian currency
  static String formatPaise(final int paise, {final bool showDecimals = true}) {
    final rupees = paiseToRupees(paise);
    return showDecimals ? _indianFormat.format(rupees) : _indianFormatNoDecimal.format(rupees);
  }
  
  // Format rupees as Indian currency
  static String formatRupees(final double rupees, {final bool showDecimals = true}) {
    return showDecimals ? _indianFormat.format(rupees) : _indianFormatNoDecimal.format(rupees);
  }
  
  // Format with compact notation (1.2L, 5.3Cr)
  static String formatCompact(final int paise) {
    final rupees = paiseToRupees(paise);
    return _compactFormat.format(rupees);
  }
  
  // Format plain number (without currency symbol)
  static String formatPlain(final double value, {final bool showDecimals = true}) {
    return showDecimals ? _plainFormat.format(value) : _plainFormatNoDecimal.format(value);
  }
  
  // Format percentage
  static String formatPercentage(final double value, {final int decimalDigits = 1}) {
    final format = NumberFormat.percentPattern('en_IN');
    format.minimumFractionDigits = decimalDigits;
    format.maximumFractionDigits = decimalDigits;
    return format.format(value / 100);
  }
  
  // Format growth percentage with sign
  static String formatGrowth(final double growthPercent) {
    final sign = growthPercent >= 0 ? '+' : '';
    return '$sign${formatPercentage(growthPercent)}';
  }
  
  // Format quantity (integers)
  static String formatQuantity(final int quantity) {
    return NumberFormat.decimalPattern('en_IN').format(quantity);
  }
  
  // Parse currency string to paise
  static int? parseToPaise(final String value) {
    try {
      // Remove currency symbol and commas
      final cleaned = value
          .replaceAll(AppConstants.currencySymbol, '')
          .replaceAll(',', '')
          .trim();
      final rupees = double.parse(cleaned);
      return rupeesToPaise(rupees);
    } catch (e) {
      return null;
    }
  }
  
  // Format for charts (short labels)
  static String formatForChart(final int paise) {
    final rupees = paiseToRupees(paise);
    if (rupees >= 10000000) { // 1 Crore
      return '₹${(rupees / 10000000).toStringAsFixed(1)}Cr';
    } else if (rupees >= 100000) { // 1 Lakh
      return '₹${(rupees / 100000).toStringAsFixed(1)}L';
    } else if (rupees >= 1000) { // 1 Thousand
      return '₹${(rupees / 1000).toStringAsFixed(1)}K';
    } else {
      return _indianFormatNoDecimal.format(rupees);
    }
  }
  
  // Format for chart axis (very short)
  static String formatForChartAxis(final int paise) {
    final rupees = paiseToRupees(paise);
    if (rupees >= 10000000) {
      return '₹${(rupees / 10000000).toStringAsFixed(0)}Cr';
    } else if (rupees >= 100000) {
      return '₹${(rupees / 100000).toStringAsFixed(0)}L';
    } else if (rupees >= 1000) {
      return '₹${(rupees / 1000).toStringAsFixed(0)}K';
    } else {
      return '₹${rupees.toInt()}';
    }
  }

  // Format for compact display (alias for formatForChart)
  static String formatPaiseCompact(final int paise) => formatForChart(paise);
}

extension CurrencyExtension on int {
  String get asCurrency => CurrencyFormatter.formatPaise(this);
  String get asCurrencyNoDecimal => CurrencyFormatter.formatPaise(this, showDecimals: false);
  String get asCompactCurrency => CurrencyFormatter.formatCompact(this);
  String get asChartCurrency => CurrencyFormatter.formatForChart(this);
  double get asRupees => CurrencyFormatter.paiseToRupees(this);
}

extension CurrencyDoubleExtension on double {
  String get asCurrency => CurrencyFormatter.formatRupees(this);
  String get asCurrencyNoDecimal => CurrencyFormatter.formatRupees(this, showDecimals: false);
  int get asPaise => CurrencyFormatter.rupeesToPaise(this);
}