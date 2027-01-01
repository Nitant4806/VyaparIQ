import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/dimensions.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/text_styles.dart';
import '../admin/screens/admin_business_dashboard_screen.dart';
import '../admin/screens/admin_dashboard.dart';
import '../admin/screens/admin_reports_screen.dart';
import '../admin/screens/audit_logs_screen.dart';
import '../admin/screens/business_management.dart';
import '../admin/screens/create_business_screen.dart';
import '../admin/screens/data_editor_screen.dart';
import '../admin/screens/data_upload_screen.dart';
import '../admin/screens/import_history_screen.dart';
import '../admin/screens/report_editor_screen.dart';
import '../auth/screens/forgot_password_screen.dart';
import '../auth/screens/login_screen.dart';
import '../auth/screens/otp_verification_screen.dart';
import '../auth/screens/splash_screen.dart';
import '../providers/app_providers.dart';
import '../shopkeeper/screens/analytics_screen.dart';
import '../shopkeeper/screens/business_journey_screen.dart';
import '../shopkeeper/screens/customers_screen.dart';
import '../shopkeeper/screens/daily_analytics_screen.dart';
import '../shopkeeper/screens/data_sheet_screen.dart';
import '../shopkeeper/screens/home_dashboard.dart';
import '../shopkeeper/screens/insights_screen.dart';
import '../shopkeeper/screens/profile_screen.dart';
import '../shopkeeper/screens/recommendations_screen.dart';
import '../shopkeeper/screens/report_detail_screen.dart';
import '../shopkeeper/screens/reports_screen.dart';
import '../shopkeeper/screens/target_tracker_screen.dart';

// Reuses the canonical authVersionProvider from app_providers.dart so
// AuthStateNotifier updates always trigger GoRouter redirect refresh.

CustomTransitionPage<void> _vyaparPage(final GoRouterState state, final Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 200),
    reverseTransitionDuration: const Duration(milliseconds: 160),
    transitionsBuilder: (final context, final animation, final secondaryAnimation, final child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.018),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

final appRouterProvider = Provider<GoRouter>((final ref) {
  final authVersion = ref.watch(authVersionProvider);

  return GoRouter(
    initialLocation: '/splash',
    debugLogDiagnostics: false,
    refreshListenable: authVersion,
    redirect: (final context, final state) {
      final authState = ref.read(authStateProvider);
      final isAuthenticated = authState.hasValue && authState.value != null;
      final isAuthRoute = state.matchedLocation.startsWith('/auth') || state.matchedLocation == '/splash';
      final isAdminRoute = state.matchedLocation.startsWith('/admin');
      final isShopkeeperRoute = state.matchedLocation.startsWith('/shopkeeper');
      final userRole = authState.value?.role ?? 'shopkeeper';

      if (state.matchedLocation.startsWith('/auth/verify-otp')) return null;

      if (!isAuthenticated) {
        if (isAuthRoute) return null;
        return '/auth/login';
      }

      if (isAuthRoute) {
        return userRole == AppConstants.roleAdmin ? '/admin/dashboard' : '/shopkeeper/home';
      }

      if (isAdminRoute && userRole != AppConstants.roleAdmin) {
        return '/shopkeeper/home';
      }

      if (isShopkeeperRoute && userRole == AppConstants.roleAdmin) {
        return '/admin/dashboard';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        pageBuilder: (final context, final state) => _vyaparPage(state, const SplashScreen()),
      ),
      GoRoute(
        path: '/auth/login',
        name: 'login',
        pageBuilder: (final context, final state) => _vyaparPage(state, const LoginScreen()),
      ),
      GoRoute(
        path: '/auth/forgot-password',
        name: 'forgot-password',
        pageBuilder: (final context, final state) => _vyaparPage(state, const ForgotPasswordScreen()),
      ),
      GoRoute(
        path: '/auth/verify-otp',
        name: 'verify-otp',
        pageBuilder: (final context, final state) => _vyaparPage(state, OtpVerificationScreen.fromRoute(state)),
      ),

      // Admin Routes
      ShellRoute(
        builder: (final context, final state, final child) => AdminShell(child: child),
        routes: [
          GoRoute(
            path: '/admin/dashboard',
            name: 'admin-dashboard',
            pageBuilder: (final context, final state) => _vyaparPage(state, const AdminDashboardScreen()),
          ),
          GoRoute(
            path: '/admin/businesses',
            name: 'admin-businesses',
            pageBuilder: (final context, final state) => _vyaparPage(state, const BusinessManagementScreen()),
          ),
          GoRoute(
            path: '/admin/businesses/create',
            name: 'admin-create-business',
            pageBuilder: (final context, final state) => _vyaparPage(state, const CreateBusinessScreen()),
          ),
          GoRoute(
            path: '/admin/businesses/:businessId/dashboard',
            name: 'admin-business-dashboard',
            pageBuilder: (final context, final state) {
              final businessId = state.pathParameters['businessId']!;
              return _vyaparPage(state, AdminBusinessDashboardScreen(businessId: businessId));
            },
          ),
          GoRoute(
            path: '/admin/businesses/:businessId/data-upload',
            name: 'admin-data-upload',
            pageBuilder: (final context, final state) => _vyaparPage(
              state,
              DataUploadScreen(businessId: state.pathParameters['businessId']!),
            ),
          ),
          GoRoute(
            path: '/admin/businesses/:businessId/data-editor',
            name: 'admin-data-editor',
            pageBuilder: (final context, final state) => _vyaparPage(
              state,
              DataEditorScreen(businessId: state.pathParameters['businessId']!),
            ),
          ),
          GoRoute(
            path: '/admin/businesses/:businessId/reports',
            name: 'admin-reports',
            pageBuilder: (final context, final state) => _vyaparPage(
              state,
              AdminReportsScreen(businessId: state.pathParameters['businessId']!),
            ),
          ),
          GoRoute(
            path: '/admin/businesses/:businessId/reports/:reportId/edit',
            name: 'admin-report-editor',
            pageBuilder: (final context, final state) => _vyaparPage(
              state,
              ReportEditorScreen(
                businessId: state.pathParameters['businessId']!,
                reportId: state.pathParameters['reportId']!,
              ),
            ),
          ),
          GoRoute(
            path: '/admin/businesses/:businessId/imports',
            name: 'admin-import-history',
            pageBuilder: (final context, final state) => _vyaparPage(
              state,
              ImportHistoryScreen(businessId: state.pathParameters['businessId']!),
            ),
          ),
          GoRoute(
            path: '/admin/businesses/:businessId/audit-logs',
            name: 'admin-audit-logs',
            pageBuilder: (final context, final state) => _vyaparPage(
              state,
              AuditLogsScreen(businessId: state.pathParameters['businessId']!),
            ),
          ),
        ],
      ),

      // Shopkeeper Routes
      ShellRoute(
        builder: (final context, final state, final child) => ShopkeeperShell(child: child),
        routes: [
          GoRoute(
            path: '/shopkeeper/home',
            name: 'shopkeeper-home',
            pageBuilder: (final context, final state) => _vyaparPage(state, const HomeDashboardScreen()),
          ),
          GoRoute(
            path: '/shopkeeper/daily-analytics',
            name: 'shopkeeper-daily-analytics',
            pageBuilder: (final context, final state) {
              final rawDate = state.uri.queryParameters['date'];
              final parsed = rawDate != null ? DateTime.tryParse(rawDate) : null;
              return _vyaparPage(state, DailyAnalyticsScreen(initialDate: parsed));
            },
          ),
          GoRoute(
            path: '/shopkeeper/data-sheet',
            name: 'shopkeeper-data-sheet',
            pageBuilder: (final context, final state) => _vyaparPage(state, const DataSheetScreen()),
          ),
          GoRoute(
            path: '/shopkeeper/analytics',
            name: 'shopkeeper-analytics',
            pageBuilder: (final context, final state) => _vyaparPage(state, const AnalyticsScreen()),
          ),
          GoRoute(
            path: '/shopkeeper/customers',
            name: 'shopkeeper-customers',
            pageBuilder: (final context, final state) => _vyaparPage(state, const CustomersScreen()),
          ),
          GoRoute(
            path: '/shopkeeper/reports',
            name: 'shopkeeper-reports',
            pageBuilder: (final context, final state) => _vyaparPage(state, const ReportsScreen()),
          ),
          GoRoute(
            path: '/shopkeeper/reports/:reportId',
            name: 'shopkeeper-report-detail',
            pageBuilder: (final context, final state) => _vyaparPage(
              state,
              ReportDetailScreen(reportId: state.pathParameters['reportId']!),
            ),
          ),
          GoRoute(
            path: '/shopkeeper/insights',
            name: 'shopkeeper-insights',
            pageBuilder: (final context, final state) => _vyaparPage(state, const InsightsScreen()),
          ),
          GoRoute(
            path: '/shopkeeper/recommendations',
            name: 'shopkeeper-recommendations',
            pageBuilder: (final context, final state) => _vyaparPage(state, const RecommendationsScreen()),
          ),
          GoRoute(
            path: '/shopkeeper/profile',
            name: 'shopkeeper-profile',
            pageBuilder: (final context, final state) => _vyaparPage(state, const ProfileScreen()),
          ),
          GoRoute(
            path: '/shopkeeper/business-journey',
            name: 'shopkeeper-business-journey',
            pageBuilder: (final context, final state) => _vyaparPage(state, const BusinessJourneyScreen()),
          ),
          GoRoute(
            path: '/shopkeeper/targets',
            name: 'shopkeeper-targets',
            pageBuilder: (final context, final state) => _vyaparPage(state, const TargetTrackerScreen()),
          ),
        ],
      ),
    ],
    errorBuilder: (final context, final state) => Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 56, color: AppColors.danger),
              const SizedBox(height: 16),
              Text('Page not found: ${state.error}', textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go('/shopkeeper/home'),
                child: const Text('Go Home'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
});

class _NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const _NavItem({required this.label, required this.icon, required this.activeIcon});
}

/// Custom responsive commercial sidebar + mobile dock for Admin Control Centre.
class AdminShell extends ConsumerWidget {
  final Widget child;

  const AdminShell({super.key, required this.child});

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    final location = GoRouterState.of(context).matchedLocation;
    final selectedIndex = location.startsWith('/admin/businesses') ? 1 : 0;
    final items = const [
      _NavItem(label: 'Overview', icon: Icons.space_dashboard_outlined, activeIcon: Icons.space_dashboard_rounded),
      _NavItem(label: 'Businesses', icon: Icons.storefront_outlined, activeIcon: Icons.storefront_rounded),
    ];

    void onTap(final int index) {
      if (index == 0) context.go('/admin/dashboard');
      if (index == 1) context.go('/admin/businesses');
    }

    return LayoutBuilder(
      builder: (final ctx, final constraints) {
        final isDesktop = constraints.maxWidth >= 720;
        if (!isDesktop) {
          return Scaffold(
            body: child,
            bottomNavigationBar: _VyaparBottomNavBar(
              items: items,
              selectedIndex: selectedIndex,
              onTap: onTap,
              trailingAction: IconButton(
                tooltip: 'Logout',
                icon: const Icon(Icons.logout_rounded, size: 20),
                onPressed: () async {
                  await ref.read(authStateProvider.notifier).signOut();
                  ref.read(selectedBusinessProvider.notifier).state = null;
                  if (context.mounted) context.go('/auth/login');
                },
              ),
            ),
          );
        }

        return Scaffold(
          body: Row(
            children: [
              _VyaparSideRail(
                subtitle: 'ADMIN CONTROL',
                items: items,
                selectedIndex: selectedIndex,
                onTap: onTap,
                onToggleTheme: () {
                  final current = ref.read(themeModeProvider);
                  ref.read(themeModeProvider.notifier).setThemeMode(
                        current == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
                      );
                },
                onLogout: () async {
                  await ref.read(authStateProvider.notifier).signOut();
                  ref.read(selectedBusinessProvider.notifier).state = null;
                  if (context.mounted) context.go('/auth/login');
                },
              ),
              Expanded(child: child),
            ],
          ),
        );
      },
    );
  }
}

/// Custom responsive commercial bottom dock (phone) / sidebar (tablet & desktop) for Shopkeepers.
class ShopkeeperShell extends ConsumerWidget {
  final Widget child;

  const ShopkeeperShell({super.key, required this.child});

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final location = GoRouterState.of(context).matchedLocation;
    final selectedIndex = _getSelectedIndex(location);
    final items = [
      _NavItem(label: l10n.t('home'), icon: Icons.home_outlined, activeIcon: Icons.home_rounded),
      _NavItem(label: l10n.t('analytics'), icon: Icons.analytics_outlined, activeIcon: Icons.analytics_rounded),
      _NavItem(label: l10n.t('customers'), icon: Icons.people_outline_rounded, activeIcon: Icons.people_rounded),
      _NavItem(label: l10n.t('reports'), icon: Icons.description_outlined, activeIcon: Icons.description_rounded),
      _NavItem(label: l10n.t('data_sheet'), icon: Icons.grid_on_outlined, activeIcon: Icons.grid_on_rounded),
      _NavItem(label: l10n.t('profile'), icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded),
    ];

    return LayoutBuilder(
      builder: (final ctx, final constraints) {
        final isWide = constraints.maxWidth >= 840;
        if (!isWide) {
          return Scaffold(
            body: child,
            bottomNavigationBar: _VyaparBottomNavBar(
              items: items,
              selectedIndex: selectedIndex,
              onTap: (final i) => _onDestinationSelected(context, i),
            ),
          );
        }

        return Scaffold(
          body: Row(
            children: [
              _VyaparSideRail(
                subtitle: 'OWNER SUITE',
                items: items,
                selectedIndex: selectedIndex,
                onTap: (final i) => _onDestinationSelected(context, i),
                onToggleTheme: () {
                  final current = ref.read(themeModeProvider);
                  ref.read(themeModeProvider.notifier).setThemeMode(
                        current == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
                      );
                },
              ),
              Expanded(child: child),
            ],
          ),
        );
      },
    );
  }

  int _getSelectedIndex(final String location) {
    if (location == '/shopkeeper/home') return 0;
    if (location.startsWith('/shopkeeper/analytics') ||
        location.startsWith('/shopkeeper/daily-analytics') ||
        location.startsWith('/shopkeeper/targets')) {
      return 1;
    }
    if (location.startsWith('/shopkeeper/customers')) return 2;
    if (location.startsWith('/shopkeeper/reports')) return 3;
    if (location.startsWith('/shopkeeper/data-sheet')) return 4;
    if (location.startsWith('/shopkeeper/profile') ||
        location.startsWith('/shopkeeper/insights') ||
        location.startsWith('/shopkeeper/recommendations') ||
        location.startsWith('/shopkeeper/business-journey')) {
      return 5;
    }
    return 0;
  }

  void _onDestinationSelected(final BuildContext context, final int index) {
    switch (index) {
      case 0:
        context.go('/shopkeeper/home');
      case 1:
        context.go('/shopkeeper/analytics');
      case 2:
        context.go('/shopkeeper/customers');
      case 3:
        context.go('/shopkeeper/reports');
      case 4:
        context.go('/shopkeeper/data-sheet');
      case 5:
        context.go('/shopkeeper/profile');
    }
  }
}

class _VyaparBottomNavBar extends StatelessWidget {
  final List<_NavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final Widget? trailingAction;

  const _VyaparBottomNavBar({
    required this.items,
    required this.selectedIndex,
    required this.onTap,
    this.trailingAction,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isCompactMobile = MediaQuery.sizeOf(context).width < 390;
    final bg = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final activeColor = isDark ? AppColors.primaryTealLight : AppColors.primaryTealDark;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        border: Border(top: BorderSide(color: border, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: isCompactMobile ? 60 : 64,
          child: Row(
            children: [
              ...items.asMap().entries.map((final entry) {
                final i = entry.key;
                final item = entry.value;
                final selected = i == selectedIndex;
                return Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: EdgeInsets.symmetric(
                                horizontal: isCompactMobile || items.length > 5 ? 8 : 14,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: selected ? activeColor.withValues(alpha: 0.13) : Colors.transparent,
                                borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                              ),
                              child: Icon(
                                selected ? item.activeIcon : item.icon,
                                size: isCompactMobile ? 20 : 21,
                                color: selected ? activeColor : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.label,
                              style: AppTextStyles.labelSmall.copyWith(
                                fontSize: isCompactMobile ? 10 : 10.5,
                                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                color: selected ? activeColor : theme.colorScheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
              if (trailingAction != null) trailingAction!,
            ],
          ),
        ),
      ),
    );
  }
}

class _VyaparSideRail extends StatelessWidget {
  final String subtitle;
  final List<_NavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onToggleTheme;
  final VoidCallback? onLogout;

  const _VyaparSideRail({
    required this.subtitle,
    required this.items,
    required this.selectedIndex,
    required this.onTap,
    required this.onToggleTheme,
    this.onLogout,
  });

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final activeBg = (isDark ? AppColors.primaryTealLight : AppColors.primaryTeal).withValues(alpha: 0.12);
    final activeFg = isDark ? AppColors.primaryTealLight : AppColors.primaryTealDark;

    return Material(
      color: bg,
      child: Container(
        width: 212,
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: border, width: 1)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: const Color(0xFF23344D)),
                  ),
                  child: const Center(
                    child: Text(
                      'VIQ',
                      style: TextStyle(
                        color: AppColors.primaryTealLight,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('VyaparIQ', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      Text(
                        subtitle,
                        style: AppTextStyles.kicker.copyWith(fontSize: 9.5, color: activeFg),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ...items.asMap().entries.map((final entry) {
            final i = entry.key;
            final item = entry.value;
            final selected = i == selectedIndex;
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Material(
                color: selected ? activeBg : Colors.transparent,
                borderRadius: BorderRadius.circular(9),
                child: InkWell(
                  onTap: () => onTap(i),
                  borderRadius: BorderRadius.circular(9),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                    child: Row(
                      children: [
                        Icon(
                          selected ? item.activeIcon : item.icon,
                          size: 19,
                          color: selected ? activeFg : theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item.label,
                            style: AppTextStyles.labelLarge.copyWith(
                              color: selected ? activeFg : theme.colorScheme.onSurfaceVariant,
                              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          const Spacer(),
          Divider(color: border, height: 1),
          const SizedBox(height: 8),
          ListTile(
            dense: true,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            leading: const Icon(Icons.brightness_6_outlined, size: 18),
            title: const Text('Theme', style: AppTextStyles.labelMedium),
            onTap: onToggleTheme,
          ),
          if (onLogout != null)
            ListTile(
              dense: true,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              leading: const Icon(Icons.logout_rounded, size: 18, color: AppColors.danger),
              title: Text(
                'Logout',
                style: AppTextStyles.labelMedium.copyWith(color: AppColors.danger),
              ),
              onTap: onLogout,
            ),
        ],
      ),
      ),
    );
  }
}
