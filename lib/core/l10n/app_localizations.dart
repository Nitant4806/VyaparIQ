import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// Deterministic zero-cost localization for English, Hindi, and Gujarati.
class AppLocalizations {
  final Locale locale;

  const AppLocalizations(this.locale);

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('hi'),
    Locale('gu'),
  ];

  static AppLocalizations of(final BuildContext context) {
    final bound = Localizations.of<AppLocalizations>(context, AppLocalizations);
    if (bound != null) return bound;
    final code = Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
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
      'todays_sales': "Today's Sales",
      'todays_orders': "Today's Orders",
      'todays_aov': "Today's AOV",
      'avg_order_value': 'Avg Order Value',
      'avg_order': 'Avg Order',
      'gross_sales': 'Gross Sales',
      'discounts': 'Discounts',
      'monthly_revenue': 'Monthly Revenue',
      'monthly_orders': 'Monthly Orders',
      'monthly_avg_order': 'Monthly Avg Order',
      'net_revenue_mtd': 'NET REVENUE (MTD)',
      'net_revenue_today': 'NET REVENUE (TODAY)',
      'revenue_trend': 'Revenue Trend',
      'payment_mix': 'Payment Mix',
      'revenue_by_weekday': 'Revenue by Weekday',
      'business_highlights': 'Business Highlights',
      'latest_insight': 'Latest Insight',
      'latest_report': 'Latest Report',
      'daily_notes': 'Daily Notes',
      'upload': 'Upload',
      'target_graph': 'Target Graph',
      'daily_analysis': 'Daily Analysis',
      'daily_analytics': 'Daily Analytics',
      'business_journey': 'Business Journey',
      'notifications': 'Notifications',
      'no_notifications': 'No notifications yet',
      'mark_all_read': 'Mark all read',
      'language': 'Language',
      'theme': 'Appearance',
      'logout': 'Logout',
      'download_pdf': 'Download PDF',
      'insights_recommendations': 'Insights & Recommendations',
      'analysis_period': 'Analysis Period',
      'view_by': 'View By',
      'period_comparison': 'Period-over-Period Comparison',
      'total_revenue': 'Total Revenue',
      'total_orders': 'Total Orders',
      'daily_average': 'Daily Average',
      'total_discounts': 'Total Discounts',
      'total_refunds': 'Total Refunds',
      'selected_date': 'Selected Date',
      'today': 'Today',
      'yesterday': 'Yesterday',
      'pick_date': 'Pick Date',
      'day_reconciliation': 'Day-End Bill Reconciliation',
      'top_items_today': 'Top Items Sold Today',
      'hourly_rush': 'Hourly Rush Analysis',
      'target_tracker': 'Target & Goal Tracker',
      'daily_mode': 'Daily',
      'monthly_mode': 'Monthly',
      'offline_banner': 'Offline mode — new entries will sync when reconnected',
      'missing_yesterday': 'Yesterday’s sales data is not uploaded yet',
      'edit_business': 'Edit Business Profile',
      'export_my_data': 'Export My Data',
      'export_my_data_sub': 'Copy your business records as JSON (DPDP)',
      'sync_now': 'Sync Now',
      'customers': 'Customers',
      'customer_intelligence': 'Customer Intelligence',
      'identified_customers': 'Identified',
      'repeat_rate': 'Repeat Rate',
      'avg_rating': 'Avg Rating',
      'recent_feedback': 'Recent Customer Feedback',
      'anonymous_visits': 'Guest Visits',
      'rec_start': 'Start',
      'rec_complete': 'Mark Done',
      'rec_decline': 'Decline',
      'data_sheet': 'Data Sheet',
    },
    'hi': {
      'home': 'होम',
      'analytics': 'एनालिटिक्स',
      'reports': 'रिपोर्ट्स',
      'insights': 'इनसाइट्स',
      'profile': 'प्रोफ़ाइल',
      'todays_revenue': 'आज की बिक्री',
      'todays_sales': 'आज की बिक्री',
      'todays_orders': 'आज के ऑर्डर',
      'todays_aov': 'आज का औसत बिल',
      'avg_order_value': 'औसत ऑर्डर मूल्य',
      'avg_order': 'औसत ऑर्डर',
      'gross_sales': 'कुल बिक्री',
      'discounts': 'छूट',
      'monthly_revenue': 'मासिक बिक्री',
      'monthly_orders': 'मासिक ऑर्डर',
      'monthly_avg_order': 'मासिक औसत ऑर्डर',
      'net_revenue_mtd': 'शुद्ध आय (इस माह)',
      'net_revenue_today': 'शुद्ध आय (आज)',
      'revenue_trend': 'बिक्री का रुझान',
      'payment_mix': 'भुगतान माध्यम',
      'revenue_by_weekday': 'सप्ताह के दिन अनुसार बिक्री',
      'business_highlights': 'व्यापार मुख्य बातें',
      'latest_insight': 'ताज़ा इनसाइट',
      'latest_report': 'ताज़ा रिपोर्ट',
      'daily_notes': 'दैनिक नोट्स',
      'upload': 'अपलोड',
      'target_graph': 'टारगेट ग्राफ़',
      'daily_analysis': 'दैनिक विश्लेषण',
      'daily_analytics': 'दैनिक एनालिटिक्स',
      'business_journey': 'व्यापार यात्रा',
      'notifications': 'सूचनाएं',
      'no_notifications': 'अभी कोई सूचना नहीं है',
      'mark_all_read': 'सभी पढ़ा हुआ चिह्नित करें',
      'language': 'भाषा',
      'theme': 'थीम',
      'logout': 'लॉगआउट',
      'download_pdf': 'PDF डाउनलोड करें',
      'insights_recommendations': 'इनसाइट्स और सुझाव',
      'analysis_period': 'विश्लेषण अवधि',
      'view_by': 'देखें',
      'period_comparison': 'अवधि तुलना',
      'total_revenue': 'कुल आय',
      'total_orders': 'कुल ऑर्डर',
      'daily_average': 'दैनिक औसत',
      'total_discounts': 'कुल छूट',
      'total_refunds': 'कुल रिफंड',
      'selected_date': 'चयनित तिथि',
      'today': 'आज',
      'yesterday': 'कल',
      'pick_date': 'तारीख चुनें',
      'day_reconciliation': 'दैनिक बिल मिलान',
      'top_items_today': 'आज के शीर्ष आइटम',
      'hourly_rush': 'घंटे अनुसार बिक्री',
      'target_tracker': 'टारगेट और लक्ष्य ट्रैकर',
      'daily_mode': 'दैनिक',
      'monthly_mode': 'मासिक',
      'offline_banner': 'ऑफ़लाइन मोड — इंटरनेट आते ही डेटा सिंक होगा',
      'missing_yesterday': 'कल का बिक्री डेटा अभी अपलोड नहीं हुआ है',
      'edit_business': 'व्यापार प्रोफ़ाइल संपादित करें',
      'export_my_data': 'मेरा डेटा निर्यात करें',
      'export_my_data_sub': 'अपना रिकॉर्ड JSON के रूप में कॉपी करें (DPDP)',
      'sync_now': 'अभी सिंक करें',
      'customers': 'ग्राहक',
      'customer_intelligence': 'ग्राहक विश्लेषण',
      'identified_customers': 'पहचाने ग्राहक',
      'repeat_rate': 'रिपीट दर',
      'avg_rating': 'औसत रेटिंग',
      'recent_feedback': 'ताज़ा ग्राहक प्रतिक्रिया',
      'anonymous_visits': 'अतिथि विज़िट',
      'rec_start': 'शुरू करें',
      'rec_complete': 'पूर्ण करें',
      'rec_decline': 'अस्वीकार करें',
      'data_sheet': 'डेटा शीट',
    },
    'gu': {
      'home': 'હોમ',
      'analytics': 'એનાલિટિક્સ',
      'reports': 'રિપોર્ટ્સ',
      'insights': 'ઇનસાઇટ્સ',
      'profile': 'પ્રોફાઇલ',
      'todays_revenue': 'આજની આવક',
      'todays_sales': 'આજનું વેચાણ',
      'todays_orders': 'આજના ઓર્ડર',
      'todays_aov': 'આજની સરેરાશ',
      'avg_order_value': 'સરેરાશ ઓર્ડર મૂલ્ય',
      'avg_order': 'સરેરાશ ઓર્ડર',
      'gross_sales': 'કુલ વેચાણ',
      'discounts': 'ડિસ્કાઉન્ટ',
      'monthly_revenue': 'માસિક આવક',
      'monthly_orders': 'માસિક ઓર્ડર',
      'monthly_avg_order': 'માસિક સરેરાશ ઓર્ડર',
      'net_revenue_mtd': 'ચોખ્ખી આવક (આ મહિનો)',
      'net_revenue_today': 'ચોખ્ખી આવક (આજ)',
      'revenue_trend': 'આવકનો ટ્રેન્ડ',
      'payment_mix': 'ચુકવણી પ્રકાર',
      'revenue_by_weekday': 'વાર પ્રમાણે આવક',
      'business_highlights': 'વ્યવસાયની મુખ્ય વાતો',
      'latest_insight': 'તાજી ઇનસાઇટ',
      'latest_report': 'તાજો રિપોર્ટ',
      'daily_notes': 'દૈનિક નોંધ',
      'upload': 'અપલોડ',
      'target_graph': 'ટાર્ગેટ ગ્રાફ',
      'daily_analysis': 'દૈનિક વિશ્લેષણ',
      'daily_analytics': 'દૈનિક એનાલિટિક્સ',
      'business_journey': 'વ્યવસાય યાત્રા',
      'notifications': 'સૂચનાઓ',
      'no_notifications': 'હજુ સુધી કોઈ સૂચના નથી',
      'mark_all_read': 'બધું વાંચેલું ચિહ્નિત કરો',
      'language': 'ભાષા',
      'theme': 'દેખાવ',
      'logout': 'લોગઆઉટ',
      'download_pdf': 'PDF ડાઉનલોડ કરો',
      'insights_recommendations': 'ઇનસાઇટ્સ અને સૂચનો',
      'analysis_period': 'વિશ્લેષણ સમયગાળો',
      'view_by': 'જુઓ',
      'period_comparison': 'સમયગાળાની તુલના',
      'total_revenue': 'કુલ આવક',
      'total_orders': 'કુલ ઓર્ડર',
      'daily_average': 'દૈનિક સરેરાશ',
      'total_discounts': 'કુલ ડિસ્કાઉન્ટ',
      'total_refunds': 'કુલ રિફંડ',
      'selected_date': 'પસંદ કરેલ તારીખ',
      'today': 'આજ',
      'yesterday': 'ગઈકાલ',
      'pick_date': 'તારીખ પસંદ કરો',
      'day_reconciliation': 'દૈનિક બિલ હિસાબ',
      'top_items_today': 'આજના ટોચના આઇટમ',
      'hourly_rush': 'કલાક પ્રમાણે વેચાણ',
      'target_tracker': 'ટાર્ગેટ અને લક્ષ્ય ટ્રેકર',
      'daily_mode': 'દૈનિક',
      'monthly_mode': 'માસિક',
      'offline_banner': 'ઑફલાઇન મોડ — ઇન્ટરનેટ આવતા ડેટા સિંક થશે',
      'missing_yesterday': 'ગઈકાલનો વેચાણ ડેટા હજુ અપલોડ થયો નથી',
      'edit_business': 'વ્યવસાય પ્રોફાઇલ સંપાદિત કરો',
      'export_my_data': 'મારો ડેટા નિકાસ કરો',
      'export_my_data_sub': 'તમારો રેકોર્ડ JSON તરીકે કોપી કરો (DPDP)',
      'sync_now': 'હવે સિંક કરો',
      'customers': 'ગ્રાહકો',
      'customer_intelligence': 'ગ્રાહક વિશ્લેષણ',
      'identified_customers': 'ઓળખાયેલ ગ્રાહકો',
      'repeat_rate': 'રિપીટ દર',
      'avg_rating': 'સરેરાશ રેટિંગ',
      'recent_feedback': 'તાજી ગ્રાહક પ્રતિક્રિયા',
      'anonymous_visits': 'મહેમાન મુલાકાતો',
      'rec_start': 'શરૂ કરો',
      'rec_complete': 'પૂર્ણ કરો',
      'rec_decline': 'નકારો',
      'data_sheet': 'ડેટા શીટ',
    },
  };
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(final Locale locale) =>
      AppLocalizations.supportedLocales.any((final l) => l.languageCode == locale.languageCode);

  @override
  Future<AppLocalizations> load(final Locale locale) async => AppLocalizations(locale);

  @override
  bool shouldReload(final _AppLocalizationsDelegate old) => false;
}

/// Wraps [GlobalMaterialLocalizations.delegate] and falls back to English for
/// locales not bundled by Flutter's MaterialLocalizations (such as `gu`).
class FallbackMaterialLocalizationsDelegate extends LocalizationsDelegate<MaterialLocalizations> {
  const FallbackMaterialLocalizationsDelegate();

  @override
  bool isSupported(final Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(final Locale locale) {
    final target = GlobalMaterialLocalizations.delegate.isSupported(locale)
        ? locale
        : const Locale('en');
    return GlobalMaterialLocalizations.delegate.load(target);
  }

  @override
  bool shouldReload(final FallbackMaterialLocalizationsDelegate old) => false;
}

/// Wraps [GlobalCupertinoLocalizations.delegate] with English fallback for `gu`.
class FallbackCupertinoLocalizationsDelegate extends LocalizationsDelegate<CupertinoLocalizations> {
  const FallbackCupertinoLocalizationsDelegate();

  @override
  bool isSupported(final Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(final Locale locale) {
    final target = GlobalCupertinoLocalizations.delegate.isSupported(locale)
        ? locale
        : const Locale('en');
    return GlobalCupertinoLocalizations.delegate.load(target);
  }

  @override
  bool shouldReload(final FallbackCupertinoLocalizationsDelegate old) => false;
}
