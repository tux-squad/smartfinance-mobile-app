import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../features/catalog/presentation/pages/catalog_page.dart';
import '../../../features/catalog/presentation/pages/vehicle_comparison_page.dart';
import '../../../features/catalog/presentation/pages/vehicle_detail_page.dart';
import '../../../features/iam/presentation/pages/forgot_password_page.dart';
import '../../../features/iam/presentation/pages/register_onboarding_page.dart';
import '../../../features/iam/presentation/pages/sign_in_page.dart';
import '../../../features/iam/presentation/providers/iam_providers.dart';
import '../widgets/buyer_shell_page.dart';
import '../widgets/sf_page_header.dart';

/// Declarative router configuration for the SmartFinance Drive buyer app.
final appRouterProvider = Provider<GoRouter>((ref) {
  final isAuthenticated = ref.watch(
    authControllerProvider.select((state) => state.isAuthenticated),
  );

  return GoRouter(
    initialLocation: '/catalog',
    redirect: (context, state) {
      final location = state.matchedLocation;
      final isAuthRoute = location == '/login' ||
          location == '/register' ||
          location == '/forgot-password';

      if (!isAuthenticated && !isAuthRoute) {
        return '/login';
      }
      if (isAuthenticated && isAuthRoute) {
        return '/catalog';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const SignInPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterOnboardingPage(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return BuyerShellPage(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/catalog',
                builder: (context, state) => const CatalogPage(),
                routes: [
                  GoRoute(
                    path: 'compare',
                    builder: (context, state) => const VehicleComparisonPage(),
                  ),
                  GoRoute(
                    path: ':vehicleId',
                    builder: (context, state) => VehicleDetailPage(
                      vehicleId: state.pathParameters['vehicleId'] ?? '',
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/simulator',
                builder: (context, state) => const _PlaceholderSection(
                  title: 'Credit Simulator',
                  subtitle:
                      'Calculate TEA, TCEA, VAN, TIR, and SBS payment schedules.',
                  icon: Icons.calculate_outlined,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/scoring',
                builder: (context, state) => const _PlaceholderSection(
                  title: 'Credit Scoring',
                  subtitle:
                      'Check your pre-evaluation score (300 - 850) and DTI.',
                  icon: Icons.speed_outlined,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/applications',
                builder: (context, state) => const _PlaceholderSection(
                  title: 'Applications',
                  subtitle:
                      'Track your credit applications and test drive bookings.',
                  icon: Icons.assignment_outlined,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const _PlaceholderSection(
                  title: 'Buyer Profile',
                  subtitle:
                      'Manage your RENIEC-verified profile and preferences.',
                  icon: Icons.person_outline,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

class _PlaceholderSection extends StatelessWidget {
  const _PlaceholderSection({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Column(
        children: [
          SfPageHeader(
            badgeLabel: 'COMING SOON',
            title: title,
            subtitle: subtitle,
          ),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 56, color: theme.colorScheme.primary),
                    const SizedBox(height: 16),
                    Text(title, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
