/// Industry-specific terminology & metric guidance for multi-business support.
class IndustryConfig {
  final String itemPluralLabel;
  final String topItemsTitle;
  final String slowItemsTitle;
  final String unitLabel;
  final String emptyGuidance;

  const IndustryConfig({
    required this.itemPluralLabel,
    required this.topItemsTitle,
    required this.slowItemsTitle,
    required this.unitLabel,
    required this.emptyGuidance,
  });

  static IndustryConfig forCategory(final String? category) {
    switch (category?.toLowerCase()) {
      case 'restaurant':
        return const IndustryConfig(
          itemPluralLabel: 'Menu Items',
          topItemsTitle: 'Top Selling Menu Items',
          slowItemsTitle: 'Slow-Moving Menu Items',
          unitLabel: 'dishes',
          emptyGuidance: 'Ask your Admin to import your restaurant POS/bill items to see dish performance.',
        );
      case 'cafe':
        return const IndustryConfig(
          itemPluralLabel: 'Menu Items',
          topItemsTitle: 'Top Selling Beverages & Bites',
          slowItemsTitle: 'Slow-Moving Café Items',
          unitLabel: 'items',
          emptyGuidance: 'Ask your Admin to import your café POS bills to see beverage & food performance.',
        );
      case 'salon':
      case 'spa':
        return const IndustryConfig(
          itemPluralLabel: 'Services',
          topItemsTitle: 'Top Performing Services',
          slowItemsTitle: 'Low-Demand Services',
          unitLabel: 'bookings',
          emptyGuidance: 'Ask your Admin to import your salon service records to see service performance.',
        );
      case 'gym':
        return const IndustryConfig(
          itemPluralLabel: 'Memberships',
          topItemsTitle: 'Top Membership Plans',
          slowItemsTitle: 'Low-Volume Plans',
          unitLabel: 'memberships',
          emptyGuidance: 'Ask your Admin to import your gym membership & renewal records.',
        );
      case 'retail':
        return const IndustryConfig(
          itemPluralLabel: 'Products',
          topItemsTitle: 'Top Selling Products',
          slowItemsTitle: 'Slow-Moving Products',
          unitLabel: 'units',
          emptyGuidance: 'Ask your Admin to import your retail sales & SKU records.',
        );
      default:
        return const IndustryConfig(
          itemPluralLabel: 'Items / Services',
          topItemsTitle: 'Top Performing Items',
          slowItemsTitle: 'Slow-Moving Items',
          unitLabel: 'units',
          emptyGuidance: 'Data will appear here once your Admin imports sales records.',
        );
    }
  }
}
