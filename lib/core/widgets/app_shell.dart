import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_colors.dart';
import '../../features/auth/presentation/auth_controller.dart';

class NavigationItem {
  final String label;
  final IconData icon;
  final String route;

  const NavigationItem({
    required this.label,
    required this.icon,
    required this.route,
  });
}

const List<NavigationItem> appNavigation = [
  NavigationItem(label: 'Dashboard', icon: Icons.dashboard_outlined, route: '/dashboard'),
  NavigationItem(label: 'Profile', icon: Icons.person_outline, route: '/profile'),
  NavigationItem(label: 'Health Records', icon: Icons.description_outlined, route: '/health-records'),
  NavigationItem(label: 'Sync Log', icon: Icons.sync, route: '/sync-log'),
  NavigationItem(label: 'Diagnostics', icon: Icons.bug_report_outlined, route: '/diagnostics'),
  NavigationItem(label: 'AI Analysis', icon: Icons.psychology_outlined, route: '/ai-analysis'),
  NavigationItem(label: 'Reports', icon: Icons.bar_chart_outlined, route: '/reports'),
  NavigationItem(label: 'Medication', icon: Icons.medication_outlined, route: '/medication'),
  NavigationItem(label: 'Lifestyle', icon: Icons.favorite_border, route: '/lifestyle'),
  NavigationItem(label: 'Emergency', icon: Icons.warning_amber_outlined, route: '/emergency'),
  NavigationItem(label: 'Insurance', icon: Icons.shield_outlined, route: '/insurance'),
  NavigationItem(label: 'Admin', icon: Icons.admin_panel_settings_outlined, route: '/admin'),
  NavigationItem(label: 'Devices', icon: Icons.watch, route: '/devices'),
];

const List<NavigationItem> adminNavigation = [
  NavigationItem(label: 'Overview', icon: Icons.admin_panel_settings_outlined, route: '/admin'),
  NavigationItem(label: 'Users', icon: Icons.people_alt_outlined, route: '/admin/users'),
  NavigationItem(label: 'Reports', icon: Icons.fact_check_outlined, route: '/admin/reports'),
  NavigationItem(label: 'Devices', icon: Icons.settings_input_component_outlined, route: '/admin/devices'),
];

class AppShell extends ConsumerWidget {
  final Widget child;

  const AppShell({super.key, required this.child});

  int _selectedIndex(String location, List<NavigationItem> items) {
    var bestIndex = 0;
    var bestMatchLength = -1;

    for (var i = 0; i < items.length; i++) {
      final route = items[i].route;
      if (location.startsWith(route) && route.length > bestMatchLength) {
        bestIndex = i;
        bestMatchLength = route.length;
      }
    }

    return bestMatchLength == -1 ? 0 : bestIndex;
  }

  bool _isSelected(String location, NavigationItem item, List<NavigationItem> items) {
    return items[_selectedIndex(location, items)].route == item.route;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.toString();
    final isWide = MediaQuery.of(context).size.width >= 900;
    final authState = ref.watch(authControllerProvider);
    final isAdmin = authState.user?.isAdmin ?? false;
    final isAdminArea = isAdmin && location.startsWith('/admin');
    final navItems = isAdminArea
        ? adminNavigation
        : (isAdmin ? appNavigation : appNavigation.where((item) => item.route != '/admin').toList());
    final selectedIndex = _selectedIndex(location, navItems);

    Widget navList({bool isDrawer = false}) {
      return ListView(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        children: [
          for (final item in navItems)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                selected: _isSelected(location, item, navItems),
                selectedColor: Colors.white,
                selectedTileColor: AppColors.sage500,
                iconColor: AppColors.sage600,
                textColor: AppColors.sage700,
                leading: Icon(item.icon),
                title: Text(item.label),
                onTap: () {
                  if (isDrawer) Navigator.of(context).maybePop();
                  context.go(item.route);
                },
              ),
            ),
          const Divider(color: AppColors.sage200),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.sage700),
            title: const Text('Logout'),
            onTap: () async {
              if (isDrawer) Navigator.of(context).maybePop();
              await ref.read(authControllerProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      );
    }

    return Scaffold(
      drawer: isWide
          ? null
          : Drawer(
              backgroundColor: Colors.white,
              child: SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            radius: 18,
                            backgroundColor: AppColors.sage500,
                            child: Icon(Icons.favorite, color: Colors.white, size: 18),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            isAdminArea ? 'Admin Console' : 'Health App',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(child: navList(isDrawer: true)),
                  ],
                ),
              ),
            ),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isAdminArea ? 'Admin Workspace' : 'All-in-One Health',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(
              isAdminArea
                  ? 'Admin access${authState.user != null ? ' · ${authState.user!.email}' : ''}'
                  : 'Good to see you${authState.user != null ? ', ${authState.user!.name.split(' ').first}' : ''}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.sage600),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {
              context.go('/notifications');
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              backgroundColor: AppColors.sage200,
              child: Text(
                authState.user?.initials ?? 'U',
                style: const TextStyle(color: AppColors.sage800, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF2FBF6),
              Color(0xFFE8F5EF),
              Color(0xFFF8FBFA),
            ],
          ),
        ),
        child: Row(
          children: [
            if (isWide)
              NavigationRail(
                selectedIndex: selectedIndex,
                onDestinationSelected: (index) {
                  context.go(navItems[index].route);
                },
                backgroundColor: Colors.white.withOpacity(0.8),
                indicatorColor: AppColors.sage500,
                selectedIconTheme: const IconThemeData(color: Colors.white),
                selectedLabelTextStyle: const TextStyle(color: AppColors.sage700),
                unselectedIconTheme: const IconThemeData(color: AppColors.sage400),
                unselectedLabelTextStyle: const TextStyle(color: AppColors.sage600),
                destinations: [
                  for (final item in navItems)
                    NavigationRailDestination(
                      icon: Icon(item.icon),
                      selectedIcon: Icon(item.icon),
                      label: Text(item.label),
                    ),
                ],
              ),
            Expanded(
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: child,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
