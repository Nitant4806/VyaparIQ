import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vyapariq/core/l10n/app_localizations.dart';
import 'package:vyapariq/core/utils/industry_config.dart';

void main() {
  group('AppLocalizations', () {
    test('supports English, Hindi, and Gujarati without external APIs', () {
      const en = AppLocalizations(Locale('en'));
      const hi = AppLocalizations(Locale('hi'));
      const gu = AppLocalizations(Locale('gu'));
      const unknown = AppLocalizations(Locale('fr'));

      expect(en.t('home'), 'Home');
      expect(hi.t('home'), isNot('Home'));
      expect(gu.t('home'), isNot('Home'));
      expect(unknown.t('home'), 'Home');
      expect(en.t('todays_revenue'), "Today's Revenue");
      for (final key in ['customers', 'customer_intelligence', 'repeat_rate', 'rec_start', 'rec_complete', 'rec_decline']) {
        expect(en.t(key), isNot(key));
        expect(hi.t(key), isNot(key));
        expect(gu.t(key), isNot(key));
      }
    });
  });

  group('IndustryConfig', () {
    test('maps business categories to category-specific labels', () {
      final restaurant = IndustryConfig.forCategory('restaurant');
      final cafe = IndustryConfig.forCategory('cafe');
      final salon = IndustryConfig.forCategory('salon');
      final gym = IndustryConfig.forCategory('gym');
      final retail = IndustryConfig.forCategory('retail');
      final fallback = IndustryConfig.forCategory('other');

      expect(restaurant.itemPluralLabel, 'Menu Items');
      expect(cafe.itemPluralLabel, 'Menu Items');
      expect(cafe.unitLabel, 'items');
      expect(salon.itemPluralLabel, 'Services');
      expect(gym.itemPluralLabel, 'Memberships');
      expect(retail.itemPluralLabel, 'Products');
      expect(fallback.itemPluralLabel, 'Items / Services');
    });
  });
}
