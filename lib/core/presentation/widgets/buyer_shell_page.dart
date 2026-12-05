import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'sf_floating_nav_bar.dart';

/// Persistent floating dock navigation shell for the Buyer (`ROLE_USER`).
class BuyerShellPage extends StatelessWidget {
  const BuyerShellPage({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: SfFloatingNavBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        items: const [
          SfNavItem(
            key: ValueKey('nav_catalog'),
            icon: Icons.directions_car_outlined,
            selectedIcon: Icons.directions_car_rounded,
            label: 'Catalog',
          ),
          SfNavItem(
            key: ValueKey('nav_simulator'),
            icon: Icons.calculate_outlined,
            selectedIcon: Icons.calculate_rounded,
            label: 'Simulator',
          ),
          SfNavItem(
            key: ValueKey('nav_scoring'),
            icon: Icons.speed_outlined,
            selectedIcon: Icons.speed_rounded,
            label: 'Scoring',
          ),
          SfNavItem(
            key: ValueKey('nav_credits'),
            icon: Icons.assignment_outlined,
            selectedIcon: Icons.assignment_rounded,
            label: 'Credits',
          ),
          SfNavItem(
            key: ValueKey('nav_profile'),
            icon: Icons.person_outline_rounded,
            selectedIcon: Icons.person_rounded,
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
