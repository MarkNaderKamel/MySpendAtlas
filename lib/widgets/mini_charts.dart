import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math' as math;

/// Mini sparkline chart for inline displays
class SparklineChart extends StatelessWidget {
  final List<double> data;
  final Color color;
  final double height;
  final double width;
  final bool showDots;
  final bool filled;
  final double strokeWidth;
  final Gradient? fillGradient; // New parameter

  const SparklineChart({
    super.key,
    required this.data,
    this.color = Colors.blue,
    this.height = 40,
    this.width = 100,
    this.showDots = false,
    this.filled = true,
    this.strokeWidth = 2,
    this.fillGradient,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return SizedBox(height: height, width: width);

    final spots = data.asMap().entries
        .map((e) => FlSpot(e.key.toDouble(), e.value))
        .toList();

    return SizedBox(
      height: height,
      width: width,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: color,
              barWidth: strokeWidth,
              isStrokeCapRound: true,
              dotData: FlDotData(show: showDots),
              belowBarData: filled ? BarAreaData(
                show: true,
                gradient: fillGradient ?? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [color.withOpacity(0.3), color.withOpacity(0.0)],
                ),
              ) : null,
            ),
          ],
          lineTouchData: const LineTouchData(enabled: false),
        ),
      ),
    );
  }
}

/// Mini donut chart for compact displays
class MiniDonutChart extends StatelessWidget {
  final List<DonutChartData> data;
  final double size;
  final double strokeWidth;
  final Widget? center;

  const MiniDonutChart({
    super.key,
    required this.data,
    this.size = 60,
    this.strokeWidth = 8,
    this.center,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sections: data.map((item) => PieChartSectionData(
                color: item.color,
                value: item.value,
                title: '',
                radius: strokeWidth,
              )).toList(),
              centerSpaceRadius: (size - strokeWidth * 2) / 2 - 4,
              sectionsSpace: 2,
              startDegreeOffset: -90,
            ),
          ),
          if (center != null) center!,
        ],
      ),
    );
  }
}

class DonutChartData {
  final double value;
  final Color color;
  final String? label;

  DonutChartData({required this.value, required this.color, this.label});
}

/// Animated bar chart widget
class AnimatedBarList extends StatelessWidget {
  final List<BarItemData> data;
  final double maxValue;
  final double barHeight;
  final Duration animationDelay;

  const AnimatedBarList({
    super.key,
    required this.data,
    required this.maxValue,
    this.barHeight = 24,
    this.animationDelay = const Duration(milliseconds: 100),
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: data.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        final progress = maxValue > 0 ? (item.value / maxValue) : 0.0;

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: item.color,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(item.label, style: const TextStyle(fontSize: 13)),
                    ],
                  ),
                  Text(
                    item.value.toStringAsFixed(0),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: progress.clamp(0.0, 1.0)),
                duration: Duration(milliseconds: 800 + index * 100),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return Container(
                    height: barHeight,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(barHeight / 2),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: value,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [item.color, item.color.withOpacity(0.7)],
                          ),
                          borderRadius: BorderRadius.circular(barHeight / 2),
                          boxShadow: [
                            BoxShadow(
                              color: item.color.withOpacity(0.3),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ).animate(delay: (index * animationDelay.inMilliseconds).ms)
              .fadeIn()
              .slideX(begin: 0.1),
        );
      }).toList(),
    );
  }
}

class BarItemData {
  final String label;
  final double value;
  final Color color;

  BarItemData({required this.label, required this.value, required this.color});
}


/// Circular progress with gradient
class GradientCircularProgress extends StatelessWidget {
  final double progress;
  final double size;
  final double strokeWidth;
  final List<Color> colors;
  final Widget? center;
  final Color? backgroundColor;

  const GradientCircularProgress({
    super.key,
    required this.progress,
    this.size = 100,
    this.strokeWidth = 8,
    required this.colors,
    this.center,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOutCubic,
      builder: (context, animatedProgress, child) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Background circle
              SizedBox(
                width: size,
                height: size,
                child: CircularProgressIndicator(
                  value: 1,
                  strokeWidth: strokeWidth,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation(
                    backgroundColor ?? Theme.of(context).colorScheme.surfaceContainerHighest,
                  ),
                ),
              ),
              // Progress arc
              SizedBox(
                width: size,
                height: size,
                child: ShaderMask(
                  shaderCallback: (rect) => LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: colors,
                    tileMode: TileMode.clamp,
                  ).createShader(rect),
                  child: CircularProgressIndicator(
                    value: animatedProgress,
                    strokeWidth: strokeWidth,
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation(colors.isNotEmpty ? colors.first : Colors.white),
                    strokeCap: StrokeCap.round,
                  ),
                ),
              ),
              if (center != null) center!,
            ],
          ),
        );
      },
    );
  }
}

/// Comparison chart showing two values side by side
class ComparisonChart extends StatelessWidget {
  final String label1;
  final String label2;
  final double value1;
  final double value2;
  final Color color1;
  final Color color2;
  final IconData? icon1;
  final IconData? icon2;

  const ComparisonChart({
    super.key,
    required this.label1,
    required this.label2,
    required this.value1,
    required this.value2,
    this.color1 = Colors.green,
    this.color2 = Colors.red,
    this.icon1,
    this.icon2,
  });

  @override
  Widget build(BuildContext context) {
    final total = value1 + value2;
    final ratio1 = total > 0 ? value1 / total : 0.5;
    final ratio2 = total > 0 ? value2 / total : 0.5;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (icon1 != null) Icon(icon1, color: color1, size: 16),
                      if (icon1 != null) const SizedBox(width: 4),
                      Text(label1, style: TextStyle(color: color1, fontSize: 12)),
                    ],
                  ),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: value1),
                    duration: const Duration(milliseconds: 1000),
                    builder: (context, val, _) => Text(
                      val.toStringAsFixed(0),
                      style: TextStyle(
                        color: color1,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(label2, style: TextStyle(color: color2, fontSize: 12)),
                      if (icon2 != null) const SizedBox(width: 4),
                      if (icon2 != null) Icon(icon2, color: color2, size: 16),
                    ],
                  ),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: value2),
                    duration: const Duration(milliseconds: 1000),
                    builder: (context, val, _) => Text(
                      val.toStringAsFixed(0),
                      style: TextStyle(
                        color: color2,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.5, end: ratio1),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, animatedRatio, _) {
              return Row(
                children: [
                  Expanded(
                    flex: (animatedRatio * 100).toInt().clamp(1, 99),
                    child: Container(height: 8, color: color1),
                  ),
                  Expanded(
                    flex: ((1 - animatedRatio) * 100).toInt().clamp(1, 99),
                    child: Container(height: 8, color: color2),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
