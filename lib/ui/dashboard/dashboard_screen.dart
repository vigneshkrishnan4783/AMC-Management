import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/breakpoints.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/contract.dart';
import '../../data/models/customer.dart';
import '../../data/models/service_visit.dart';
import '../../providers/contract_provider.dart';
import '../../providers/customer_provider.dart';
import '../../providers/service_visit_provider.dart';
import '../../providers/settings_provider.dart';
import '../contracts/contract_detail_screen.dart';
import '../service_visits/service_visit_detail_screen.dart';
import 'widgets/amc_dashboard_widgets.dart';
import 'widgets/expiry_chart.dart';

class DashboardScreen extends StatefulWidget {
  final Function(int tabIndex) onTabSelected;

  const DashboardScreen({super.key, required this.onTabSelected});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _selectedPeriod = 'month'; // 'week', 'month', 'year'
  String _companySearchQuery = '';
  String _selectedYearFilter = 'All';
  String _selectedStatusFilter = 'All'; // 'All', 'Active', 'Expiring'

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isDesktop = Breakpoints.isDesktop(context);
    final isTablet = Breakpoints.isTablet(context);

    final contractProv = context.watch<ContractProvider>();
    final visitProv = context.watch<ServiceVisitProvider>();
    final customerProv = context.watch<CustomerProvider>();
    final settingsProv = context.watch<SettingsProvider>();

    final currency = settingsProv.settings.currencySymbol;
    final totalValue = contractProv.totalActiveRevenue;
    final activeContracts = contractProv.activeContractsCount;
    final expiringSoon = contractProv.expiringSoonCount;
    final expiredCount = contractProv.expiredCount;
    final todayVisits = visitProv.visitsScheduledToday;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            contractProv.loadContracts(),
            visitProv.loadVisits(),
            customerProv.loadCustomers(),
          ]);
        },
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 36 : (isTablet ? 24 : 16),
            vertical: 20,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isDesktop ? 1200 : 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Top Header (Matching Reference Image 1 & 3!)
                  _buildTopHeader(context, settingsProv, isDark),
                  const SizedBox(height: 18),

                  // Responsive Content Distribution:
                  // On Desktop: 2-Column Wide Grid (Left: Hero & Charts, Right: Donut, Health, Quick Actions & Visits)
                  // On Mobile: Clean vertical stack
                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left Column (Desktop)
                        Expanded(
                          flex: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildHeroContractValueCard(context, totalValue, currency, isDark),
                              const SizedBox(height: 16),
                              _buildSplitStatCards(context, activeContracts, expiringSoon, totalValue, currency, isDark),
                              const SizedBox(height: 16),
                              _buildCompanyPriceListSection(context, contractProv, customerProv, currency, isDark),
                              const SizedBox(height: 20),
                              QuickActionGrid(onNavigate: widget.onTabSelected),
                              const SizedBox(height: 20),
                              _buildRecentActivityStream(context, contractProv, visitProv, customerProv, isDark),
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        // Right Column (Desktop)
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ExpiryChart(
                                activeCount: activeContracts,
                                expiringSoonCount: expiringSoon,
                                expiredCount: expiredCount,
                                totalValue: totalValue,
                                currency: currency,
                              ),
                              const SizedBox(height: 16),
                              const HealthScoreCard(
                                score: 88,
                                statusText: 'Strong • On-Time Compliance',
                                subtitle: 'All scheduled maintenance visits on track',
                              ),
                              const SizedBox(height: 16),
                              if (expiringSoon > 0)
                                ActionRecommendationCard(
                                  title: '$expiringSoon contracts expiring soon',
                                  message: 'Send renewal notices to keep customer service active.',
                                  buttonText: 'Review',
                                  onAction: () => widget.onTabSelected(2),
                                )
                              else
                                ActionRecommendationCard(
                                  title: 'All AMC agreements healthy',
                                  message: 'No immediate expirations pending this week.',
                                  buttonText: 'Contracts',
                                  onAction: () => widget.onTabSelected(2),
                                ),
                              const SizedBox(height: 20),
                              _buildUpcomingVisitsSection(context, todayVisits, customerProv, isDark),
                            ],
                          ),
                        ),
                      ],
                    )
                  else ...[
                    // Mobile & Tablet Layout (Fluid Single-Column Stack)
                    _buildHeroContractValueCard(context, totalValue, currency, isDark),
                    const SizedBox(height: 14),
                    _buildSplitStatCards(context, activeContracts, expiringSoon, totalValue, currency, isDark),
                    const SizedBox(height: 16),
                    _buildCompanyPriceListSection(context, contractProv, customerProv, currency, isDark),
                    const SizedBox(height: 16),
                    ExpiryChart(
                      activeCount: activeContracts,
                      expiringSoonCount: expiringSoon,
                      expiredCount: expiredCount,
                      totalValue: totalValue,
                      currency: currency,
                    ),
                    const SizedBox(height: 14),
                    const HealthScoreCard(),
                    const SizedBox(height: 14),
                    if (expiringSoon > 0) ...[
                      ActionRecommendationCard(
                        title: '$expiringSoon contracts expiring soon',
                        message: 'Send renewal notices to keep customer service active.',
                        buttonText: 'Review',
                        onAction: () => widget.onTabSelected(2),
                      ),
                      const SizedBox(height: 14),
                    ],
                    QuickActionGrid(onNavigate: widget.onTabSelected),
                    const SizedBox(height: 20),
                    _buildUpcomingVisitsSection(context, todayVisits, customerProv, isDark),
                    const SizedBox(height: 20),
                    _buildRecentActivityStream(context, contractProv, visitProv, customerProv, isDark),
                    const SizedBox(height: 30),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Top App Bar Header with sync status, notification bell & user avatar
  Widget _buildTopHeader(BuildContext context, SettingsProvider settingsProv, bool isDark) {
    final businessTitle = settingsProv.settings.businessName.isNotEmpty
        ? settingsProv.settings.businessName
        : 'AmcVault';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              businessTitle,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(Icons.sync_rounded, size: 12, color: AppColors.statusActive),
                const SizedBox(width: 4),
                Text(
                  'Updated just now • Offline SQLite Active',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        Row(
          children: [
            // Notification Bell Button in squircle white container
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => widget.onTabSelected(4), // Open Reminders / Alerts
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : AppColors.lightCard,
                  shape: BoxShape.circle,
                  border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDark ? 0.2 : 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(Icons.notifications_none_rounded, size: 20),
              ),
            ),
            const SizedBox(width: 10),
            // User Avatar with status dot
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Color(0xFFE59438), Color(0xFFC77B26)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Center(
                    child: Text(
                      'A',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: AppColors.statusActive,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  // Hero Card: Total Active Contract Value, Stepped Curve, and Period Pills
  Widget _buildHeroContractValueCard(BuildContext context, double totalValue, String currency, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.25 : 0.03),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ACTIVE PORTFOLIO VALUE',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.6,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                Formatters.formatCurrency(totalValue, symbol: currency),
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.arrow_drop_up_rounded, size: 16, color: Color(0xFF10B981)),
                    Text(
                      '+9% active rate',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF10B981),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Stepped Line Chart with Amber Fill Gradient
          SteppedLineChartWidget(currentAmount: totalValue, currency: currency),
          const SizedBox(height: 16),

          // Period Switcher Pills (Week | Month [active black] | Year)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightBackground,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                _buildPeriodPill('Week', 'week', isDark),
                _buildPeriodPill('Month', 'month', isDark),
                _buildPeriodPill('Year', 'year', isDark),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodPill(String label, String key, bool isDark) {
    final isSelected = _selectedPeriod == key;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedPeriod = key),
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? Colors.white : AppColors.darkPill)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected
                    ? (isDark ? AppColors.darkPill : Colors.white)
                    : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Split In/Out Stat Cards (Active Contracts vs Expiring/Renewals)
  Widget _buildSplitStatCards(
    BuildContext context,
    int activeContracts,
    int expiringSoon,
    double totalValue,
    String currency,
    bool isDark,
  ) {
    return Row(
      children: [
        // Left Card: Active Contracts
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ACTIVE CONTRACTS',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$activeContracts Active',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 4,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.statusActive,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),

        // Right Card: Expiring Soon
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'EXPIRING SOON',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$expiringSoon Needs Attention',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: expiringSoon > 0 ? AppColors.statusExpiring : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 4,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Upcoming Visits Mini Cards (Matching Reference Image 3 Coming Up!)
  Widget _buildUpcomingVisitsSection(
    BuildContext context,
    List<ServiceVisit> todayVisits,
    CustomerProvider customerProv,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Coming Up Visits',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: -0.2),
            ),
            Text(
              '${todayVisits.length} Scheduled',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (todayVisits.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
            child: Center(
              child: Text(
                'No visits scheduled today. Use + to schedule maintenance.',
                style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
              ),
            ),
          )
        else
          ...todayVisits.map((v) {
            final customer = customerProv.customers.cast<Customer?>().firstWhere(
                  (c) => c?.id == v.customerId,
                  orElse: () => null,
                );

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.lightCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.build_circle_rounded, color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customer?.name ?? 'Client Site',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        Text(
                          'Tech: ${v.technicianName} • ${Formatters.formatDateTime(v.scheduledDate)}',
                          style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => ServiceVisitDetailScreen(visitId: v.id)),
                      );
                    },
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  // Recent Activity Stream (Matching Reference Image 2 & 3 Activity Stream!)
  Widget _buildRecentActivityStream(
    BuildContext context,
    ContractProvider contractProv,
    ServiceVisitProvider visitProv,
    CustomerProvider customerProv,
    bool isDark,
  ) {
    final contracts = contractProv.allContracts.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent AMC Activity',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: -0.2),
            ),
            TextButton(
              onPressed: () => widget.onTabSelected(2),
              child: const Text('See All', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (contracts.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
            child: Center(
              child: Text(
                'No recent contract activity registered yet.',
                style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
              ),
            ),
          )
        else
          ...contracts.map((c) {
            final customer = customerProv.customers.cast<Customer?>().firstWhere(
                  (cust) => cust?.id == c.customerId,
                  orElse: () => null,
                );
            final statusColor = Formatters.getContractStatusColor(c.computedStatus);

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.lightCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ContractDetailScreen(contractId: c.id)),
                  );
                },
                child: Row(
                  children: [
                    // Square Logo / Brand icon
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurface : const Color(0xFFF3EFE9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          c.title.isNotEmpty ? c.title[0].toUpperCase() : 'A',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.title,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${customer?.name ?? "Client"} • ${c.contractNumber}',
                            style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          Formatters.formatCurrency(c.contractValue, symbol: '₹'),
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            Formatters.formatStatusLabel(c.computedStatus),
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: statusColor),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildCompanyPriceListSection(
    BuildContext context,
    ContractProvider contractProv,
    CustomerProvider customerProv,
    String currency,
    bool isDark,
  ) {
    final all = contractProv.allContracts;
    final filtered = all.where((c) {
      final customer = customerProv.customers.cast<Customer?>().firstWhere(
            (cust) => cust?.id == c.customerId,
            orElse: () => null,
          );
      final compName = customer?.name ?? '';
      if (_companySearchQuery.isNotEmpty) {
        final q = _companySearchQuery.toLowerCase();
        if (!compName.toLowerCase().contains(q) &&
            !c.title.toLowerCase().contains(q) &&
            !c.contractNumber.toLowerCase().contains(q)) {
          return false;
        }
      }
      if (_selectedYearFilter != 'All') {
        final yr = int.tryParse(_selectedYearFilter);
        if (yr != null && (yr < c.startDate.year || yr > c.endDate.year)) {
          return false;
        }
      }
      if (_selectedStatusFilter == 'Active' && c.daysUntilExpiry <= 30) {
        return false;
      }
      if (_selectedStatusFilter == 'Expiring' && c.daysUntilExpiry > 30) {
        return false;
      }
      return true;
    }).toList();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Companies & AMC Price List',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                '${filtered.length} AMCs',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Search & Year/Status Filter Bar
          TextField(
            onChanged: (val) => setState(() => _companySearchQuery = val.trim()),
            decoration: InputDecoration(
              hintText: 'Search company name or AMC...',
              prefixIcon: const Icon(Icons.search_rounded, size: 18),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedYearFilter,
                  isDense: true,
                  decoration: InputDecoration(
                    labelText: 'Year',
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: ['All', '2024', '2025', '2026', '2027', '2028', '2029', '2030']
                      .map((y) => DropdownMenuItem(value: y, child: Text(y, style: const TextStyle(fontSize: 12))))
                      .toList(),
                  onChanged: (val) => setState(() => _selectedYearFilter = val ?? 'All'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedStatusFilter,
                  isDense: true,
                  decoration: InputDecoration(
                    labelText: 'Filter',
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: ['All', 'Active', 'Expiring']
                      .map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 12))))
                      .toList(),
                  onChanged: (val) => setState(() => _selectedStatusFilter = val ?? 'All'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (filtered.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'No matching AMC records found.',
                  style: TextStyle(fontSize: 12, color: AppColors.lightTextSecondary),
                ),
              ),
            )
          else
            ...filtered.map((c) {
              final customer = customerProv.customers.cast<Customer?>().firstWhere(
                    (cust) => cust?.id == c.customerId,
                    orElse: () => null,
                  );
              final isExpiring = c.daysUntilExpiry <= 30;
              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ContractDetailScreen(contractId: c.id)),
                  );
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isExpiring
                        ? AppColors.statusExpired.withValues(alpha: 0.08)
                        : (isDark ? AppColors.darkSurface : AppColors.lightBackground),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isExpiring
                          ? AppColors.statusExpired.withValues(alpha: 0.6)
                          : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              customer?.name ?? c.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: isExpiring ? AppColors.statusExpired : null,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${Formatters.formatDate(c.startDate)} → ${Formatters.formatDate(c.endDate)}',
                              style: TextStyle(
                                fontSize: 11,
                                color: isExpiring ? AppColors.statusExpired : AppColors.lightTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            Formatters.formatCurrency(c.contractValue, symbol: currency),
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                              color: isExpiring ? AppColors.statusExpired : null,
                            ),
                          ),
                          if (isExpiring)
                            Text(
                              c.daysUntilExpiry < 0 ? 'EXPIRED' : '${c.daysUntilExpiry}d left',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.statusExpired,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
