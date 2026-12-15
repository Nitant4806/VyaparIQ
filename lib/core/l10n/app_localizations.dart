import 'package:flutter/material.dart';

/// Deterministic zero-cost localization for English, Hindi, and Gujarati.
class AppLocalizations {
  final Locale locale;

  const AppLocalizations(this.locale);

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('hi'),
    Locale('gu'),
  ];

  static AppLocalizations of(final BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
    return AppLocalizations(Locale(code));
  }

  String get languageCode => locale.languageCode;

  String t(final String key) {
    final map = _translations[languageCode] ?? _translations['en']!;
    return map[key] ?? _translations['en']![key] ?? key;
  }

  static const Map<String, Map<String, String>> _translations = {
    'en': {
      'home': 'Home',
      'analytics': 'Analytics',
      'reports': 'Reports',
      'insights': 'Insights',
      'profile': 'Profile',
      'todays_revenue': "Today's Revenue",
      'todays_orders': "Today's Orders",
      'avg_order_value': 'Avg Order Value',
      'monthly_revenue': 'Monthly Revenue',
      'monthly_orders': 'Monthly Orders',
      'monthly_avg_order': 'Monthly Avg Order',
      'notifications': 'Notifications',
      'no_notifications': 'No notifications yet',
      'mark_all_read': 'Mark all read',
      'language': 'Language',
      'theme': 'Appearance',
      'logout': 'Logout',
      'business_journey': 'Business Journey',
      'download_pdf': 'Download PDF',
    },
    'hi': {
      'home': 'होम',
      'analytics': 'एनालिटिक्स',
      'reports': 'रिपोर्ट्स',
      'insights': 'इनसाइट्स',
      'profile': 'प्रोफ़ाइल',
      'todays_revenue': 'आज की बिक्री',
      'todays_orders': 'आज के ऑर्डर',
      'avg_order_value': 'औसत ऑर्डर मूल्य',
      'monthly_revenue': 'मासिक बिक्री',
      'monthly_orders': 'मासिक ऑर्डर',
      'monthly_avg_order': 'मासिक औसत ऑर्डर',
      'notifications': 'सूचनाएं',
      'no_notifications': 'अभी कोई सूचना नहीं है',
      'mark_all_read': 'सभी पढ़ा हुआ चिह्नित करें',
      'language': 'भाषा',
      'theme': 'थीम',
      'logout': 'लॉगआउट',
      'business_journey': 'व्यापार यात्रा',
      'download_pdf': 'PDF डाउनलोड करें',
    },
    'gu': {
      'home': 'હોમ',
      'analytics': 'એનાલિટિક્સ',
      'reports': 'રિપોર્ટ્સ',
      'insights': 'ઇનસાઇટ્સ',
      'profile': 'પ્રોફાઇલ',
      'todays_revenue': 'આજની આવક',
      'todays_orders': 'આજના ઓર્ડર',
      'avg_order_value': 'સરેરાશ ઓર્ડર મૂલ્ય',
      'monthly_revenue': 'માસિક આવક',
      'monthly_orders': 'માસિક ઓર્ડર',
      'monthly_avg_order': 'માસિક સરેરાશ ઓર્ડર',
      'notifications': 'સૂચનાઓ',
      'no_notifications': 'હજુ સુધી કોઈ સૂચના નથી',
      'mark_all_read': 'બધું વાંચેલું ચિહ્નિત કરો',
      'language': 'ભાષા',
      'theme': 'દેખાવ',
      'logout': 'લોગઆઉટ',
      'business_journey': 'વ્યવસાય યાત્રા',
      'download_pdf': 'PDF ડાઉનલોડ કરો',
    },
  };
}
