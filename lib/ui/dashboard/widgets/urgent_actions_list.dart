import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/contract.dart';
import '../../../data/models/customer.dart';
import '../../../data/models/service_visit.dart';
import '../../../providers/contract_provider.dart';
import '../../../providers/customer_provider.dart';
import '../../../providers/service_visit_provider.dart';
import '../../contracts/contract_detail_screen.dart';
import '../../service_visits/service_visit_detail_screen.dart';

class UrgentActionsList extends StatelessWidget {
  final VoidCallback onNavigateToContracts;
  final VoidCallback onNavigateToVisits;

  const UrgentActionsList({
    super.key,
    required this.onNavigateToContracts,
    required this.onNavigateToVisits,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final contractProv = context.watch<ContractProvider>();
    final visitProv = context.watch<ServiceVisitProvider>();
    final customerProv = context.watch<CustomerProvider>();

    final urgentContracts = contractProv.allContracts
        .where((c) => c.computedStatus == 'expiring_soon' || c.computedStatus == 'expired')
        .toList();

    final todayVisits = visitProv.visitsScheduledToday;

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
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.statusExpiring.withOpacity(0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.bolt_rounded, color: AppColors.statusExpiring, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Action Required',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.2,
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${urgentContracts.length + todayVisits.length} Pending',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          if (urgentContracts.isEmpty && todayVisits.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.oliveLight,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check_circle_outline_rounded, color: AppColors.primary, size: 32),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'All up to date!',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'No contracts expiring soon or visits pending today.',
                      style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            if (todayVisits.isNotEmpty) ...[
              Text(
                'SCHEDULED VISITS TODAY',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary, letterSpacing: 0.6),
              ),
              const SizedBox(height: 10),
              ...todayVisits.map((v) => _buildVisitItem(context, v, customerProv, isDark)),
              const SizedBox(height: 14),
            ],
            if (urgentContracts.isNotEmpty) ...[
              Text(
                'EXPIRING & EXPIRED AGREEMENTS',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.statusExpired, letterSpacing: 0.6),
              ),
              const SizedBox(height: 10),
              ...urgentContracts.map((c) => _buildContractItem(context, c, customerProv, isDark)),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildVisitItem(BuildContext context, ServiceVisit v, CustomerProvider customerProv, bool isDark) {
    final customer = customerProv.customers.cast<Customer?>().firstWhere(
          (c) => c?.id == v.customerId,
          orElse: () => null,
        );

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.build_rounded, color: AppColors.primary, size: 18),
        ),
        title: Text(
          customer?.name ?? 'Client Visit',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        subtitle: Text(
          'Tech: ${v.technicianName} • ${Formatters.formatDateTime(v.scheduledDate)}',
          style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 13),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ServiceVisitDetailScreen(visitId: v.id)),
          );
        },
      ),
    );
  }

  Widget _buildContractItem(BuildContext context, Contract c, CustomerProvider customerProv, bool isDark) {
    final customer = customerProv.customers.cast<Customer?>().firstWhere(
          (cust) => cust?.id == c.customerId,
          orElse: () => null,
        );
    final isExpired = c.computedStatus == 'expired';
    final days = c.daysUntilExpiry;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: (isExpired ? AppColors.statusExpired : AppColors.statusExpiring).withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(
            isExpired ? Icons.cancel_outlined : Icons.timer_outlined,
            color: isExpired ? AppColors.statusExpired : AppColors.statusExpiring,
            size: 18,
          ),
        ),
        title: Text(
          c.title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${customer?.name ?? "Client"} • ${days < 0 ? "Expired ${-days}d ago" : "$days days left"}',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: isExpired ? AppColors.statusExpired : AppColors.statusExpiring,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 13),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ContractDetailScreen(contractId: c.id)),
          );
        },
      ),
    );
  }
}
