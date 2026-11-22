import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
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
import 'service_visit_detail_screen.dart';
import 'service_visit_form_screen.dart';

class ServiceVisitsScreen extends StatelessWidget {
  const ServiceVisitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isDesktop = Breakpoints.isDesktop(context);

    final visitProv = context.watch<ServiceVisitProvider>();
    final customerProv = context.watch<CustomerProvider>();
    final contractProv = context.watch<ContractProvider>();
    final settingsProv = context.watch<SettingsProvider>();

    final visits = visitProv.filteredVisits;
    final allVisits = visitProv.allVisits;

    // Grouping for chronological timeline matching Reference Screen 2 & 4 (Activity)
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    final todayVisits = <ServiceVisit>[];
    final yesterdayVisits = <ServiceVisit>[];
    final upcomingVisits = <ServiceVisit>[];
    final previousVisits = <ServiceVisit>[];

    for (final v in visits) {
      final date = v.visitDate ?? v.scheduledDate;
      final dateOnly = DateTime(date.year, date.month, date.day);

      if (dateOnly == today) {
        todayVisits.add(v);
      } else if (dateOnly == yesterday) {
        yesterdayVisits.add(v);
      } else if (dateOnly.isAfter(today)) {
        upcomingVisits.add(v);
      } else {
        previousVisits.add(v);
      }
    }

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
                // Top Bar: Title "Activity" with count e.g. "9 of 9" + Schedule Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          'Activity',
                          style: TextStyle(
                            fontSize: isDesktop ? 26 : 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${visits.length} of ${allVisits.length}',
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
                          MaterialPageRoute(builder: (_) => const ServiceVisitFormScreen()),
                        );
                      },
                      icon: const Icon(Icons.add_task_rounded, size: 17),
                      label: const Text(
                        'Schedule Visit',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Search Bar (Rounded squircle input matching Sikka design)
                Container(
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
                    onChanged: visitProv.setSearchQuery,
                    decoration: InputDecoration(
                      hintText: 'Search contracts, visits, clients, notes...',
                      hintStyle: TextStyle(
                        fontSize: 14,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        size: 20,
                      ),
                      suffixIcon: visitProv.searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              onPressed: () => visitProv.setSearchQuery(''),
                            )
                          : null,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Filter Pills (Matching Sikka category pill buttons)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterPill('All', 'all', allVisits.length, visitProv, isDark),
                      const SizedBox(width: 8),
                      _buildFilterPill('Scheduled', 'scheduled', visitProv.scheduledVisits.length, visitProv, isDark),
                      const SizedBox(width: 8),
                      _buildFilterPill('In Progress', 'in_progress', visitProv.inProgressVisits.length, visitProv, isDark),
                      const SizedBox(width: 8),
                      _buildFilterPill('Completed', 'completed', visitProv.completedVisits.length, visitProv, isDark),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Desktop / Mobile Responsive Layout
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left Column: Chronological Activity Timeline
                      Expanded(
                        flex: 7,
                        child: _buildTimelineContent(
                          context,
                          todayVisits,
                          yesterdayVisits,
                          upcomingVisits,
                          previousVisits,
                          visits.isEmpty,
                          customerProv,
                          contractProv,
                          isDark,
                        ),
                      ),
                      const SizedBox(width: 28),
                      // Right Column: Summary & Quick Insights Panel
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTodayOverviewCard(context, todayVisits, customerProv, isDark),
                            const SizedBox(height: 18),
                            _buildTechnicianWorkloadCard(context, allVisits, isDark),
                          ],
                        ),
                      ),
                    ],
                  )
                else
                  _buildTimelineContent(
                    context,
                    todayVisits,
                    yesterdayVisits,
                    upcomingVisits,
                    previousVisits,
                    visits.isEmpty,
                    customerProv,
                    contractProv,
                    isDark,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterPill(
    String label,
    String statusKey,
    int count,
    ServiceVisitProvider prov,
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

  Widget _buildTimelineContent(
    BuildContext context,
    List<ServiceVisit> todayVisits,
    List<ServiceVisit> yesterdayVisits,
    List<ServiceVisit> upcomingVisits,
    List<ServiceVisit> previousVisits,
    bool isEmpty,
    CustomerProvider customerProv,
    ContractProvider contractProv,
    bool isDark,
  ) {
    if (isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
        child: Column(
          children: [
            Icon(Icons.build_circle_outlined, size: 48, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
            const SizedBox(height: 12),
            const Text('No service activities found', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(
              'No service visits match your current search or filter criteria.',
              style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (todayVisits.isNotEmpty) ...[
          _buildGroupHeader('TODAY', '${todayVisits.length} visits', isDark),
          _buildGroupContainer(todayVisits, customerProv, contractProv, isDark),
          const SizedBox(height: 20),
        ],
        if (upcomingVisits.isNotEmpty) ...[
          _buildGroupHeader('UPCOMING SCHEDULE', '${upcomingVisits.length} upcoming', isDark),
          _buildGroupContainer(upcomingVisits, customerProv, contractProv, isDark),
          const SizedBox(height: 20),
        ],
        if (yesterdayVisits.isNotEmpty) ...[
          _buildGroupHeader('YESTERDAY', '${yesterdayVisits.length} completed', isDark),
          _buildGroupContainer(yesterdayVisits, customerProv, contractProv, isDark),
          const SizedBox(height: 20),
        ],
        if (previousVisits.isNotEmpty) ...[
          _buildGroupHeader('PREVIOUS', '${previousVisits.length} records', isDark),
          _buildGroupContainer(previousVisits, customerProv, contractProv, isDark),
        ],
      ],
    );
  }

  Widget _buildGroupHeader(String title, String rightSubtitle, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, right: 4, bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
          Text(
            rightSubtitle,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupContainer(
    List<ServiceVisit> visits,
    CustomerProvider customerProv,
    ContractProvider contractProv,
    bool isDark,
  ) {
    return Container(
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
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: visits.length,
        separatorBuilder: (_, __) => Divider(
          height: 1,
          thickness: 1,
          color: isDark ? AppColors.darkBorder.withOpacity(0.4) : AppColors.lightBorder.withOpacity(0.5),
        ),
        itemBuilder: (context, index) {
          final visit = visits[index];
          final customer = customerProv.customers.cast<Customer?>().firstWhere(
                (c) => c?.id == visit.customerId,
                orElse: () => null,
              );
          final contract = contractProv.allContracts.cast<Contract?>().firstWhere(
                (c) => c?.id == visit.contractId,
                orElse: () => null,
              );

          return _buildActivityItemRow(context, visit, customer, contract, index, isDark);
        },
      ),
    );
  }

  // Activity row matching Sikka Activity list item
  Widget _buildActivityItemRow(
    BuildContext context,
    ServiceVisit visit,
    Customer? customer,
    Contract? contract,
    int index,
    bool isDark,
  ) {
    final visitColor = Formatters.getVisitStatusColor(visit.status);
    final clientName = customer?.name ?? 'Client Account';
    final serviceNotes = visit.workDoneNotes?.isNotEmpty == true
        ? visit.workDoneNotes!
        : (contract?.title ?? 'Regular Preventive Maintenance');

    // Category / icon selection based on index or notes
    final iconData = _getServiceIcon(index, serviceNotes);
    final iconBgColor = _getServiceBgColor(index);

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ServiceVisitDetailScreen(visitId: visit.id)),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            // Rounded Squircle Brand/Service Icon
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Icon(iconData, color: Colors.white, size: 22),
              ),
            ),
            const SizedBox(width: 14),

            // Middle Column: Title + Subtitle with Pill Tag
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    clientName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          serviceNotes,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Small grey pill tag (like "REPEATS" or "HVAC")
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurface : const Color(0xFFECEFF1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _getServiceTag(visit.status),
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Right-aligned status / completion badge
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: visitColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    visit.status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: visitColor,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  Formatters.formatDate(visit.visitDate ?? visit.scheduledDate),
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
      ),
    );
  }

  // Right column widgets for Desktop
  Widget _buildTodayOverviewCard(
    BuildContext context,
    List<ServiceVisit> todayVisits,
    CustomerProvider customerProv,
    bool isDark,
  ) {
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
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Today's Deployments",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.oliveLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${todayVisits.length} Scheduled',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (todayVisits.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'No service visits scheduled for today.\nTechnicians available for emergency dispatch.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ),
            )
          else
            ...todayVisits.map((v) {
              final c = customerProv.customers.cast<Customer?>().firstWhere(
                    (cust) => cust?.id == v.customerId,
                    orElse: () => null,
                  );
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_outline, size: 16, color: AppColors.statusActive),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${c?.name ?? "Client"} (${v.technicianName})',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildTechnicianWorkloadCard(
    BuildContext context,
    List<ServiceVisit> allVisits,
    bool isDark,
  ) {
    // Unique technicians
    final techMap = <String, int>{};
    for (final v in allVisits) {
      if (v.technicianName.isNotEmpty) {
        techMap[v.technicianName] = (techMap[v.technicianName] ?? 0) + 1;
      }
    }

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
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Field Technicians Workload',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          if (techMap.isEmpty)
            Text(
              'No field assignments recorded yet.',
              style: TextStyle(
                fontSize: 13,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            )
          else
            ...techMap.entries.take(5).map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.goldAccent.withOpacity(0.18),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          entry.key.isNotEmpty ? entry.key[0].toUpperCase() : 'T',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.goldAccent),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        entry.key,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      '${entry.value} visits',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  IconData _getServiceIcon(int index, String notes) {
    final lower = notes.toLowerCase();
    if (lower.contains('ac') || lower.contains('cool') || lower.contains('hvac')) {
      return Icons.ac_unit_rounded;
    } else if (lower.contains('lift') || lower.contains('elevator')) {
      return Icons.elevator_rounded;
    } else if (lower.contains('electric') || lower.contains('power') || lower.contains('generator')) {
      return Icons.bolt_rounded;
    } else if (lower.contains('fire') || lower.contains('safety')) {
      return Icons.local_fire_department_rounded;
    } else if (lower.contains('it') || lower.contains('server') || lower.contains('network')) {
      return Icons.dns_rounded;
    }
    // Fallback rotation
    final icons = [
      Icons.build_rounded,
      Icons.precision_manufacturing_rounded,
      Icons.water_drop_rounded,
      Icons.shield_rounded,
      Icons.speed_rounded,
    ];
    return icons[index % icons.length];
  }

  Color _getServiceBgColor(int index) {
    const colors = [
      Color(0xFF2E7D32), // Forest Green
      Color(0xFF00897B), // Teal
      Color(0xFFE59438), // Golden Amber
      Color(0xFF3F51B5), // Indigo
      Color(0xFFD84315), // Deep Orange
      Color(0xFF5E35B1), // Purple
    ];
    return colors[index % colors.length];
  }

  String _getServiceTag(String status) {
    switch (status) {
      case 'completed':
        return 'DONE';
      case 'in_progress':
        return 'ACTIVE';
      default:
        return 'RECURRING';
    }
  }
}
