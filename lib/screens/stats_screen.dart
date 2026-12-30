import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/session/session_bloc.dart';
import '../bloc/session/session_state.dart';
import '../models/daily_stats.dart';
import '../theme/app_theme.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionBloc, SessionState>(
      builder: (context, session) {
        final days = _lastSevenDays(session);
        return Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Weekly retrospective', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(
                'Compliance is verified distance checks divided by triggered breaks.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                    child: BarChart(
                      BarChartData(
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 36,
                              getTitlesWidget: (value, meta) => Text(
                                value.toInt().toString(),
                                style: const TextStyle(color: AppColors.muted, fontSize: 11),
                              ),
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final index = value.toInt();
                                if (index < 0 || index >= days.length) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    days[index].dayKey.substring(5),
                                    style: const TextStyle(color: AppColors.muted, fontSize: 11),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        barGroups: [
                          for (var i = 0; i < days.length; i++)
                            BarChartGroupData(
                              x: i,
                              barRods: [
                                BarChartRodData(
                                  toY: days[i].breaksCompleted.toDouble(),
                                  color: AppColors.accent,
                                  width: 14,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                BarChartRodData(
                                  toY: days[i].breaksSkipped.toDouble(),
                                  color: AppColors.warning,
                                  width: 14,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _Legend(color: AppColors.accent, label: 'Completed breaks'),
                  const SizedBox(width: 16),
                  _Legend(color: AppColors.warning, label: 'Skipped breaks'),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  List<DailyStats> _lastSevenDays(SessionState session) {
    final now = DateTime.now();
    return [
      for (var i = 6; i >= 0; i--)
        session.stats[DailyStats.keyFor(now.subtract(Duration(days: i)))] ??
            DailyStats(dayKey: DailyStats.keyFor(now.subtract(Duration(days: i)))),
    ];
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 12, height: 12, color: color),
        const SizedBox(width: 8),
        Text(label),
      ],
    );
  }
}
