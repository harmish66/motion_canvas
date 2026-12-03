import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../models/canvas_color.dart';

/// Mathematical and lifecycle utilities for smooth, periodic animations.
abstract final class AnimationUtils {
  /// Full circle in radians (`2 * pi`).
  static const double twoPi = math.pi * 2.0;

  /// Computes a seamless periodic sine value in `[-1.0, 1.0]` for normalized [progress].
  static double periodicSin(
    double progress, {
    double cycles = 1.0,
    double phase = 0.0,
  }) {
    return math.sin(progress * twoPi * cycles + phase);
  }

  /// Computes a seamless periodic cosine value in `[-1.0, 1.0]` for normalized [progress].
  static double periodicCos(
    double progress, {
    double cycles = 1.0,
    double phase = 0.0,
  }) {
    return math.cos(progress * twoPi * cycles + phase);
  }

  /// Computes a normalized `[0.0, 1.0]` periodic wave for [progress].
  static double periodicUnit(
    double progress, {
    double cycles = 1.0,
    double phase = 0.0,
  }) {
    return 0.5 + 0.5 * periodicSin(progress, cycles: cycles, phase: phase);
  }

  /// Returns a unit direction vector `(dx, dy)` for a [MotionDirection] and [progress].
  static Offset directionVector(MotionDirection direction, double progress) {
    switch (direction) {
      case MotionDirection.horizontal:
        return Offset(periodicSin(progress), 0);
      case MotionDirection.vertical:
        return Offset(0, periodicSin(progress));
      case MotionDirection.diagonal:
        return Offset(
          periodicSin(progress),
          periodicCos(progress, phase: math.pi / 4),
        );
      case MotionDirection.radial:
        final pulse = periodicSin(progress);
        return Offset(pulse, pulse);
      case MotionDirection.circular:
        return Offset(periodicCos(progress), periodicSin(progress));
      case MotionDirection.random:
        return Offset(
          periodicSin(progress, cycles: 1.0, phase: 0.3),
          periodicCos(progress, cycles: 2.0, phase: 1.1) * 0.7,
        );
    }
  }

  /// Returns `true` if the ambient [MediaQuery] requests reduced motion.
  static bool shouldReduceMotion(BuildContext context) {
    return MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  /// Scales [baseCount] according to the active [MotionPerformanceMode].
  static int effectiveCount(int baseCount, MotionPerformanceMode mode) {
    if (baseCount <= 0) return 0;
    switch (mode) {
      case MotionPerformanceMode.high:
        return baseCount;
      case MotionPerformanceMode.auto:
      case MotionPerformanceMode.balanced:
        return math.max(1, (baseCount * 0.85).round());
      case MotionPerformanceMode.low:
        return math.max(1, (baseCount * 0.45).round());
    }
  }

  /// Scales [blurRadius] according to the active [MotionPerformanceMode].
  static double effectiveBlur(double blurRadius, MotionPerformanceMode mode) {
    if (blurRadius <= 0) return 0;
    switch (mode) {
      case MotionPerformanceMode.high:
        return blurRadius;
      case MotionPerformanceMode.auto:
      case MotionPerformanceMode.balanced:
        return blurRadius * 0.85;
      case MotionPerformanceMode.low:
        return blurRadius * 0.4;
    }
  }
}
