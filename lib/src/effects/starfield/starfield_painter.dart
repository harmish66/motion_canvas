import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/motion_canvas_config.dart';
import '../../core/motion_canvas_painter.dart';
import '../../models/canvas_particle.dart';
import '../../utilities/animation_utils.dart';
import '../../utilities/color_utils.dart';

/// Paints a 3D perspective starfield with twinkling stars, depth-scaled
/// motion streaks, and interactive pointer steering.
class StarfieldPainter extends MotionCanvasPainter {
  /// Creates a [StarfieldPainter].
  StarfieldPainter({
    required super.progressListenable,
    required super.config,
    super.interaction,
    super.interactionState,
    super.elapsedProvider,
  });

  final List<CanvasParticle> _stars = <CanvasParticle>[];
  final Paint _starPaint = Paint()..style = PaintingStyle.fill;
  final Paint _streakPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  int _lastCount = -1;

  void _ensureStars(int count) {
    if (_lastCount == count && _stars.length == count) return;
    _stars.clear();
    final rng = math.Random(2026);
    for (var i = 0; i < count; i++) {
      _stars.add(
        CanvasParticle(
          // Normalized [-1, 1] radial coordinates around center.
          x: (rng.nextDouble() * 2.0) - 1.0,
          y: (rng.nextDouble() * 2.0) - 1.0,
          // Initial depth offset [0, 1].
          vx: rng.nextDouble(),
          vy: 0.0,
          radius: 0.9 + rng.nextDouble() * 1.8,
          opacity: 0.45 + rng.nextDouble() * 0.55,
          colorIndex: i,
          phase: rng.nextDouble() * AnimationUtils.twoPi,
          speedMultiplier: 0.7 + rng.nextDouble() * 0.6,
        ),
      );
    }
    _lastCount = count;
  }

  @override
  void paintEffect(Canvas canvas, Size size, MotionCanvasConfig safeConfig) {
    final colors = ColorUtils.normalizePalette(safeConfig.colors, minCount: 2);
    final count = AnimationUtils.effectiveCount(
      math.max(safeConfig.particleCount, 12),
      safeConfig.performanceMode,
    );
    _ensureStars(count);

    var centerX = size.width * 0.5;
    var centerY = size.height * 0.5;
    final pointer = interactionState?.pointerPosition;
    if (pointer != null &&
        (interaction.enableTouch || interaction.enableMouse)) {
      final offset = pointer - Offset(centerX, centerY);
      centerX += offset.dx * 0.12 * interaction.touchStrength;
      centerY += offset.dy * 0.12 * interaction.touchStrength;
    }

    final spread = math.max(size.width, size.height) * 0.55;
    final t = progress * AnimationUtils.twoPi;

    for (var i = 0; i < count; i++) {
      final star = _stars[i];
      // Seamless looping depth from 1.0 (far) -> 0.05 (near).
      var z = (star.vx - progress * star.speedMultiplier) % 1.0;
      if (z < 0) z += 1.0;
      final depth = 0.06 + z * 0.94;
      final prevDepth =
          (depth + 0.04 * (0.3 + safeConfig.intensity)).clamp(0.06, 1.0);

      final px = centerX + (star.x / depth) * spread;
      final py = centerY + (star.y / depth) * spread;

      if (px < -16 ||
          px > size.width + 16 ||
          py < -16 ||
          py > size.height + 16) {
        continue;
      }

      final twinkle = 0.7 + 0.3 * math.sin(t * 2.0 + star.phase);
      final nearFade = (1.0 - depth).clamp(0.15, 1.0);
      final alpha = (star.opacity * twinkle * nearFade * safeConfig.opacity)
          .clamp(0.0, 1.0);
      final color = ColorUtils.withOpacityFactor(
        colors[star.colorIndex % colors.length],
        alpha,
      );

      final radius = (star.radius * (1.4 - depth)).clamp(0.6, 4.0);

      if (safeConfig.intensity > 0.25) {
        final prevX = centerX + (star.x / prevDepth) * spread;
        final prevY = centerY + (star.y / prevDepth) * spread;
        _streakPaint
          ..color = color.withValues(alpha: alpha * 0.55)
          ..strokeWidth = radius * 0.9
          ..blendMode = safeConfig.blendMode;
        canvas.drawLine(Offset(prevX, prevY), Offset(px, py), _streakPaint);
      }

      _starPaint
        ..color = color
        ..blendMode = safeConfig.blendMode;
      canvas.drawCircle(Offset(px, py), radius, _starPaint);
    }
  }
}
