import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../features/catalog/presentation/pages/catalog_page.dart';
import '../../../features/catalog/presentation/pages/vehicle_comparison_page.dart';
import '../../../features/catalog/presentation/pages/vehicle_detail_page.dart';
import '../../../features/financing/presentation/pages/applications_page.dart';
import '../../../features/financing/presentation/pages/simulator_page.dart';
import '../../../features/iam/presentation/pages/forgot_password_page.dart';
import '../../../features/iam/presentation/pages/register_onboarding_page.dart';
import '../../../features/iam/presentation/pages/sign_in_page.dart';
import '../../../features/iam/presentation/providers/iam_providers.dart';
import '../../../features/profiles/presentation/pages/profile_page.dart';
import '../../../features/scoring/presentation/pages/scoring_page.dart';
import '../widgets/buyer_shell_page.dart';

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
                builder: (context, state) => SimulatorPage(
                  preselectedVehicleId:
                      state.uri.queryParameters['vehicleId'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/scoring',
                builder: (context, state) => const ScoringPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/applications',
                builder: (context, state) => const ApplicationsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
