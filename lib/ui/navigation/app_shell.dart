import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/breakpoints.dart';
import '../../providers/contract_provider.dart';
import '../../providers/service_visit_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/subscription_provider.dart';
import '../contracts/contracts_screen.dart';
import '../contracts/contract_form_screen.dart';
import '../customers/customers_screen.dart';
import '../customers/customer_form_dialog.dart';
import '../dashboard/dashboard_screen.dart';
import '../documents/documents_history_screen.dart';
import '../reminders/reminders_screen.dart';
import '../service_visits/service_visits_screen.dart';
import '../service_visits/service_visit_form_screen.dart';
import '../settings/settings_screen.dart';
import 'widgets/quick_entry_sheet.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  void _showQuickActionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const QuickEntrySheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Breakpoints.isDesktop(context);
    final isTablet = Breakpoints.isTablet(context);
    final settingsProv = context.watch<SettingsProvider>();
    final contractProv = context.watch<ContractProvider>();
    final visitProv = context.watch<ServiceVisitProvider>();
    final subProv = context.watch<SubscriptionProvider>();

    final expiringCount = contractProv.expiringSoonCount + contractProv.expiredCount;
    final todayVisitsCount = visitProv.visitsScheduledToday.length;

    final screens = [
      DashboardScreen(onTabSelected: (idx) => setState(() => _currentIndex = idx)),
      const ServiceVisitsScreen(), // Activity
      const ContractsScreen(),
      const CustomersScreen(),
      const RemindersScreen(),
      const DocumentsHistoryScreen(),
      const SettingsScreen(),
    ];

    if (isDesktop) {
      // Desktop Layout: Responsive Sidebar Navigation + Wide Content
      return Scaffold(
        body: Row(
          children: [
            _buildDesktopSidebar(context, settingsProv, subProv, expiringCount, todayVisitsCount),
            const VerticalDivider(width: 1, thickness: 1, color: AppColors.border),
            Expanded(
              child: screens[_currentIndex],
            ),
          ],
        ),
      );
    }

    if (isTablet) {
      // Tablet Layout: Navigation Rail + Content
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _currentIndex < 5 ? _currentIndex : 0,
              onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
              labelType: NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: InkWell(
                  onTap: () => _showQuickActionSheet(context),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.fabColor,
                      shape: BoxShape.circle,
                      boxShadow: const [
                        BoxShadow(color: AppColors.fabShadow, blurRadius: 10, offset: Offset(0, 4)),
                      ],
                    ),
                    child: const Icon(Icons.add_rounded, color: Colors.white, size: 26),
                  ),
                ),
              ),
              destinations: [
                const NavigationRailDestination(
                  icon: Icon(Icons.grid_view_outlined),
                  selectedIcon: Icon(Icons.grid_view_rounded),
                  label: Text('Home'),
                ),
                NavigationRailDestination(
                  icon: Badge(
                    isLabelVisible: todayVisitsCount > 0,
                    label: Text('$todayVisitsCount'),
                    child: const Icon(Icons.build_circle_outlined),
                  ),
                  selectedIcon: const Icon(Icons.build_circle_rounded),
                  label: const Text('Activity'),
                ),
                NavigationRailDestination(
                  icon: Badge(
                    isLabelVisible: expiringCount > 0,
                    label: Text('$expiringCount'),
                    child: const Icon(Icons.description_outlined),
                  ),
                  selectedIcon: const Icon(Icons.description_rounded),
                  label: const Text('Contracts'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.people_alt_outlined),
                  selectedIcon: Icon(Icons.people_alt_rounded),
                  label: Text('Clients'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.notifications_none_rounded),
                  selectedIcon: Icon(Icons.notifications_rounded),
                  label: Text('Alerts'),
                ),
              ],
            ),
            const VerticalDivider(width: 1, thickness: 1, color: AppColors.border),
            Expanded(
              child: screens[_currentIndex],
            ),
          ],
        ),
      );
    }

    // Mobile Layout with Floating Bottom Dock and Center FAB (Matching Reference Design!)
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: screens[_currentIndex],
      // Bottom Floating Dock with Center Golden Amber FAB
      bottomNavigationBar: Container(
        padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
        color: Colors.transparent,
        child: Container(
          height: 68,
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : AppColors.lightCard,
            borderRadius: BorderRadius.circular(34),
            border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.3 : 0.06),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildDockItem(0, Icons.grid_view_outlined, Icons.grid_view_rounded, 'Home', isDark),
              _buildDockItem(1, Icons.build_circle_outlined, Icons.build_circle_rounded, 'Activity', isDark, badgeCount: todayVisitsCount),
              
              // Center Elevated Floating Action Button (Warm Golden Amber Glow)
              GestureDetector(
                onTap: () => _showQuickActionSheet(context),
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.fabColor,
                    shape: BoxShape.circle,
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.fabShadow,
                        blurRadius: 14,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(Icons.add_rounded, color: Colors.white, size: 28),
                  ),
                ),
              ),

              _buildDockItem(2, Icons.description_outlined, Icons.description_rounded, 'Contracts', isDark, badgeCount: expiringCount),
              _buildDockItem(3, Icons.people_alt_outlined, Icons.people_alt_rounded, 'Clients', isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDockItem(
    int index,
    IconData icon,
    IconData activeIcon,
    String label,
    bool isDark, {
    int? badgeCount,
  }) {
    final isSelected = _currentIndex == index;

    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Badge(
              isLabelVisible: badgeCount != null && badgeCount > 0,
              label: Text('$badgeCount'),
              backgroundColor: AppColors.primary,
              child: Icon(
                isSelected ? activeIcon : icon,
                color: isSelected
                    ? (isDark ? AppColors.primary : AppColors.darkPill)
                    : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                size: 22,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected
                    ? (isDark ? AppColors.primary : AppColors.darkPill)
                    : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopSidebar(
    BuildContext context,
    SettingsProvider settingsProv,
    SubscriptionProvider subProv,
    int expiringCount,
    int todayVisitsCount,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: 270,
      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo & Branding
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: const [
                      BoxShadow(color: AppColors.fabShadow, blurRadius: 10, offset: Offset(0, 4)),
                    ],
                  ),
                  child: const Icon(Icons.handyman_rounded, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      settingsProv.settings.businessName.isNotEmpty
                          ? settingsProv.settings.businessName
                          : 'AMC Manager',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: -0.2),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'SLA & Operations Suite',
                      style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Quick Action Button in Sidebar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                ),
                onPressed: () => _showQuickActionSheet(context),
                icon: const Icon(Icons.add_rounded, size: 20),
                label: const Text('Quick Action', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 1, color: AppColors.border),

          // Navigation Links
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              children: [
                _buildSidebarItem(0, Icons.grid_view_outlined, Icons.grid_view_rounded, 'Dashboard'),
                _buildSidebarItem(
                  1,
                  Icons.build_circle_outlined,
                  Icons.build_circle_rounded,
                  'Service Visits (Activity)',
                  badgeCount: todayVisitsCount,
                  badgeColor: AppColors.primary,
                ),
                _buildSidebarItem(
                  2,
                  Icons.description_outlined,
                  Icons.description_rounded,
                  'AMC Contracts',
                  badgeCount: expiringCount,
                  badgeColor: AppColors.warning,
                ),
                _buildSidebarItem(3, Icons.people_alt_outlined, Icons.people_alt_rounded, 'Clients & Accounts'),
                _buildSidebarItem(4, Icons.notifications_none_rounded, Icons.notifications_rounded, 'Renewal Reminders'),
                _buildSidebarItem(5, Icons.folder_outlined, Icons.folder_rounded, 'Document Archive'),
                _buildSidebarItem(6, Icons.settings_outlined, Icons.settings_rounded, 'Settings & Profile'),
              ],
            ),
          ),

          // Footer
          const Divider(height: 1, thickness: 1, color: AppColors.border),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Offline SQLite Mode', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.statusActive)),
                      Text('Local Data Engine', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(settingsProv.themeMode == ThemeMode.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined, size: 20),
                  onPressed: () => settingsProv.toggleTheme(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(
    int index,
    IconData icon,
    IconData activeIcon,
    String title, {
    int? badgeCount,
    Color? badgeColor,
  }) {
    final isSelected = _currentIndex == index;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: isSelected
            ? (isDark ? AppColors.primary.withOpacity(0.18) : const Color(0xFFFDECD8))
            : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(
          isSelected ? activeIcon : icon,
          color: isSelected ? AppColors.primary : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
          size: 20,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? (isDark ? AppColors.primary : AppColors.lightTextPrimary) : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
          ),
        ),
        trailing: (badgeCount != null && badgeCount > 0)
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: (badgeColor ?? AppColors.primary).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$badgeCount',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: badgeColor ?? AppColors.primary,
                  ),
                ),
              )
            : null,
        onTap: () => setState(() => _currentIndex = index),
      ),
    );
  }
}
