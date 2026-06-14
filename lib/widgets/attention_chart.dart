import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/theme/app_colors.dart';
import '../models/meeting.dart';

/// Bar chart visualizing attention level over the course of a
/// meeting. Each bar is colored according to its [AttentionLevel].
class AttentionChart extends StatelessWidget {
  final List<AttentionSample> samples;
  final double height;

  const AttentionChart({
    super.key,
    required this.samples,
    this.height = 160,
  });

  Color _colorFor(AttentionLevel level) {
    switch (level) {
      case AttentionLevel.focused:
        return AppColors.focused;
      case AttentionLevel.distracted:
        return AppColors.distracted;
      case AttentionLevel.lost:
        return AppColors.lost;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: BarChart(
        BarChartData(
          maxY: 1,
          minY: 0,
          alignment: BarChartAlignment.spaceAround,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            show: true,
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                interval: (samples.length / 4).clamp(1, samples.length).toDouble(),
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (i < 0 || i >= samples.length) return const SizedBox.shrink();
                  if (i != 0 && i != samples.length - 1 && i % (samples.length ~/ 4).clamp(1, samples.length) != 0) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      DateFormat('h:mm').format(samples[i].time),
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(enabled: true),
          barGroups: [
            for (int i = 0; i < samples.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: samples[i].value,
                    color: _colorFor(samples[i].level),
                    width: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Small legend row used beneath the chart to explain bar colors.
class AttentionLegend extends StatelessWidget {
  const AttentionLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        _LegendDot(color: AppColors.focused, label: 'Focused'),
        SizedBox(width: 16),
        _LegendDot(color: AppColors.distracted, label: 'Distracted'),
        SizedBox(width: 16),
        _LegendDot(color: AppColors.lost, label: 'Lost'),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
