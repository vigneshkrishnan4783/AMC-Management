import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

// 1. Stepped Line Chart (Matching Reference Image 1 & 3 Hero Area!)
class SteppedLineChartWidget extends StatelessWidget {
  final double currentAmount;
  final String currency;

  const SteppedLineChartWidget({
    super.key,
    required this.currentAmount,
    this.currency = '₹',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Stack(
      children: [
        SizedBox(
          height: 140,
          child: LineChart(
            LineChartData(
              gridData: const FlGridData(show: false),
              titlesData: const FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              minX: 0,
              maxX: 8,
              minY: 0,
              maxY: 6,
              lineBarsData: [
                LineChartBarData(
                  isCurved: false, // Stepped sharp line matching reference!
                  isStepLineChart: true,
                  color: AppColors.primary,
                  barWidth: 2.8,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primary.withOpacity(0.25),
                        AppColors.primary.withOpacity(0.0),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  spots: const [
                    FlSpot(0, 2.8),
                    FlSpot(1, 2.6),
                    FlSpot(2, 2.3),
                    FlSpot(3, 2.1),
                    FlSpot(3.01, 3.8),
                    FlSpot(4, 3.5),
                    FlSpot(5, 3.2),
                    FlSpot(5.5, 3.0),
                    FlSpot(5.51, 4.8),
                    FlSpot(6.5, 4.4),
                    FlSpot(7.2, 4.1),
                    FlSpot(8, 4.6),
                  ],
                ),
              ],
            ),
          ),
        ),
        // Tooltip Chip matching reference (e.g. JUL 24 • $2,380)
        Positioned(
          top: 8,
          right: 32,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.3 : 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              'RENEWAL RUN-RATE • HIGH',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// 2. Health Score Gauge Card (Matching Reference Image 1 & 3!)
class HealthScoreCard extends StatelessWidget {
  final int score;
  final String statusText;
  final String subtitle;

  const HealthScoreCard({
    super.key,
    this.score = 88,
    this.statusText = 'Strong',
    this.subtitle = '▲ 4 this month • 96% SLA compliance',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(18),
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
        children: [
          // Circular Progress Score Meter
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.statusActive, width: 4),
            ),
            child: Center(
              child: Text(
                '$score',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.extrabold,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SLA HEALTH SCORE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  statusText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.statusActive,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// 3. Recommendation Action Banner (Matching Reference Image 3 Matte Black Card!)
class ActionRecommendationCard extends StatelessWidget {
  final String title;
  final String message;
  final String buttonText;
  final VoidCallback onAction;

  const ActionRecommendationCard({
    super.key,
    required this.title,
    required this.message,
    required this.buttonText,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.darkPill,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.bolt_rounded, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 11,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.darkPill,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            onPressed: onAction,
            child: Text(
              buttonText,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

// 4. Quick Action 6-Tiles Grid (Matching Reference Image 3 Grid!)
class QuickActionGrid extends StatelessWidget {
  final Function(int tabIndex) onNavigate;

  const QuickActionGrid({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final items = [
      {'title': 'Contracts', 'icon': Icons.description_outlined, 'color': AppColors.primary, 'tab': 2},
      {'title': 'Visits', 'icon': Icons.build_circle_outlined, 'color': const Color(0xFF10B981), 'tab': 1},
      {'title': 'Clients', 'icon': Icons.people_alt_outlined, 'color': const Color(0xFF3B82F6), 'tab': 3},
      {'title': 'Reminders', 'icon': Icons.notifications_none_rounded, 'color': const Color(0xFFF59E0B), 'tab': 4},
      {'title': 'Documents', 'icon': Icons.folder_outlined, 'color': const Color(0xFF8B5CF6), 'tab': 5},
      {'title': 'Settings', 'icon': Icons.tune_rounded, 'color': const Color(0xFF6B7280), 'tab': 6},
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 600 ? 6 : 3;
        final itemWidth = (constraints.maxWidth - (columns - 1) * 10) / columns;

        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: items.map((item) {
            final color = item['color'] as Color;
            return InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => onNavigate(item['tab'] as int),
              child: Container(
                width: itemWidth,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : AppColors.lightCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDark ? 0.2 : 0.02),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(item['icon'] as IconData, color: color, size: 20),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item['title'] as String,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.2,
                        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
