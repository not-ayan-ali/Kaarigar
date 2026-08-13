import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:handymatch/constants/app_theme.dart';
import 'package:handymatch/generated/app_localizations.dart';
import 'package:handymatch/services/firestore_service.dart';

class EarningsScreen extends StatelessWidget {
  final String uid;
  const EarningsScreen({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: firestoreService.getCompletedJobsForWorkerStream(uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(strokeWidth: 2));
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      size: 48, color: AppColors.error),
                  const SizedBox(height: AppSpacing.md),
                  Text(l10n.couldNotLoadRatings,
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.error)),
                ],
              ),
            );
          }

          final jobs = snapshot.data?.docs ?? [];

          if (jobs.isEmpty) {
            return _EmptyEarnings(l10n: l10n);
          }

          final parsed = jobs.map((doc) {
            final d = doc.data() as Map<String, dynamic>;
            final ts = d['createdAt'] as Timestamp?;
            return _JobData(
              price: (d['price'] as num?)?.toDouble() ?? 0,
              trade: d['trade'] as String? ?? 'unknown',
              month: ts != null
                  ? DateTime.fromMillisecondsSinceEpoch(
                      ts.millisecondsSinceEpoch)
                  : null,
            );
          }).toList();

          final totalJobs = parsed.length;
          final totalEarnings =
              parsed.fold<double>(0, (s, j) => s + j.price);
          final avgEarnings = totalEarnings / totalJobs;

          final byMonth = <String, List<double>>{};
          final byTrade = <String, List<double>>{};
          for (final j in parsed) {
            if (j.month != null) {
              final key =
                  '${j.month!.year}-${j.month!.month.toString().padLeft(2, '0')}';
              byMonth.putIfAbsent(key, () => []).add(j.price);
            }
            byTrade.putIfAbsent(j.trade, () => []).add(j.price);
          }

          final sortedMonths = byMonth.keys.toList()..sort();
          final monthLabels = sortedMonths.map((m) {
            final parts = m.split('-');
            final monthNum = int.parse(parts[1]);
            const months = [
              'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
              'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
            ];
            return months[monthNum - 1];
          }).toList();

          final maxEarning = byMonth.values
              .map((v) => v.fold<double>(0, (a, b) => a + b))
              .reduce((a, b) => a > b ? a : b);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Section title ─────────────────────────────────────────
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: Text('Earnings',
                        style: AppTextStyles.heading),
                  ),
                ),

                // ── Summary stat cards ─────────────────────────────────────
                _SummaryCards(
                  totalJobs: totalJobs,
                  totalEarnings: totalEarnings,
                  avgEarnings: avgEarnings,
                ),

                const SizedBox(height: AppSpacing.lg),

                // ── Chart ─────────────────────────────────────────────────
                Text('Earnings by Month',
                    style: AppTextStyles.subheading),
                const SizedBox(height: AppSpacing.md),
                Container(
                  height: 220,
                  padding: const EdgeInsets.fromLTRB(
                      0, AppSpacing.sm, AppSpacing.sm, 0),
                  decoration: BoxDecoration(
                    color: context.surface,
                    borderRadius:
                        BorderRadius.circular(AppRadius.card),
                    border: Border.all(color: context.divider),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: (maxEarning * 1.2)
                            .clamp(10, double.infinity),
                        barTouchData: BarTouchData(
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipItem:
                                (group, groupIndex, rod, rodIndex) {
                              return BarTooltipItem(
                                'Rs. ${rod.toY.toStringAsFixed(0)}',
                                AppTextStyles.badge.copyWith(
                                    color: context.onSurface),
                              );
                            },
                          ),
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final idx = value.toInt();
                                if (idx < 0 ||
                                    idx >= monthLabels.length) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(monthLabels[idx],
                                      style: AppTextStyles.label.copyWith(
                                          color:
                                              context.onSurfaceVariant)),
                                );
                              },
                              reservedSize: 28,
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 52,
                              getTitlesWidget: (value, meta) {
                                if (value == 0) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(right: 4),
                                  child: Text(
                                      'Rs. ${value.toInt()}',
                                      style: AppTextStyles.label.copyWith(
                                          color:
                                              context.onSurfaceVariant)),
                                );
                              },
                            ),
                          ),
                          topTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          rightTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                        ),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval:
                              (maxEarning * 1.2 / 4)
                                  .clamp(1, double.infinity),
                          getDrawingHorizontalLine: (value) => FlLine(
                            color: context.divider,
                            strokeWidth: 1,
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        barGroups: sortedMonths.asMap().entries
                            .map((entry) {
                          final total = byMonth[entry.value]!
                              .fold<double>(0, (a, b) => a + b);
                          return BarChartGroupData(
                            x: entry.key,
                            barRods: [
                              BarChartRodData(
                                toY: total,
                                color: AppColors.primary,
                                width: 20,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(4),
                                  topRight: Radius.circular(4),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),

                // ── Trade breakdown ────────────────────────────────────────
                if (byTrade.length > 1) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Text('Breakdown by Trade',
                      style: AppTextStyles.subheading),
                  const SizedBox(height: AppSpacing.md),
                  ...byTrade.entries.map((entry) {
                    final tradeTotal = entry.value
                        .fold<double>(0, (a, b) => a + b);
                    final tradeCount = entry.value.length;
                    final tradeColor =
                        tradeColors[entry.key] ?? AppColors.primary;
                    return Container(
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: context.surface,
                        borderRadius:
                            BorderRadius.circular(AppRadius.card),
                        border: Border.all(color: context.divider),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: tradeColor.withValues(alpha: 0.12),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.sm),
                            ),
                            child: Icon(
                                tradeIcons[entry.key] ??
                                    Icons.work_rounded,
                                color: tradeColor,
                                size: 22),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(capitalize(entry.key),
                                    style: AppTextStyles.bodyEmph),
                                Text(
                                    '$tradeCount job${tradeCount == 1 ? '' : 's'}',
                                    style: AppTextStyles.caption.copyWith(
                                        color: context.onSurfaceVariant)),
                              ],
                            ),
                          ),
                          Text('Rs. ${tradeTotal.toStringAsFixed(0)}',
                              style: AppTextStyles.bodyEmph.copyWith(
                                  color: AppColors.chipGreen)),
                        ],
                      ),
                    );
                  }),
                ],
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _JobData {
  final double price;
  final String trade;
  final DateTime? month;
  _JobData({required this.price, required this.trade, required this.month});
}

class _SummaryCards extends StatelessWidget {
  final int totalJobs;
  final double totalEarnings;
  final double avgEarnings;
  const _SummaryCards({
    required this.totalJobs,
    required this.totalEarnings,
    required this.avgEarnings,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.check_circle_rounded,
            label: 'Jobs Done',
            value: '$totalJobs',
            color: AppColors.chipGreen,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StatCard(
            icon: Icons.payments_rounded,
            label: 'Total',
            value: 'Rs. ${totalEarnings.toStringAsFixed(0)}',
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StatCard(
            icon: Icons.trending_up_rounded,
            label: 'Per Job',
            value: 'Rs. ${avgEarnings.toStringAsFixed(0)}',
            color: AppColors.chipOrange,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: context.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: AppSpacing.sm),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value,
                style: AppTextStyles.statValue.copyWith(fontSize: 17)),
          ),
          const SizedBox(height: 2),
          Text(label,
              style: AppTextStyles.label
                  .copyWith(color: context.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _EmptyEarnings extends StatelessWidget {
  final AppLocalizations l10n;
  const _EmptyEarnings({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.money_off_rounded,
                  size: 48, color: AppColors.primary),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('No earnings yet',
                style: AppTextStyles.subheading),
            const SizedBox(height: AppSpacing.sm),
            Text('Complete jobs to see your earnings.',
                textAlign: TextAlign.center,
                style: AppTextStyles.caption
                    .copyWith(color: context.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}
