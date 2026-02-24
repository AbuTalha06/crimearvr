import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/dukaan_provider.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'placeholder_tab_screen.dart';

class HomeShellScreen extends StatelessWidget {
  const HomeShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DukaanProvider>(
      builder: (context, provider, _) {
        final pages = [
          const HomeScreen(),
          const PlaceholderTabScreen(
            title: 'Sales',
            subtitle: 'Track daily summaries, trends, and item performance.',
          ),
          const PlaceholderTabScreen(
            title: 'Stock',
            subtitle: 'Manage inventory updates and reorder intelligence.',
          ),
          const PlaceholderTabScreen(
            title: 'Udhar',
            subtitle: 'Monitor customer credit and payment follow-ups.',
          ),
          const PlaceholderTabScreen(
            title: 'Profile',
            subtitle: 'Update your dukaan profile and preferences.',
          ),
        ];

        return Scaffold(
          body: IndexedStack(index: provider.selectedTab, children: pages),
          bottomNavigationBar: NavigationBar(
            backgroundColor: const Color(0xFF11151E),
            indicatorColor: AppColors.royalIndigo.withOpacity( 0.8),
            selectedIndex: provider.selectedTab,
            onDestinationSelected: provider.setTab,
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
              NavigationDestination(
                  icon: Icon(Icons.bar_chart_rounded), label: 'Sales'),
              NavigationDestination(icon: Icon(Icons.inventory_2_outlined), label: 'Stock'),
              NavigationDestination(icon: Icon(Icons.groups_rounded), label: 'Udhar'),
              NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
            ],
          ),
        );
      },
    );
  }
}
