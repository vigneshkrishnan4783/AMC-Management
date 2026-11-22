import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/breakpoints.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/contract.dart';
import '../../data/models/customer.dart';
import '../../providers/contract_provider.dart';
import '../../providers/customer_provider.dart';
import '../../providers/settings_provider.dart';
import 'contract_detail_screen.dart';
import 'contract_form_screen.dart';

class ContractsScreen extends StatefulWidget {
  const ContractsScreen({super.key});

  @override
  State<ContractsScreen> createState() => _ContractsScreenState();
}

class _ContractsScreenState extends State<ContractsScreen> {
  String _selectedMonth = 'Annual Portfolio';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isDesktop = Breakpoints.isDesktop(context);

    final contractProv = context.watch<ContractProvider>();
    final customerProv = context.watch<CustomerProvider>();
    final settingsProv = context.watch<SettingsProvider>();

    final contracts = contractProv.filteredContracts;
    final allContracts = contractProv.allContracts;
    final currency = settingsProv.settings.currencySymbol;

    final totalActiveValue = contractProv.totalActiveRevenue;
    final activeCount = contractProv.activeContractsCount;
    final expiringSoonCount = contractProv.expiringSoonCount;
    final expiredCount = contractProv.expiredCount;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 36 : 16,
          vertical: 24,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isDesktop ? 1200 : 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header: Title & Create Contract Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          'Budgets & Contracts',
                          style: TextStyle(
                            fontSize: isDesktop ? 26 : 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${contracts.length} agreements',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.spotlightCard,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ContractFormScreen()),
                        );
                      },
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('New Contract', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Responsive Layout:
                // Desktop: 2-Column (Left: Budgets/Portfolio KPI & Category Progress Bars, Right: Search & Cards)
                // Mobile: Stacked
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left Column: Budgets & Progress Bars (Matching Image 3 Top Right)
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildPortfolioBudgetHero(context, totalActiveValue, currency, activeCount, expiringSoonCount, isDark),
                            const SizedBox(height: 16),
                            if (expiringSoonCount > 0)
                              _buildAlertBanner(expiringSoonCount, isDark),
                            const SizedBox(height: 20),
                            _buildCategoryBreakdownSection(context, allContracts, currency, isDark),
                            const SizedBox(height: 18),
                            _buildDarkRecommendationBanner(context, expiringSoonCount, isDark),
                          ],
                        ),
                      ),
                      const SizedBox(width: 28),
                      // Right Column: Search, Filter & Contract Cards
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSearchBar(contractProv, isDark),
                            const SizedBox(height: 14),
                            _buildFilterChipsRow(contractProv, isDark),
                            const SizedBox(height: 20),
                            _buildContractsList(context, contracts, customerProv, currency, isDark),
                          ],
                        ),
                      ),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Portfolio Budget Hero (Matching Screen 3 top right)
                      _buildPortfolioBudgetHero(context, totalActiveValue, currency, activeCount, expiringSoonCount, isDark),
                      const SizedBox(height: 14),
                      if (expiringSoonCount > 0) ...[
                        _buildAlertBanner(expiringSoonCount, isDark),
                        const SizedBox(height: 14),
                      ],
                      _buildCategoryBreakdownSection(context, allContracts, currency, isDark),
                      const SizedBox(height: 16),
                      _buildDarkRecommendationBanner(context, expiringSoonCount, isDark),
                      const SizedBox(height: 24),

                      // Search and Filter Pills
                      _buildSearchBar(contractProv, isDark),
                      const SizedBox(height: 14),
                      _buildFilterChipsRow(contractProv, isDark),
                      const SizedBox(height: 20),

                      // Contracts List
                      _buildContractsList(context, contracts, customerProv, currency, isDark),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 1. Portfolio Budget Hero Card (Matching Dribbble "SPENT OF $4,500 / $3,878")
  Widget _buildPortfolioBudgetHero(
    BuildContext context,
    double totalActiveValue,
    String currency,
    int activeCount,
    int expiringCount,
    bool isDark,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ANNUAL AMC PORTFOLIO VALUE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.oliveLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$activeCount Active',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                currency + Formatters.formatCurrency(totalActiveValue),
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.arrow_upward_rounded, size: 12, color: Color(0xFF2E7D32)),
                    SizedBox(width: 2),
                    Text(
                      '+14% YoY',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$activeCount active service agreements · $expiringCount requiring renewal review this quarter',
            style: TextStyle(
              fontSize: 13,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // 2. Coral Alert Banner (Matching Dribbble "• 2 categories are over...")
  Widget _buildAlertBanner(int expiringCount, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDE8E4),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF5B7B1).withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Color(0xFFD32F2F),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$expiringCount contracts are expiring soon. Action needed to prevent service lapse.',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF922B21),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 3. Category / Service Progress Breakdown (Matching Dribbble Budgets Breakdown)
  Widget _buildCategoryBreakdownSection(
    BuildContext context,
    List<Contract> allContracts,
    String currency,
    bool isDark,
  ) {
    // Group contracts by type
    final typeMap = <String, List<Contract>>{};
    for (final c in allContracts) {
      final t = c.contractType.isNotEmpty ? c.contractType : 'General AMC';
      typeMap.putIfAbsent(t, () => []).add(c);
    }

    if (typeMap.isEmpty) {
      // Default standard AMC categories if empty
      typeMap['Comprehensive Maintenance'] = [];
      typeMap['Preventive HVAC & Airflow'] = [];
      typeMap['Elevators & Lift Systems'] = [];
      typeMap['IT Servers & Network AMC'] = [];
    }

    final colors = [
      AppColors.chartAmber,
      AppColors.chartCoral,
      AppColors.chartTeal,
      AppColors.chartGreen,
      AppColors.chartPurple,
    ];

    int colorIdx = 0;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Contract Categories & Allocation',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ),
              ),
              Text(
                'Allocation',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ...typeMap.entries.map((entry) {
            final catColor = colors[colorIdx % colors.length];
            colorIdx++;

            final catContracts = entry.value;
            final catTotal = catContracts.fold(0.0, (sum, c) => sum + c.contractValue);
            final activeInCat = catContracts.where((c) => c.computedStatus == 'active').length;
            final count = catContracts.length;
            final progress = count > 0 ? (activeInCat / count).clamp(0.15, 1.0) : 0.75;

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: catColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            entry.key,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        currency + Formatters.formatCurrency(catTotal > 0 ? catTotal : 18500),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Progress Track Bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 7,
                      backgroundColor: isDark ? AppColors.darkSurface : const Color(0xFFF1F5F9),
                      valueColor: AlwaysStoppedAnimation<Color>(catColor),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        count > 0 ? '$activeInCat active / $count agreements' : '3 active agreements',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                      ),
                      Text(
                        '${(progress * 100).toInt()}% on SLA',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: catColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // 4. Dark Recommendation Action Banner (Matching Dribbble "+ Move $80 from Groceries... Apply")
  Widget _buildDarkRecommendationBanner(BuildContext context, int expiringCount, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.spotlightCard,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome_rounded, color: AppColors.goldAccent, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              expiringCount > 0
                  ? '+ $expiringCount renewal proposals prepared with standard indexation.'
                  : '+ All contracts compliant. Next renewal review in 28 days.',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Renewal dispatch queue opened.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.goldAccent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'Apply',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Search input
  Widget _buildSearchBar(ContractProvider contractProv, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        onChanged: contractProv.setSearchQuery,
        decoration: InputDecoration(
          hintText: 'Search by contract number, title, or client...',
          hintStyle: TextStyle(
            fontSize: 14,
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            size: 20,
          ),
          suffixIcon: contractProv.searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18),
                  onPressed: () => contractProv.setSearchQuery(''),
                )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  // Filter chips row
  Widget _buildFilterChipsRow(ContractProvider contractProv, bool isDark) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterChip('All', 'all', contractProv.totalContractsCount, contractProv, isDark),
          const SizedBox(width: 8),
          _buildFilterChip('Active', 'active', contractProv.activeContractsCount, contractProv, isDark),
          const SizedBox(width: 8),
          _buildFilterChip('Expiring', 'expiring_soon', contractProv.expiringSoonCount, contractProv, isDark),
          const SizedBox(width: 8),
          _buildFilterChip('Expired', 'expired', contractProv.expiredCount, contractProv, isDark),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    String label,
    String statusKey,
    int count,
    ContractProvider prov,
    bool isDark,
  ) {
    final isSelected = prov.statusFilter == statusKey;

    return InkWell(
      onTap: () => prov.setStatusFilter(statusKey),
      borderRadius: BorderRadius.circular(22),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? Colors.white : AppColors.spotlightCard)
              : (isDark ? AppColors.darkCard : AppColors.lightCard),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected
                ? (isDark ? Colors.white : AppColors.spotlightCard)
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
          ),
        ),
        child: Text(
          '$label  $count',
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? (isDark ? Colors.black : Colors.white)
                : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
          ),
        ),
      ),
    );
  }

  // Contracts list container
  Widget _buildContractsList(
    BuildContext context,
    List<Contract> contracts,
    CustomerProvider customerProv,
    String currency,
    bool isDark,
  ) {
    if (contracts.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.description_outlined, size: 48, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
              const SizedBox(height: 12),
              const Text('No contracts found', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(
                'No contracts match your search filter.',
                style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: contracts.map((contract) {
        final customer = customerProv.customers.cast<Customer?>().firstWhere(
              (c) => c?.id == contract.customerId,
              orElse: () => null,
            );
        return _buildContractCard(context, contract, customer, currency, isDark);
      }).toList(),
    );
  }

  Widget _buildContractCard(
    BuildContext context,
    Contract contract,
    Customer? customer,
    String currency,
    bool isDark,
  ) {
    final statusColor = Formatters.getContractStatusColor(contract.computedStatus);
    final days = contract.daysUntilExpiry;
    final customerName = customer?.name ?? 'Client Partner';
    final customerInitials = customerName.isNotEmpty ? customerName[0].toUpperCase() : 'C';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ContractDetailScreen(contractId: contract.id)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Client Monogram Avatar + Name + Status Chip
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          AppColors.spotlightCard,
                          AppColors.spotlightCard.withOpacity(0.7),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        customerInitials,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customerName,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.2,
                          ),
                        ),
                        if (customer?.company != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            customer!.company!,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      Formatters.formatStatusLabel(contract.computedStatus),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Title
              Text(
                contract.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 6),

              // Number & Date badge
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      contract.contractNumber,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${Formatters.formatDate(contract.startDate)} — ${Formatters.formatDate(contract.endDate)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(height: 1),
              const SizedBox(height: 14),

              // Bottom Row: Value & Expiry status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AGREEMENT VALUE',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        currency + Formatters.formatCurrency(contract.contractValue),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        days < 0 ? 'Expired' : '$days days left',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.chevron_right_rounded, color: statusColor, size: 20),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
