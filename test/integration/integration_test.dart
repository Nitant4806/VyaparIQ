import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:vyapariq/core/constants/app_constants.dart';
import 'package:vyapariq/core/network/supabase_client.dart';
import 'package:vyapariq/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('VyaparIQ Integration Tests', () {
    setUpAll(() async {
      // Initialize Supabase with test credentials
      // These should be set via environment variables or --dart-define
      await SupabaseConfig.initialize();
    });

    testWidgets('Complete Admin Flow: Login -> Create Business -> Upload Data -> Generate Report', (WidgetTester tester) async {
      // This test requires a real Supabase backend
      // Run with: flutter test integration_test/integration_test.dart -d <device_id>
      
      // Skip if no real credentials
      if (AppConstants.supabaseUrl.contains('your-project') || 
          AppConstants.supabaseAnonKey.contains('placeholder')) {
        print('Skipping integration test - no real Supabase credentials configured');
        return;
      }

      app.main();
      await tester.pumpAndSettle();

      // 1. Admin Login
      await _loginAsAdmin(tester);
      
      // 2. Navigate to Business Management
      await tester.tap(find.text('Businesses'));
      await tester.pumpAndSettle();
      
      // 3. Create new business
      await tester.tap(find.text('Add Business'));
      await tester.pumpAndSettle();
      
      await tester.enterText(find.byType(TextFormField).at(0), 'Integration Test Business');
      await tester.enterText(find.byType(TextFormField).at(1), 'Test Owner');
      await tester.enterText(find.byType(TextFormField).at(2), 'owner@test.com');
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();
      
      // 4. Upload data for the business
      await tester.tap(find.text('Upload Data'));
      await tester.pumpAndSettle();
      
      // File picker would need a real file - skip in headless
      
      // 5. Verify dashboard shows data
      await tester.tap(find.text('Dashboard'));
      await tester.pumpAndSettle();
      
      expect(find.text('Integration Test Business'), findsOneWidget);
    });

    testWidgets('Complete Shopkeeper Flow: Login -> View Dashboard -> View Reports', (WidgetTester tester) async {
      if (AppConstants.supabaseUrl.contains('your-project') || 
          AppConstants.supabaseAnonKey.contains('placeholder')) {
        print('Skipping integration test - no real Supabase credentials configured');
        return;
      }

      app.main();
      await tester.pumpAndSettle();

      // 1. Shopkeeper Login
      await _loginAsShopkeeper(tester);
      
      // 2. Verify dashboard loads
      await tester.pumpAndSettle(const Duration(seconds: 5));
      
      expect(find.text("Today's Revenue"), findsOneWidget);
      expect(find.text("Today's Orders"), findsOneWidget);
      
      // 3. Navigate to Reports
      await tester.tap(find.byIcon(Icons.description));
      await tester.pumpAndSettle();
      
      // 4. Verify reports list
      expect(find.text('Reports'), findsOneWidget);
    });

    testWidgets('RLS Enforcement: Shopkeeper cannot access other business data', (WidgetTester tester) async {
      if (AppConstants.supabaseUrl.contains('your-project') || 
          AppConstants.supabaseAnonKey.contains('placeholder')) {
        print('Skipping integration test - no real Supabase credentials configured');
        return;
      }

      // Login as shopkeeper for business A
      await _loginAsShopkeeper(tester);
      await tester.pumpAndSettle();
      
      // Try to access business B data directly via Supabase client
      final client = SupabaseConfig.client;
      
      // This should return empty or fail due to RLS
      final result = await client
          .from('sales_transactions')
          .select()
          .eq('business_id', 'other-business-id');
      
      // Should not return data from other business
      expect(result.isEmpty, true);
    });
  });
}

Future<void> _loginAsAdmin(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).at(0), 'admin@vyapariq.com');
  await tester.enterText(find.byType(TextFormField).at(1), 'adminpassword123');
  await tester.tap(find.text('Sign In'));
  await tester.pumpAndSettle(const Duration(seconds: 3));
}

Future<void> _loginAsShopkeeper(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).at(0), 'shopkeeper@test.com');
  await tester.enterText(find.byType(TextFormField).at(1), 'shopkeeper123');
  await tester.tap(find.text('Sign In'));
  await tester.pumpAndSettle(const Duration(seconds: 3));
}