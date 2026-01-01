import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// A shimmer skeleton widget for loading states
class SkeletonWidget extends StatelessWidget {
  final double? width;
  final double? height;
  final double borderRadius;
  final EdgeInsets? margin;

  const SkeletonWidget({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 8,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    ).animate(
      onComplete: (controller) => controller.repeat(),
    ).shimmer(
      duration: const Duration(milliseconds: 1500),
      color: colorScheme.surface,
    );
  }
}

/// A card skeleton for list items
class SkeletonCard extends StatelessWidget {
  final double height;
  final EdgeInsets margin;

  const SkeletonCard({
    super.key,
    this.height = 80,
    this.margin = const EdgeInsets.only(bottom: 12),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      margin: margin,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.3),
        ),
      ),
      child: const Row(
        children: [
          SkeletonWidget(width: 48, height: 48, borderRadius: 12),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SkeletonWidget(width: 120, height: 16, borderRadius: 4),
                SizedBox(height: 8),
                SkeletonWidget(width: 80, height: 12, borderRadius: 4),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SkeletonWidget(width: 60, height: 16, borderRadius: 4),
              SizedBox(height: 8),
              SkeletonWidget(width: 40, height: 12, borderRadius: 4),
            ],
          ),
        ],
      ),
    );
  }
}

/// A summary card skeleton
class SkeletonSummaryCard extends StatelessWidget {
  const SkeletonSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonWidget(width: 80, height: 12, borderRadius: 4),
                  SizedBox(height: 8),
                  SkeletonWidget(width: 140, height: 28, borderRadius: 6),
                ],
              ),
              SkeletonWidget(width: 60, height: 60, borderRadius: 30),
            ],
          ),
          SizedBox(height: 16),
          SkeletonWidget(width: double.infinity, height: 8, borderRadius: 4),
        ],
      ),
    );
  }
}

/// A chart skeleton
class SkeletonChart extends StatelessWidget {
  final double height;

  const SkeletonChart({super.key, this.height = 200});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(6, (index) {
          final barHeight = 40.0 + (index * 20) % 100;
          return SkeletonWidget(
            width: 30,
            height: barHeight,
            borderRadius: 6,
          );
        }),
      ),
    );
  }
}

/// A list skeleton with multiple cards
class SkeletonList extends StatelessWidget {
  final int itemCount;
  final double itemHeight;

  const SkeletonList({
    super.key,
    this.itemCount = 5,
    this.itemHeight = 80,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        itemCount,
        (index) => SkeletonCard(height: itemHeight)
            .animate(delay: (index * 100).ms)
            .fadeIn(),
      ),
    );
  }
}

/// Extension to easily show skeleton or content
extension SkeletonExtension on Widget {
  Widget withSkeleton({
    required bool isLoading,
    required Widget skeleton,
  }) {
    if (isLoading) {
      return skeleton;
    }
    return this;
  }
}
