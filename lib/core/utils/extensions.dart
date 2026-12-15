import 'package:flutter/material.dart' hide DateUtils;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'date_utils.dart';

extension StringExtensions on String {
  String get capitalize => isEmpty ? this : '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  
  String get titleCase => split(' ').map((final word) => word.capitalize).join(' ');
  
  String get camelCase {
    final words = split(RegExp(r'[\s_-]+'));
    if (words.isEmpty) return this;
    return words.first.toLowerCase() + 
           words.skip(1).map((final w) => w.capitalize).join();
  }
  
  String get snakeCase => replaceAllMapped(RegExp('[A-Z]'), (final match) => '_${match.group(0)!.toLowerCase()}').replaceFirst(RegExp('^_'), '');
  
  bool get isValidEmail => RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(this);
  
  bool get isValidPhone => RegExp(r'^[6-9]\d{9}$').hasMatch(replaceAll(RegExp(r'[^\d]'), ''));
  
  String get digitsOnly => replaceAll(RegExp(r'[^\d]'), '');
  
  String get alphanumericOnly => replaceAll(RegExp('[^a-zA-Z0-9]'), '');
  
  String truncate(final int maxLength, {final String suffix = '...'}) {
    if (length <= maxLength) return this;
    if (maxLength <= suffix.length) return suffix.substring(0, maxLength.clamp(0, suffix.length));
    final cutoff = (maxLength - suffix.length).clamp(0, length);
    return '${substring(0, cutoff)}$suffix';
  }
  
  String? get nullIfEmpty => trim().isEmpty ? null : this;
  
  int? get asInt => int.tryParse(this);
  
  double? get asDouble => double.tryParse(this);
  
  DateTime? get asDate => DateTime.tryParse(this);
  
  int? get asPaise => int.tryParse(replaceAll(RegExp(r'[^\d]'), ''));
  
  String get maskedPhone {
    if (length != 10) return this;
    return '${substring(0, 4)}******${substring(8)}';
  }
  
  String get maskedEmail {
    final parts = split('@');
    if (parts.length != 2) return this;
    final name = parts[0];
    final domain = parts[1];
    if (name.isEmpty) return this;
    if (name.length <= 2) return '${name[0]}***@$domain';
    return '${name.substring(0, 2)}***@$domain';
  }
}

extension IntExtensions on int {
  Duration get seconds => Duration(seconds: this);
  Duration get minutes => Duration(minutes: this);
  Duration get hours => Duration(hours: this);
  Duration get days => Duration(days: this);
  
  String get asOrdinal {
    if (this >= 11 && this <= 13) return '${this}th';
    switch (this % 10) {
      case 1: return '${this}st';
      case 2: return '${this}nd';
      case 3: return '${this}rd';
      default: return '${this}th';
    }
  }
}

extension DoubleExtensions on double {
  String toStringAsFixedOrZero(final int fractionDigits) {
    if (isNaN || isInfinite) return '0'.padRight(fractionDigits + 2, '0');
    return toStringAsFixed(fractionDigits);
  }
  
  double clampValue(final double min, final double max) {
    if (this < min) return min;
    if (this > max) return max;
    return this;
  }
}

extension DateTimeExtensions on DateTime {
  DateTime get startOfDay => DateTime(year, month, day);
  
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999);
  
  DateTime get startOfWeek => subtract(Duration(days: weekday - 1)).startOfDay;
  
  DateTime get endOfWeek => add(Duration(days: 7 - weekday)).endOfDay;
  
  DateTime get startOfMonth => DateTime(year, month);
  
  DateTime get endOfMonth => DateTime(year, month + 1, 0, 23, 59, 59, 999);
  
  DateTime get startOfQuarter => DateTime(year, ((month - 1) / 3).floor() * 3 + 1);
  
  DateTime get endOfQuarter {
    final quarter = ((month - 1) / 3).floor() + 1;
    return DateTime(year, quarter * 3 + 1, 0, 23, 59, 59, 999);
  }
  
  DateTime get startOfYear => DateTime(year);
  
  DateTime get endOfYear => DateTime(year + 1, 1, 0, 23, 59, 59, 999);
  
  bool isSameDay(final DateTime other) => year == other.year && month == other.month && day == other.day;
  
  bool isToday() => isSameDay(DateTime.now());
  
  bool isYesterday() => isSameDay(DateTime.now().subtract(const Duration(days: 1)));
  
  bool isThisWeek() {
    final now = DateTime.now();
    return isAfter(now.startOfWeek.subtract(const Duration(days: 1))) && 
           isBefore(now.endOfWeek.add(const Duration(days: 1)));
  }
  
  bool isThisMonth() {
    final now = DateTime.now();
    return year == now.year && month == now.month;
  }
  
  String get weekdayName => DateUtils.getWeekdayName(this);

  String get shortWeekdayName => DateUtils.getWeekdayName(this, short: true);

  String get monthName => DateUtils.getMonthName(this);

  String get shortMonthName => DateUtils.getMonthName(this, short: true);

  String get quarterLabel => DateUtils.getQuarterLabel(this);

  int get weekOfYear {
    final date = DateTime.utc(year, month, day);
    // ISO 8601: the week's Thursday determines the week number.
    final thursday = date.add(Duration(days: 4 - date.weekday));
    final jan1 = DateTime.utc(thursday.year);
    final dayOfYear = thursday.difference(jan1).inDays;
    return (dayOfYear / 7).floor() + 1;
  }
}

extension ListExtensions<T> on List<T> {
  List<T> distinctBy<K>(final K Function(T) key) {
    final seen = <K>{};
    return where((final element) => seen.add(key(element))).toList();
  }
  
  Map<K, List<T>> groupBy<K>(final K Function(T) key) {
    final map = <K, List<T>>{};
    for (final element in this) {
      final k = key(element);
      map.putIfAbsent(k, () => []).add(element);
    }
    return map;
  }
  
  T? firstOrNullWhere(final bool Function(T) test) {
    for (final element in this) {
      if (test(element)) return element;
    }
    return null;
  }
  
  List<T> takeWhileInclusive(final bool Function(T) test) {
    final result = <T>[];
    for (final element in this) {
      result.add(element);
      if (!test(element)) break;
    }
    return result;
  }
  
  T? maxByOrNull<K extends Comparable<K>>(final K Function(T) key) {
    if (isEmpty) return null;
    return reduce((final a, final b) => key(a).compareTo(key(b)) > 0 ? a : b);
  }

  T? minByOrNull<K extends Comparable<K>>(final K Function(T) key) {
    if (isEmpty) return null;
    return reduce((final a, final b) => key(a).compareTo(key(b)) < 0 ? a : b);
  }
  
  Map<K, int> countBy<K>(final K Function(T) key) {
    final map = <K, int>{};
    for (final element in this) {
      final k = key(element);
      map[k] = (map[k] ?? 0) + 1;
    }
    return map;
  }
}

extension MapExtensions<K, V> on Map<K, V> {
  V? getOrElse(final K key, final V Function() defaultValue) {
    return containsKey(key) ? this[key] : defaultValue();
  }
  
  Map<K, V2> mapValues<V2>(final V2 Function(V) transform) {
    return Map.fromEntries(entries.map((final e) => MapEntry(e.key, transform(e.value))));
  }
  
  Map<K2, V> mapKeys<K2>(final K2 Function(K) transform) {
    return Map.fromEntries(entries.map((final e) => MapEntry(transform(e.key), e.value)));
  }
}

extension BuildContextExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => theme.colorScheme;
  TextTheme get textTheme => theme.textTheme;
  MediaQueryData get mediaQuery => MediaQuery.of(this);
  Size get screenSize => mediaQuery.size;
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;
  bool get isDarkMode => theme.brightness == Brightness.dark;
  bool get isMobile => screenWidth < 600;
  bool get isTablet => screenWidth >= 600 && screenWidth < 1200;
  bool get isDesktop => screenWidth >= 1200;
  double get statusBarHeight => mediaQuery.padding.top;
  double get bottomPadding => mediaQuery.padding.bottom;
  double get horizontalPadding => mediaQuery.padding.left + mediaQuery.padding.right;
  NavigatorState get navigator => Navigator.of(this);
  ScaffoldMessengerState get scaffoldMessenger => ScaffoldMessenger.of(this);
  
  void showSnackBar(final String message, {final Color? backgroundColor, final Duration? duration}) {
    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        duration: duration ?? const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
  
  void showErrorSnackBar(final String message) {
    showSnackBar(message, backgroundColor: Theme.of(this).colorScheme.error);
  }
  
  void showSuccessSnackBar(final String message) {
    showSnackBar(message, backgroundColor: Theme.of(this).colorScheme.primary);
  }
}

extension AsyncValueExtensions<T> on AsyncValue<T> {
  bool get isLoading => this is AsyncLoading<T>;
  bool get isError => this is AsyncError<T>;
  bool get isData => this is AsyncData<T>;
  
  T? get dataOrNull => maybeWhen(data: (final d) => d, orElse: () => null);
  Object? get errorOrNull => maybeWhen(error: (final e, final _) => e, orElse: () => null);
  StackTrace? get stackTraceOrNull => maybeWhen(error: (final _, final s) => s, orElse: () => null);
}

extension NumExtensions on num {
  int get toPaise => (this * 100).round();
  double get toRupees => this / 100;
}

extension IterableExtensions<T> on Iterable<T> {
  Map<K, List<T>> groupBy<K>(final K Function(T) key) {
    final map = <K, List<T>>{};
    for (final element in this) {
      final k = key(element);
      map.putIfAbsent(k, () => []).add(element);
    }
    return map;
  }
  
  T? maxByOrNull<K extends Comparable<K>>(final K Function(T) key) {
    final iterator = this.iterator;
    if (!iterator.moveNext()) return null;
    T max = iterator.current;
    K maxKey = key(max);
    while (iterator.moveNext()) {
      final currentKey = key(iterator.current);
      if (currentKey.compareTo(maxKey) > 0) {
        max = iterator.current;
        maxKey = currentKey;
      }
    }
    return max;
  }
  
  T? minByOrNull<K extends Comparable<K>>(final K Function(T) key) {
    final iterator = this.iterator;
    if (!iterator.moveNext()) return null;
    T min = iterator.current;
    K minKey = key(min);
    while (iterator.moveNext()) {
      final currentKey = key(iterator.current);
      if (currentKey.compareTo(minKey) < 0) {
        min = iterator.current;
        minKey = currentKey;
      }
    }
    return min;
  }
  
  Map<K, int> countBy<K>(final K Function(T) key) {
    final map = <K, int>{};
    for (final element in this) {
      final k = key(element);
      map[k] = (map[k] ?? 0) + 1;
    }
    return map;
  }
}

typedef LetFunction<T, R> = R Function(T);

extension LetExtension<T> on T {
  R let<R>(final LetFunction<T, R> block) => block(this);
  
  T also(final void Function(T) block) {
    block(this);
    return this;
  }
}

extension NullableLetExtension<T> on T? {
  R? let<R>(final R Function(T) block) {
    if (this == null) return null;
    return block(this as T);
  }
  
  T? also(final void Function(T) block) {
    if (this != null) block(this as T);
    return this;
  }
  
  T orElse(final T defaultValue) => this ?? defaultValue;
  
  T orElseGet(final T Function() supplier) => this ?? supplier();
  
  void ifPresent(final void Function(T) action) {
    if (this != null) action(this as T);
  }
}