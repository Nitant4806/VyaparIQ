import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vyapariq/data/models/user_model.dart';
import 'package:vyapariq/presentation/auth/screens/login_screen.dart';
import 'package:vyapariq/presentation/providers/app_providers.dart';

class FakeAuthStateNotifier extends StateNotifier<AsyncValue<UserModel?>>
    implements AuthStateNotifier {
  FakeAuthStateNotifier(super.initialState, {this.onSignIn});

  final Future<void> Function(String email, String password)? onSignIn;

  @override
  Future<void> signIn(final String email, final String password) async {
    if (onSignIn != null) {
      await onSignIn!(email, password);
    }
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<void> sendOtp(final String phone) async {}

  @override
  Future<void> verifyOtp(final String phone, final String otp) async {}

  @override
  Future<void> resetPassword(final String email) async {}

  @override
  void updateUser(final UserModel user) {}
}

void main() {
  group('LoginScreen', () {
    GoRouter createRouter() => GoRouter(
          initialLocation: '/auth/login',
          routes: [
            GoRoute(
              path: '/auth/login',
              builder: (final context, final state) => const LoginScreen(),
            ),
            GoRoute(
              path: '/auth/verify-otp',
              builder: (final context, final state) => const Scaffold(body: Text('OTP')),
            ),
            GoRoute(
              path: '/auth/forgot-password',
              builder: (final context, final state) => const Scaffold(body: Text('Forgot Password')),
            ),
            GoRoute(
              path: '/shopkeeper/home',
              builder: (final context, final state) => const Scaffold(body: Text('Shopkeeper Home')),
            ),
            GoRoute(
              path: '/admin/dashboard',
              builder: (final context, final state) => const Scaffold(body: Text('Admin Dashboard')),
            ),
          ],
        );

    testWidgets('shows email and password fields by default', (final WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith(
            (final ref) => FakeAuthStateNotifier(const AsyncValue.data(null)),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: createRouter()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('switches to phone login when toggled', (final WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith(
            (final ref) => FakeAuthStateNotifier(const AsyncValue.data(null)),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: createRouter()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Phone'));
      await tester.pumpAndSettle();

      expect(find.text('Phone Number'), findsOneWidget);
      expect(find.text('9876543210'), findsOneWidget);
      expect(find.byType(TextFormField), findsOneWidget);
    });

    testWidgets('shows validation error for empty email', (final WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith(
            (final ref) => FakeAuthStateNotifier(const AsyncValue.data(null)),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: createRouter()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Email is required'), findsOneWidget);
    });

    testWidgets('shows validation error for empty password', (final WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith(
            (final ref) => FakeAuthStateNotifier(const AsyncValue.data(null)),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: createRouter()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, 'test@example.com');
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Password is required'), findsOneWidget);
    });

    testWidgets('navigates to forgot password screen', (final WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith(
            (final ref) => FakeAuthStateNotifier(const AsyncValue.data(null)),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: createRouter()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Forgot Password?'));
      await tester.pumpAndSettle();

      expect(find.text('Forgot Password'), findsOneWidget);
    });

    testWidgets('shows loading indicator during sign in', (final WidgetTester tester) async {
      final completer = Completer<void>();
      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith(
            (final ref) => FakeAuthStateNotifier(
              const AsyncValue.data(null),
              onSignIn: (final _, final __) => completer.future,
            ),
          ),
        ],
      );
      addTearDown(() {
        if (!completer.isCompleted) completer.complete();
        container.dispose();
      });

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: createRouter()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, 'admin@vyapariq.com');
      await tester.enterText(find.byType(TextFormField).last, 'password123');
      await tester.tap(find.text('Sign In'));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });
}
