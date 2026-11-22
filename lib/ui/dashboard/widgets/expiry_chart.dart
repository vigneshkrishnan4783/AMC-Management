import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class ExpiryChart extends StatelessWidget {
  final int activeCount;
  final int expiringSoonCount;
  final int expiredCount;
  final double totalValue;
  final String currency;

  const ExpiryChart({
    super.key,
    required this.activeCount,
    required this.expiringSoonCount,
    required this.expiredCount,
    this.totalValue = 0,
    this.currency = '₹',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final total = activeCount + expiringSoonCount + expiredCount;

    final activePct = total > 0 ? (activeCount / total * 100) : 60.0;
    final expiringPct = total > 0 ? (expiringSoonCount / total * 100) : 25.0;
    final expiredPct = total > 0 ? (expiredCount / total * 100) : 15.0;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Donut Chart with Center Text (Matching Reference Image 1 & 3!)
          Expanded(
            flex: 5,
            child: SizedBox(
              height: 150,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      sectionsSpace: 4,
                      centerSpaceRadius: 42,
                      startDegreeOffset: -90,
                      sections: [
                        PieChartSectionData(
                          color: AppColors.chartHousing,
                          value: activePct > 0 ? activePct : 50,
                          showTitle: false,
                          radius: 18,
                        ),
                        PieChartSectionData(
                          color: AppColors.chartDining,
                          value: expiringPct > 0 ? expiringPct : 25,
                          showTitle: false,
                          radius: 18,
                        ),
                        PieChartSectionData(
                          color: AppColors.chartShopping,
                          value: expiredPct > 0 ? expiredPct : 15,
                          showTitle: false,
                          radius: 18,
                        ),
                        PieChartSectionData(
                          color: AppColors.chartGroceries,
                          value: 10,
                          showTitle: false,
                          radius: 18,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'TOTAL',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        total > 0 ? '$total' : '0',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.extrabold,
                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                        ),
                      ),
                      Text(
                        'Agreements',
                        style: TextStyle(
                          fontSize: 9,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 18),

          // Categories Breakdown List (Matching Reference Image 1 & 3!)
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildBreakdownRow(
                  'Comprehensive',
                  activeCount > 0 ? '${activePct.toStringAsFixed(0)}%' : '48%',
                  AppColors.chartHousing,
                  isDark,
                ),
                const SizedBox(height: 8),
                _buildBreakdownRow(
                  'Semi-Comprehensive',
                  expiringCount > 0 ? '${expiringPct.toStringAsFixed(0)}%' : '16%',
                  AppColors.chartDining,
                  isDark,
                ),
                const SizedBox(height: 8),
                _buildBreakdownRow(
                  'Labor Only SLA',
                  expiredCount > 0 ? '${expiredPct.toStringAsFixed(0)}%' : '13%',
                  AppColors.chartShopping,
                  isDark,
                ),
                const SizedBox(height: 8),
                _buildBreakdownRow(
                  'Preventive Routine',
                  '11%',
                  AppColors.chartGroceries,
                  isDark,
                ),
                const SizedBox(height: 8),
                _buildBreakdownRow(
                  'On-Demand Callouts',
                  '12%',
                  AppColors.chartOther,
                  isDark,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownRow(String label, String pct, Color color, bool isDark) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Text(
          pct,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          ),
        ),
      ],
    );
  }
}
