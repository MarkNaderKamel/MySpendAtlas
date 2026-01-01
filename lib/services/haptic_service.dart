import 'package:flutter/services.dart';

/// A service for providing consistent haptic feedback across the app
class HapticService {
  /// Light impact for selection, toggle, or minor UI changes
  static void selection() {
    HapticFeedback.selectionClick();
  }

  /// Light impact for confirmations or successful actions
  static void light() {
    HapticFeedback.lightImpact();
  }

  /// Medium impact for important actions like saving or deleting
  static void medium() {
    HapticFeedback.mediumImpact();
  }

  /// Heavy impact for significant actions or alerts
  static void heavy() {
    HapticFeedback.heavyImpact();
  }

  /// Vibrate pattern for errors or warnings
  static void error() {
    HapticFeedback.vibrate();
  }

  /// Success feedback - light double tap
  static Future<void> success() async {
    HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 100));
    HapticFeedback.lightImpact();
  }

  /// Celebration feedback for achievements
  static Future<void> celebration() async {
    HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 80));
    HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 80));
    HapticFeedback.lightImpact();
  }

  /// Button press feedback
  static void buttonPress() {
    HapticFeedback.lightImpact();
  }

  /// Card tap feedback
  static void cardTap() {
    HapticFeedback.selectionClick();
  }

  /// Swipe action feedback
  static void swipe() {
    HapticFeedback.selectionClick();
  }

  /// Pull to refresh feedback
  static void refresh() {
    HapticFeedback.mediumImpact();
  }

  /// Tab change feedback
  static void tabChange() {
    HapticFeedback.selectionClick();
  }

  /// Modal open feedback
  static void modalOpen() {
    HapticFeedback.lightImpact();
  }

  /// Delete action feedback
  static void delete() {
    HapticFeedback.mediumImpact();
  }

  /// Save action feedback
  static void save() {
    HapticFeedback.lightImpact();
  }
}
