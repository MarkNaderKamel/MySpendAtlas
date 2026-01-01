import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Animated number counter widget for dashboard metrics
class AnimatedCounter extends StatelessWidget {
  final double value;
  final String? prefix;
  final String? suffix;
  final TextStyle? style;
  final int decimals;
  final Duration duration;
  final Curve curve;

  const AnimatedCounter({
    super.key,
    required this.value,
    this.prefix,
    this.suffix,
    this.style,
    this.decimals = 0,
    this.duration = const Duration(milliseconds: 1200),
    this.curve = Curves.easeOutCubic,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: duration,
      curve: curve,
      builder: (context, animatedValue, child) {
        return Text(
          '${prefix ?? ""}${animatedValue.toStringAsFixed(decimals)}${suffix ?? ""}',
          style: style,
        );
      },
    );
  }
}

/// Animated progress indicator with gradient
class AnimatedGradientProgress extends StatelessWidget {
  final double progress;
  final double height;
  final List<Color> colors;
  final Duration duration;
  final BorderRadius? borderRadius;

  const AnimatedGradientProgress({
    super.key,
    required this.progress,
    this.height = 8,
    required this.colors,
    this.duration = const Duration(milliseconds: 800),
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.2),
        borderRadius: borderRadius ?? BorderRadius.circular(height / 2),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress.clamp(0.0, 1.0)),
            duration: duration,
            curve: Curves.easeOutCubic,
            builder: (context, animatedProgress, child) {
              return Container(
                width: constraints.maxWidth * animatedProgress,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: colors),
                  borderRadius: borderRadius ?? BorderRadius.circular(height / 2),
                  boxShadow: [
                    BoxShadow(
                      color: colors.first.withOpacity(0.4),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// Pulsing dot indicator for live data
class PulsingDot extends StatelessWidget {
  final Color color;
  final double size;

  const PulsingDot({
    super.key,
    this.color = Colors.green,
    this.size = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    ).animate(
      onComplete: (controller) => controller.repeat(),
    ).scale(
      begin: const Offset(1, 1),
      end: const Offset(1.3, 1.3),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOut,
    ).then().scale(
      begin: const Offset(1.3, 1.3),
      end: const Offset(1, 1),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOut,
    );
  }
}

/// Glassmorphism card container
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final BorderRadius? borderRadius;
  final double blur;
  final Color? borderColor;
  final List<Color>? gradientColors;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius,
    this.blur = 10,
    this.borderColor,
    this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: gradientColors != null 
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors!,
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [Colors.white.withOpacity(0.1), Colors.white.withOpacity(0.05)]
                    : [Colors.white.withOpacity(0.8), Colors.white.withOpacity(0.6)],
              ),
        borderRadius: borderRadius ?? BorderRadius.circular(24),
        border: Border.all(
          color: borderColor ?? (isDark ? Colors.white.withOpacity(0.1) : Colors.white.withOpacity(0.5)),
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Animated icon button with ripple effect
class AnimatedIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final Color? color;
  final double size;
  final String? tooltip;

  const AnimatedIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.color,
    this.size = 24,
    this.tooltip,
  });

  @override
  State<AnimatedIconButton> createState() => _AnimatedIconButtonState();
}

class _AnimatedIconButtonState extends State<AnimatedIconButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: Tooltip(
        message: widget.tooltip ?? '',
        child: AnimatedScale(
          scale: _isPressed ? 0.85 : 1.0,
          duration: const Duration(milliseconds: 100),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (widget.color ?? Theme.of(context).colorScheme.primary).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              widget.icon,
              color: widget.color ?? Theme.of(context).colorScheme.primary,
              size: widget.size,
            ),
          ),
        ),
      ),
    );
  }
}

/// Bouncing widget for attention
class BounceWidget extends StatelessWidget {
  final Widget child;

  const BounceWidget({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return child.animate(
      onComplete: (controller) => controller.repeat(),
    ).moveY(
      begin: 0,
      end: -5,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    ).then().moveY(
      begin: -5,
      end: 0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }
}

/// Shimmer effect for highlighting
class ShimmerHighlight extends StatelessWidget {
  final Widget child;
  final Color color;

  const ShimmerHighlight({
    super.key,
    required this.child,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return child.animate(
      onComplete: (controller) => controller.repeat(),
    ).shimmer(
      duration: const Duration(seconds: 2),
      color: color.withOpacity(0.3),
    );
  }
}

/// Slide-in number for changes
class AnimatedChange extends StatelessWidget {
  final double change;
  final TextStyle? style;
  final bool showSign;

  const AnimatedChange({
    super.key,
    required this.change,
    this.style,
    this.showSign = true,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = change >= 0;
    final color = isPositive ? Colors.green : Colors.red;
    final icon = isPositive ? Icons.arrow_upward : Icons.arrow_downward;
    
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 16)
            .animate()
            .fadeIn()
            .slideY(begin: isPositive ? 0.5 : -0.5),
        const SizedBox(width: 4),
        Text(
          '${showSign && isPositive ? "+" : ""}${change.toStringAsFixed(1)}%',
          style: (style ?? const TextStyle()).copyWith(color: color, fontWeight: FontWeight.bold),
        ).animate().fadeIn(delay: 100.ms).slideX(begin: 0.2),
      ],
    );
  }
}

/// Rotating refresh icon
class RotatingRefreshIcon extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isRefreshing;

  const RotatingRefreshIcon({
    super.key,
    required this.onPressed,
    this.isRefreshing = false,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: isRefreshing
          ? const Icon(Icons.refresh).animate(onComplete: (c) => c.repeat()).rotate()
          : const Icon(Icons.refresh),
      onPressed: isRefreshing ? null : onPressed,
    );
  }
}
