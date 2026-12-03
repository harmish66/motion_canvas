import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/motion_canvas_config.dart';
import '../../core/motion_canvas_painter.dart';
import '../../utilities/color_utils.dart';

/// Paints expanding concentric touch ripples with support for multiple
/// simultaneous ripples, custom colors, radius, and duration.
class RipplePainter extends MotionCanvasPainter {
  /// Creates a [RipplePainter].
  RipplePainter({
    required super.progressListenable,
    required super.config,
    super.interaction,
    super.interactionState,
    super.elapsedProvider,
    this.showAmbientRipple = true,
  });

  /// Whether to render a gentle ambient ripple at the center when no tap
  /// ripples are currently active.
  final bool showAmbientRipple;

  final Paint _ringPaint = Paint()..style = PaintingStyle.stroke;
  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;

  @override
  void paintEffect(Canvas canvas, Size size, MotionCanvasConfig safeConfig) {
    final colors = ColorUtils.normalizePalette(safeConfig.colors, minCount: 2);
    final now = elapsedProvider?.call() ?? Duration.zero;
    final state = interactionState;

    if (state != null) {
      state.pruneRipples(now, safeConfig.rippleDuration);
    }

    final activeRipples = state?.ripples;
    if (activeRipples != null && activeRipples.isNotEmpty) {
      final durationMicros =
          math.max(1, safeConfig.rippleDuration.inMicroseconds);
      for (var i = 0; i < activeRipples.length; i++) {
        final ripple = activeRipples[i];
        final elapsedMicros = (now - ripple.startTime).inMicroseconds;
        final t = (elapsedMicros / durationMicros).clamp(0.0, 1.0);
        final color = colors[i % colors.length];
        _drawRippleCluster(
          canvas: canvas,
          origin: ripple.origin,
          t: t,
          color: color,
          safeConfig: safeConfig,
        );
      }
    } else if (showAmbientRipple) {
      final center = Offset(size.width * 0.5, size.height * 0.5);
      _drawRippleCluster(
        canvas: canvas,
        origin: center,
        t: progress,
        color: colors.first,
        safeConfig: safeConfig,
      );
    }
  }

  void _drawRippleCluster({
    required Canvas canvas,
    required Offset origin,
    required double t,
    required Color color,
    required MotionCanvasConfig safeConfig,
  }) {
    final eased = safeConfig.curve.transform(t.clamp(0.0, 1.0));
    final maxRadius =
        safeConfig.rippleRadius * (0.65 + 0.55 * safeConfig.intensity);
    final fade = (1.0 - eased).clamp(0.0, 1.0);
    final baseAlpha = (fade * safeConfig.opacity).clamp(0.0, 1.0);
    if (baseAlpha <= 0.005) return;

    // Outer primary ring.
    final radius = math.max(1.0, maxRadius * eased);
    _ringPaint
      ..color = ColorUtils.withOpacityFactor(color, baseAlpha * 0.85)
      ..strokeWidth = (2.5 + 3.0 * fade) * (0.5 + 0.5 * safeConfig.intensity)
      ..blendMode = safeConfig.blendMode;
    canvas.drawCircle(origin, radius, _ringPaint);

    // Subtle soft fill inside the ring.
    _fillPaint
      ..color = ColorUtils.withOpacityFactor(color, baseAlpha * 0.16)
      ..blendMode = safeConfig.blendMode;
    canvas.drawCircle(origin, radius, _fillPaint);

    // Secondary trailing ring.
    if (eased > 0.15) {
      final innerT = ((eased - 0.15) / 0.85).clamp(0.0, 1.0);
      final innerRadius = math.max(1.0, maxRadius * 0.72 * innerT);
      final innerAlpha =
          ((1.0 - innerT) * safeConfig.opacity * 0.55).clamp(0.0, 1.0);
      _ringPaint
        ..color = ColorUtils.withOpacityFactor(
          ColorUtils.shiftLightness(color, 0.2),
          innerAlpha,
        )
        ..strokeWidth = 1.6;
      canvas.drawCircle(origin, innerRadius, _ringPaint);
    }
  }
}
