import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../constants/app_constants.dart';

class DateUtils {
  static bool _initialized = false;
  
  static void initialize() {
    if (!_initialized) {
      tz_data.initializeTimeZones();
      _initialized = true;
    }
  }
  
  // Get business timezone location
  static tz.Location getBusinessLocation(final String timezone) {
    initialize();
    try {
      return tz.getLocation(timezone);
    } catch (e) {
      return tz.getLocation(AppConstants.defaultTimezone);
    }
  }
  
  // Current date in business timezone
  static DateTime nowInTimezone(final String timezone) {
    final location = getBusinessLocation(timezone);
    return tz.TZDateTime.now(location);
  }
  
  // Today's date in business timezone
  static DateTime todayInTimezone(final String timezone) {
    final now = nowInTimezone(timezone);
    return DateTime(now.year, now.month, now.day);
  }
  
  // Format date for display
  static String formatDate(final DateTime date, {final String? format, final String locale = 'en_IN'}) {
    final formatter = DateFormat(format ?? AppConstants.displayDateFormat, locale);
    return formatter.format(date);
  }
  
  // Format date time for display
  static String formatDateTime(final DateTime date, {final String? format, final String locale = 'en_IN'}) {
    final formatter = DateFormat(format ?? AppConstants.displayDateTimeFormat, locale);
    return formatter.format(date);
  }
  
  // Format month year
  static String formatMonthYear(final DateTime date, {final String locale = 'en_IN'}) {
    final formatter = DateFormat(AppConstants.monthYearFormat, locale);
    return formatter.format(date);
  }
  
  // Format week
  static String formatWeek(final DateTime date, {final String locale = 'en_IN'}) {
    final formatter = DateFormat(AppConstants.weekFormat, locale);
    return formatter.format(date);
  }
  
  // Format for API (ISO date)
  static String formatForApi(final DateTime date) {
    final formatter = DateFormat(AppConstants.apiDateFormat);
    return formatter.format(date);
  }
  
  // Format for API datetime
  static String formatDateTimeForApi(final DateTime date) {
    final formatter = DateFormat(AppConstants.apiDateTimeFormat);
    return formatter.format(date);
  }
  
  // Parse API date
  static DateTime? parseApiDate(final String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return null;
    try {
      return DateFormat(AppConstants.apiDateFormat).parseStrict(dateStr);
    } catch (e) {
      try {
        return DateTime.parse(dateStr);
      } catch (e) {
        return null;
      }
    }
  }
  
  // Parse API datetime
  static DateTime? parseApiDateTime(final String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return null;
    try {
      return DateFormat(AppConstants.apiDateTimeFormat).parseStrict(dateStr);
    } catch (e) {
      try {
        return DateTime.parse(dateStr);
      } catch (e) {
        return null;
      }
    }
  }
  
  // Start of day
  static DateTime startOfDay(final DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
  
  // End of day
  static DateTime endOfDay(final DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
  }
  
  // Start of week (Monday)
  static DateTime startOfWeek(final DateTime date) {
    final day = date.weekday; // 1 = Monday, 7 = Sunday
    return startOfDay(date.subtract(Duration(days: day - 1)));
  }
  
  // End of week (Sunday)
  static DateTime endOfWeek(final DateTime date) {
    final day = date.weekday;
    return endOfDay(date.add(Duration(days: 7 - day)));
  }
  
  // Start of month
  static DateTime startOfMonth(final DateTime date) {
    return DateTime(date.year, date.month);
  }
  
  // End of month
  static DateTime endOfMonth(final DateTime date) {
    return DateTime(date.year, date.month + 1, 0, 23, 59, 59, 999);
  }
  
  // Start of quarter
  static DateTime startOfQuarter(final DateTime date) {
    final quarter = ((date.month - 1) / 3).floor() + 1;
    return DateTime(date.year, (quarter - 1) * 3 + 1);
  }
  
  // End of quarter
  static DateTime endOfQuarter(final DateTime date) {
    final quarter = ((date.month - 1) / 3).floor() + 1;
    return DateTime(date.year, quarter * 3 + 1, 0, 23, 59, 59, 999);
  }
  
  // Start of year
  static DateTime startOfYear(final DateTime date) {
    return DateTime(date.year);
  }
  
  // End of year
  static DateTime endOfYear(final DateTime date) {
    return DateTime(date.year + 1, 1, 0, 23, 59, 59, 999);
  }
  
  // Add days
  static DateTime addDays(final DateTime date, final int days) {
    return startOfDay(date.add(Duration(days: days)));
  }
  
  // Subtract days
  static DateTime subtractDays(final DateTime date, final int days) {
    return startOfDay(date.subtract(Duration(days: days)));
  }
  
  // Add months
  static DateTime addMonths(final DateTime date, final int months) {
    return DateTime(date.year, date.month + months, date.day);
  }
  
  // Subtract months
  static DateTime subtractMonths(final DateTime date, final int months) {
    return DateTime(date.year, date.month - months, date.day);
  }
  
  // Add years
  static DateTime addYears(final DateTime date, final int years) {
    return DateTime(date.year + years, date.month, date.day);
  }
  
  // Difference in days
  static int differenceInDays(final DateTime from, final DateTime to) {
    return startOfDay(to).difference(startOfDay(from)).inDays;
  }
  
  // Difference in months
  static int differenceInMonths(final DateTime from, final DateTime to) {
    return (to.year - from.year) * 12 + to.month - from.month;
  }
  
  // Difference in years
  static int differenceInYears(final DateTime from, final DateTime to) {
    return to.year - from.year;
  }
  
  // Is same day
  static bool isSameDay(final DateTime a, final DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
  
  // Is today
  static bool isToday(final DateTime date, final String timezone) {
    return isSameDay(date, todayInTimezone(timezone));
  }
  
  // Is yesterday
  static bool isYesterday(final DateTime date, final String timezone) {
    final yesterday = subtractDays(todayInTimezone(timezone), 1);
    return isSameDay(date, yesterday);
  }
  
  // Is this week
  static bool isThisWeek(final DateTime date, final String timezone) {
    final now = todayInTimezone(timezone);
    final weekStart = startOfWeek(now);
    final weekEnd = endOfWeek(now);
    final checkDate = startOfDay(date);
    return checkDate.isAfter(weekStart.subtract(const Duration(days: 1))) && 
           checkDate.isBefore(weekEnd.add(const Duration(days: 1)));
  }
  
  // Is this month
  static bool isThisMonth(final DateTime date, final String timezone) {
    final now = todayInTimezone(timezone);
    return date.year == now.year && date.month == now.month;
  }
  
  // Get weekday name
  static String getWeekdayName(final DateTime date, {final bool short = false, final String locale = 'en_IN'}) {
    final pattern = short ? 'EEE' : 'EEEE';
    try {
      return DateFormat(pattern, locale).format(date);
    } on Exception catch (_) {
      return DateFormat(pattern).format(date);
    }
  }
  
  // Get month name
  static String getMonthName(final DateTime date, {final bool short = false, final String locale = 'en_IN'}) {
    final pattern = short ? 'MMM' : 'MMMM';
    try {
      return DateFormat(pattern, locale).format(date);
    } on Exception catch (_) {
      return DateFormat(pattern).format(date);
    }
  }
  
  // Get quarter label
  static String getQuarterLabel(final DateTime date) {
    final quarter = ((date.month - 1) / 3).floor() + 1;
    return 'Q$quarter ${date.year}';
  }
  
  // Get relative time string
  static String getRelativeTime(final DateTime date, {final String locale = 'en_IN'}) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 365) {
      final years = (difference.inDays / 365).floor();
      return years == 1 ? '1 year ago' : '$years years ago';
    } else if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return months == 1 ? '1 month ago' : '$months months ago';
    } else if (difference.inDays > 0) {
      return difference.inDays == 1 ? 'Yesterday' : '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return difference.inHours == 1 ? '1 hour ago' : '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      return difference.inMinutes == 1 ? '1 minute ago' : '${difference.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }
  
  // Generate date range for period
  static List<DateTime> generateDateRange(final DateTime start, final DateTime end, {final Duration step = const Duration(days: 1)}) {
    final dates = <DateTime>[];
    var current = startOfDay(start);
    final endDay = startOfDay(end);
    
    while (current.isBefore(endDay) || current.isAtSameMomentAs(endDay)) {
      dates.add(current);
      current = current.add(step);
    }
    
    return dates;
  }
  
  // Get period label for date range
  static String getPeriodLabel(final DateTime start, final DateTime end, {final String locale = 'en_IN'}) {
    if (isSameDay(start, end)) {
      return formatDate(start, locale: locale);
    }
    
    final daysDiff = differenceInDays(start, end);
    
    if (daysDiff <= 7) {
      return '${formatDate(start, locale: locale)} - ${formatDate(end, locale: locale)}';
    } else if (start.month == end.month && start.year == end.year) {
      return '${getMonthName(start, locale: locale)} ${start.year}';
    } else if (start.year == end.year) {
      return '${getMonthName(start, short: true, locale: locale)} - ${getMonthName(end, locale: locale)} ${end.year}';
    } else {
      return '${formatDate(start, locale: locale)} - ${formatDate(end, locale: locale)}';
    }
  }
  
  // Validate date range
  static bool isValidDateRange(final DateTime? start, final DateTime? end) {
    if (start == null || end == null) return false;
    return !start.isAfter(end);
  }
  
  // Clamp date to range
  static DateTime clampDate(final DateTime date, final DateTime min, final DateTime max) {
    if (date.isBefore(min)) return min;
    if (date.isAfter(max)) return max;
    return date;
  }
}