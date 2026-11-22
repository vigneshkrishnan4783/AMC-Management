import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/breakpoints.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/contract.dart';
import '../../data/models/customer.dart';
import '../../data/models/equipment.dart';
import '../../data/models/service_visit.dart';
import '../../data/services/pdf_service.dart';
import '../../providers/contract_provider.dart';
import '../../providers/customer_provider.dart';
import '../../providers/document_provider.dart';
import '../../providers/service_visit_provider.dart';
import '../../providers/settings_provider.dart';
import '../customers/customer_detail_screen.dart';
import '../documents/pdf_viewer_screen.dart';
import '../equipment/equipment_form_dialog.dart';
import '../reminders/reminder_email_preview_dialog.dart';
import '../service_visits/service_visit_detail_screen.dart';
import '../service_visits/service_visit_form_screen.dart';
import 'contract_form_screen.dart';

class ContractDetailScreen extends StatefulWidget {
  final String contractId;

  const ContractDetailScreen({super.key, required this.contractId});

  @override
  State<ContractDetailScreen> createState() => _ContractDetailScreenState();
}

class _ContractDetailScreenState extends State<ContractDetailScreen> {
  List<Equipment> _equipment = [];
  bool _isLoadingEquipment = true;

  @override
  void initState() {
    super.initState();
    _loadEquipment();
  }

  Future<void> _loadEquipment() async {
    setState(() => _isLoadingEquipment = true);
    final contractProv = context.read<ContractProvider>();
    final eq = await contractProv.getEquipmentForContract(widget.contractId);
    if (mounted) {
      setState(() {
        _equipment = eq;
        _isLoadingEquipment = false;
      });
    }
  }

  void _viewPdf(Contract contract, Customer customer) {
    final settings = context.read<SettingsProvider>().settings;
    final docProv = context.read<DocumentProvider>();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PdfViewerScreen(
          title: 'AMC Agreement - ${contract.contractNumber}',
          filename: '${contract.contractNumber}_Agreement.pdf',
          pdfBytesBuilder: () async {
            final bytes = await PdfService.generateContractPdf(
              contract: contract,
              customer: customer,
              equipmentList: _equipment,
              settings: settings,
            );
            await docProv.generateAndSaveContractPdf(
              contract: contract,
              customer: customer,
              equipmentList: _equipment,
              settings: settings,
            );
            return bytes;
          },
        ),
      ),
    );
  }

  Future<void> _downloadPdf(Contract contract, Customer customer) async {
    final docProv = context.read<DocumentProvider>();
    final settingsProv = context.read<SettingsProvider>();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Generating PDF agreement...')),
    );

    try {
      final bytes = await PdfService.generateContractPdf(
        contract: contract,
        customer: customer,
        equipmentList: _equipment,
        settings: settingsProv.settings,
      );

      await docProv.generateAndSaveContractPdf(
        contract: contract,
        customer: customer,
        equipmentList: _equipment,
        settings: settingsProv.settings,
      );

      final filename = '${contract.contractNumber}_Agreement.pdf';
      await Printing.sharePdf(bytes: bytes, filename: filename);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Agreement PDF saved: $filename'),
            backgroundColor: AppColors.statusActive,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error generating PDF: $e'), backgroundColor: AppColors.statusExpired),
        );
      }
    }
  }

  Future<void> _generateDocx(Contract contract, Customer customer) async {
    final docProv = context.read<DocumentProvider>();
    final settingsProv = context.read<SettingsProvider>();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Exporting editable Word (.docx) document...')),
    );

    try {
      final docRecord = await docProv.generateAndSaveContractDocx(
        contract: contract,
        customer: customer,
        equipmentList: _equipment,
        settings: settingsProv.settings,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Word copy (.docx) saved: ${docRecord.filePath}'),
            backgroundColor: AppColors.statusActive,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error exporting Word document: $e'), backgroundColor: AppColors.statusExpired),
        );
      }
    }
  }

  void _openEmailReminderDialog(Contract contract, Customer customer) {
    final settings = context.read<SettingsProvider>().settings;
    showDialog(
      context: context,
      builder: (_) => ReminderEmailPreviewDialog(
        contract: contract,
        customer: customer,
        equipmentList: _equipment,
        settings: settings,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isDesktop = Breakpoints.isDesktop(context);

    final contractProv = context.watch<ContractProvider>();
    final customerProv = context.watch<CustomerProvider>();
    final visitProv = context.watch<ServiceVisitProvider>();
    final settingsProv = context.watch<SettingsProvider>();

    final contract = contractProv.allContracts.cast<Contract?>().firstWhere(
          (c) => c?.id == widget.contractId,
          orElse: () => null,
        );

    if (contract == null) {
      return Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
        appBar: AppBar(title: const Text('Contract Agreement')),
        body: const Center(child: Text('Contract agreement not found.')),
      );
    }

    final customer = customerProv.customers.cast<Customer?>().firstWhere(
          (c) => c?.id == contract.customerId,
          orElse: () => null,
        );

    final visits = visitProv.allVisits.where((v) => v.contractId == contract.id).toList();
    final statusColor = Formatters.getContractStatusColor(contract.computedStatus);
    final currency = settingsProv.settings.currencySymbol;
    final days = contract.daysUntilExpiry;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Center(
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
              ),
            ),
          ),
        ),
        title: Column(
          children: [
            Text(
              contract.contractNumber,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, letterSpacing: -0.2),
            ),
            const SizedBox(height: 2),
            Text(
              days < 0
                  ? 'Expired'
                  : '${Formatters.formatStatusLabel(contract.computedStatus)} • $days days left',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: statusColor,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: PopupMenuButton<String>(
                offset: const Offset(0, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                color: isDark ? AppColors.darkCard : AppColors.lightSurface,
                icon: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                  ),
                  child: const Icon(Icons.more_horiz_rounded, size: 20),
                ),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18),
                        SizedBox(width: 10),
                        Text('Edit Contract'),
                      ],
                    ),
                  ),
                  if (customer != null) ...[
                    const PopupMenuItem(
                      value: 'pdf',
                      child: Row(
                        children: [
                          Icon(Icons.picture_as_pdf_outlined, size: 18),
                          SizedBox(width: 10),
                          Text('View PDF Document'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'docx',
                      child: Row(
                        children: [
                          Icon(Icons.article_outlined, size: 18),
                          SizedBox(width: 10),
                          Text('Export Word (.docx)'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'email',
                      child: Row(
                        children: [
                          Icon(Icons.outgoing_mail, size: 18),
                          SizedBox(width: 10),
                          Text('Send Renewal Notice'),
                        ],
                      ),
                    ),
                  ],
                  const PopupMenuDivider(),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, size: 18, color: AppColors.statusExpired),
                        SizedBox(width: 10),
                        Text('Delete Agreement', style: TextStyle(color: AppColors.statusExpired)),
                      ],
                    ),
                  ),
                ],
                onSelected: (val) async {
                  if (val == 'edit') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ContractFormScreen(contract: contract)),
                    );
                  } else if (val == 'pdf' && customer != null) {
                    _viewPdf(contract, customer);
                  } else if (val == 'docx' && customer != null) {
                    _generateDocx(contract, customer);
                  } else if (val == 'email' && customer != null) {
                    _openEmailReminderDialog(contract, customer);
                  } else if (val == 'delete') {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        title: const Text('Delete Contract?'),
                        content: Text('Are you sure you want to delete ${contract.contractNumber}?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                          FilledButton(
                            style: FilledButton.styleFrom(backgroundColor: AppColors.statusExpired),
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true && mounted) {
                      await contractProv.deleteContract(contract.id);
                      if (mounted) Navigator.pop(context);
                    }
                  }
                },
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 36 : 16,
          vertical: 20,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isDesktop ? 1160 : 640),
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Desktop Left Column: Client profile, Contract details & Export buttons
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildCustomerProfileCard(context, customer, isDark),
                            const SizedBox(height: 18),
                            _buildSectionHeader('Contract Details', isDark),
                            _buildMainContractCard(context, contract, currency, statusColor, isDark),
                            const SizedBox(height: 24),
                            _buildExportActionButtons(context, contract, customer, isDark),
                          ],
                        ),
                      ),
                      const SizedBox(width: 32),
                      // Desktop Right Column: Milestones & Covered Equipment
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildMilestonesHeader(context, contract, visits, isDark),
                            const SizedBox(height: 10),
                            _buildMilestonesList(context, contract, visits, isDark),
                            const SizedBox(height: 24),
                            _buildEquipmentHeader(context, contract, isDark),
                            const SizedBox(height: 10),
                            _buildEquipmentList(context, contract, isDark),
                          ],
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Client Profile Card (Matching Screen 3 top card)
                      _buildCustomerProfileCard(context, customer, isDark),
                      const SizedBox(height: 18),

                      // 2. Main Contract Details Card (Matching Screen 3 middle card)
                      _buildSectionHeader('Contract Details', isDark),
                      _buildMainContractCard(context, contract, currency, statusColor, isDark),
                      const SizedBox(height: 24),

                      // 3. Milestones & Service Visits Section
                      _buildMilestonesHeader(context, contract, visits, isDark),
                      const SizedBox(height: 10),
                      _buildMilestonesList(context, contract, visits, isDark),
                      const SizedBox(height: 24),

                      // 4. Covered Equipment Section
                      _buildEquipmentHeader(context, contract, isDark),
                      const SizedBox(height: 10),
                      _buildEquipmentList(context, contract, isDark),
                      const SizedBox(height: 32),

                      // 5. Action Buttons (PDF, Word, Renewal)
                      _buildExportActionButtons(context, contract, customer, isDark),
                      const SizedBox(height: 32),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
        ),
      ),
    );
  }

  // 1. Customer Profile Card matching Reference Screen 3
  Widget _buildCustomerProfileCard(BuildContext context, Customer? customer, bool isDark) {
    final name = customer?.name ?? 'Client Account';
    final handle = customer != null ? Formatters.maskPhoneNumber(customer.phone) : '';
    final company = customer?.company ?? 'Corporate Customer';
    final initials = name.isNotEmpty ? name[0].toUpperCase() : 'C';

    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: customer != null
          ? () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => CustomerDetailScreen(customerId: customer.id)),
              );
            }
          : null,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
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
                  initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.2,
                        ),
                      ),
                      if (handle.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Text(
                          handle,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    company,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  // 2. Middle Contract Details Card matching Reference Screen 3
  Widget _buildMainContractCard(
    BuildContext context,
    Contract contract,
    String currency,
    Color statusColor,
    bool isDark,
  ) {
    final title = contract.title;
    final desc = contract.termsAndConditions?.isNotEmpty == true
        ? contract.termsAndConditions!
        : 'Comprehensive Annual Maintenance Contract with scheduled preventive inspections, emergency breakdown support, and parts coverage.';

    final durationStr =
        '${Formatters.formatDate(contract.startDate)} to ${Formatters.formatDate(contract.endDate)}';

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
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            desc,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 18),
          const Divider(height: 1),
          const SizedBox(height: 16),
          _buildSpecRow('Type', contract.contractType.isNotEmpty ? contract.contractType : 'Comprehensive AMC', isDark),
          _buildSpecRow('Budget', Formatters.formatCurrency(contract.contractValue, symbol: currency), isDark),
          _buildSpecRow('Duration', durationStr, isDark),
          _buildSpecRow('Frequency', contract.frequency.isNotEmpty ? contract.frequency : 'Quarterly Visits', isDark),
          _buildSpecRow('Status', Formatters.formatStatusLabel(contract.computedStatus), isDark, statusColor: statusColor),
        ],
      ),
    );
  }

  Widget _buildSpecRow(String label, String value, bool isDark, {Color? statusColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
          if (statusColor != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
            )
          else
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
        ],
      ),
    );
  }

  // 3. Milestones Header
  Widget _buildMilestonesHeader(
    BuildContext context,
    Contract contract,
    List<ServiceVisit> visits,
    bool isDark,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Milestones & Visits',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          ),
        ),
        Row(
          children: [
            Text(
              '${visits.length} total',
              style: TextStyle(
                fontSize: 13,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ServiceVisitFormScreen(
                      preselectedContractId: contract.id,
                      preselectedCustomerId: contract.customerId,
                    ),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.spotlightCard,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: 14, color: Colors.white),
                    SizedBox(width: 4),
                    Text(
                      'Add Visit',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Milestones list
  Widget _buildMilestonesList(
    BuildContext context,
    Contract contract,
    List<ServiceVisit> visits,
    bool isDark,
  ) {
    if (visits.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.checklist_rounded, size: 36, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
              const SizedBox(height: 8),
              const Text('No service milestones created yet', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 4),
              Text(
                'Schedule recurring visits to monitor service level agreement progress.',
                style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: visits.asMap().entries.map((entry) {
        final idx = entry.key + 1;
        final v = entry.value;
        return _buildMilestoneCard(
          context,
          milestoneNumber: idx,
          title: v.workDoneNotes?.isNotEmpty == true
              ? v.workDoneNotes!
              : 'Maintenance Inspection #$idx',
          dueDate: v.scheduledDate,
          technician: v.technicianName,
          status: v.status,
          isDark: isDark,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ServiceVisitDetailScreen(visitId: v.id)),
            );
          },
        );
      }).toList(),
    );
  }

  Widget _buildMilestoneCard(
    BuildContext context, {
    required int milestoneNumber,
    required String title,
    required DateTime? dueDate,
    required String? technician,
    required String status,
    required bool isDark,
    required VoidCallback? onTap,
  }) {
    Color statusBg;
    Color statusText;
    String statusLabel;

    switch (status.toLowerCase()) {
      case 'completed':
        statusBg = const Color(0xFF10B981).withOpacity(0.12);
        statusText = const Color(0xFF10B981);
        statusLabel = 'Completed';
        break;
      case 'in_progress':
        statusBg = AppColors.oliveLight;
        statusText = AppColors.primary;
        statusLabel = 'In Progress';
        break;
      default:
        statusBg = const Color(0xFFF1F5F9);
        statusText = const Color(0xFF64748B);
        statusLabel = 'Scheduled';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Milestone #$milestoneNumber',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                  Text(
                    'Due ${Formatters.formatDate(dueDate)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: statusText,
                      ),
                    ),
                  ),
                ],
              ),
              if (technician != null && technician.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.person_pin_circle_outlined,
                      size: 14,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Technician: $technician',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // 4. Equipment Header
  Widget _buildEquipmentHeader(BuildContext context, Contract contract, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Covered Equipment (${_equipment.length})',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          ),
        ),
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: AppColors.primary),
          onPressed: () async {
            final res = await showDialog<bool>(
              context: context,
              builder: (_) => EquipmentFormDialog(
                contractId: contract.id,
                customerId: contract.customerId,
              ),
            );
            if (res == true) _loadEquipment();
          },
          icon: const Icon(Icons.add_circle_outline, size: 16),
          label: const Text('Add Equipment'),
        ),
      ],
    );
  }

  Widget _buildEquipmentList(BuildContext context, Contract contract, bool isDark) {
    if (_isLoadingEquipment) {
      return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()));
    }
    if (_equipment.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.devices_other_rounded, size: 36, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
              const SizedBox(height: 8),
              Text(
                'No equipment registered under this contract yet.',
                style: TextStyle(color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: _equipment.map((eq) => _buildEquipmentCard(context, eq, contract, isDark)).toList(),
    );
  }

  Widget _buildEquipmentCard(BuildContext context, Equipment eq, Contract contract, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.oliveLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.precision_manufacturing_outlined, color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(eq.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 2),
                Text(
                  '${eq.brand ?? "Brand N/A"} • Model: ${eq.modelNumber ?? "N/A"} • Serial: ${eq.serialNumber ?? "N/A"}',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
                if (eq.location != null)
                  Text(
                    'Location: ${eq.location}',
                    style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w600),
                  ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 18),
                onPressed: () async {
                  final res = await showDialog<bool>(
                    context: context,
                    builder: (_) => EquipmentFormDialog(
                      contractId: contract.id,
                      customerId: contract.customerId,
                      equipment: eq,
                    ),
                  );
                  if (res == true) _loadEquipment();
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.statusExpired),
                onPressed: () async {
                  await context.read<ContractProvider>().deleteEquipment(eq.id);
                  _loadEquipment();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 5. Action Buttons (PDF, Word, Renewal Email)
  Widget _buildExportActionButtons(
    BuildContext context,
    Contract contract,
    Customer? customer,
    bool isDark,
  ) {
    if (customer == null) return const SizedBox.shrink();

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.spotlightCard,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            ),
            onPressed: () => _downloadPdf(contract, customer),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.download_rounded, size: 18),
                SizedBox(width: 8),
                Text(
                  'Download Agreement (PDF)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  onPressed: () => _viewPdf(contract, customer),
                  icon: const Icon(Icons.visibility_outlined, size: 17),
                  label: const Text('View PDF', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  onPressed: () => _generateDocx(contract, customer),
                  icon: const Icon(Icons.article_outlined, size: 17),
                  label: const Text('Export Word', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.goldAccent),
              foregroundColor: isDark ? Colors.white : Colors.black87,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            ),
            onPressed: () => _openEmailReminderDialog(contract, customer),
            icon: const Icon(Icons.outgoing_mail, size: 17, color: AppColors.goldAccent),
            label: const Text('Send Renewal Notice to Client', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    );
  }
}
