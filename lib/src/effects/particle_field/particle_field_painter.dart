import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/motion_canvas_config.dart';
import '../../core/motion_canvas_painter.dart';
import '../../models/canvas_particle.dart';
import '../../utilities/animation_utils.dart';
import '../../utilities/color_utils.dart';

/// Paints an interactive particle field with configurable particle count,
/// size, randomized periodic drift, connecting lines, and touch/mouse physics.
class ParticleFieldPainter extends MotionCanvasPainter {
  /// Creates a [ParticleFieldPainter].
  ParticleFieldPainter({
    required super.progressListenable,
    required super.config,
    super.interaction,
    super.interactionState,
    super.elapsedProvider,
  });

  final List<CanvasParticle> _particles = <CanvasParticle>[];
  final List<Offset> _computedPositions = <Offset>[];
  final Paint _dotPaint = Paint()..style = PaintingStyle.fill;
  final Paint _linePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0;

  int _lastCount = -1;

  void _ensureParticles(int count) {
    if (_lastCount == count && _particles.length == count) return;
    _particles.clear();
    _computedPositions.clear();
    final rng = math.Random(1337);
    for (var i = 0; i < count; i++) {
      _particles.add(
        CanvasParticle(
          x: rng.nextDouble(),
          y: rng.nextDouble(),
          vx: (rng.nextDouble() - 0.5) * 0.18,
          vy: (rng.nextDouble() - 0.5) * 0.18,
          radius: 1.8 + rng.nextDouble() * 2.8,
          opacity: 0.4 + rng.nextDouble() * 0.55,
          colorIndex: i,
          phase: rng.nextDouble() * AnimationUtils.twoPi,
          speedMultiplier: 0.6 + rng.nextDouble() * 0.8,
        ),
      );
      _computedPositions.add(Offset.zero);
    }
    _lastCount = count;
  }

  @override
  void paintEffect(Canvas canvas, Size size, MotionCanvasConfig safeConfig) {
    final colors = ColorUtils.normalizePalette(safeConfig.colors, minCount: 2);
    final count = AnimationUtils.effectiveCount(
      safeConfig.particleCount,
      safeConfig.performanceMode,
    );
    if (count == 0) return;

    _ensureParticles(count);

    final t = progress * AnimationUtils.twoPi;
    final dirVec =
        AnimationUtils.directionVector(safeConfig.direction, progress);
    final pointer = interactionState?.pointerPosition;
    final hasPointer =
        pointer != null && (interaction.enableTouch || interaction.enableMouse);
    final influenceRadius = math.max(1.0, interaction.mouseInfluenceRadius);
    final sizeScale = (safeConfig.shapeSize / 140.0).clamp(0.4, 2.5);

    // 1. Compute all particle positions in-place without allocating.
    for (var i = 0; i < count; i++) {
      final p = _particles[i];
      final angle = t * p.speedMultiplier + p.phase;
      var nx = (p.x +
              p.vx * math.sin(angle) +
              dirVec.dx * 0.05 * safeConfig.intensity) %
          1.0;
      var ny = (p.y +
              p.vy * math.cos(angle) +
              dirVec.dy * 0.05 * safeConfig.intensity) %
          1.0;
      if (nx < 0) nx += 1.0;
      if (ny < 0) ny += 1.0;

      var pos = Offset(nx * size.width, ny * size.height);

      if (hasPointer) {
        final delta = pointer - pos;
        final dist = delta.distance;
        if (dist < influenceRadius && dist > 0.001) {
          final pull = (1.0 - dist / influenceRadius) *
              interaction.touchStrength *
              0.42 *
              (interaction.repelOnTouch ? -1.0 : 1.0);
          pos += delta * pull;
        }
      }

      _computedPositions[i] = pos;
    }

    // 2. Draw connecting lines when connectionDistance > 0.
    final maxDist = safeConfig.connectionDistance;
    if (maxDist > 0.5 && count > 1) {
      final maxDistSq = maxDist * maxDist;
      _linePaint.blendMode = safeConfig.blendMode;

      for (var i = 0; i < count; i++) {
        final a = _computedPositions[i];
        final baseColor = colors[_particles[i].colorIndex % colors.length];
        for (var j = i + 1; j < count; j++) {
          final b = _computedPositions[j];
          final dx = a.dx - b.dx;
          final dy = a.dy - b.dy;
          final distSq = dx * dx + dy * dy;
          if (distSq < maxDistSq) {
            final dist = math.sqrt(distSq);
            final lineAlpha = ((1.0 - dist / maxDist) *
                    0.45 *
                    safeConfig.opacity *
                    safeConfig.intensity)
                .clamp(0.0, 1.0);
            if (lineAlpha > 0.01) {
              _linePaint.color =
                  ColorUtils.withOpacityFactor(baseColor, lineAlpha);
              canvas.drawLine(a, b, _linePaint);
            }
          }
        }
      }
    }

    // 3. Draw particles.
    _dotPaint.blendMode = safeConfig.blendMode;
    for (var i = 0; i < count; i++) {
      final p = _particles[i];
      final color = colors[p.colorIndex % colors.length];
      final dotAlpha = (p.opacity * safeConfig.opacity).clamp(0.0, 1.0);
      _dotPaint.color = ColorUtils.withOpacityFactor(color, dotAlpha);
      canvas.drawCircle(_computedPositions[i], p.radius * sizeScale, _dotPaint);
    }
  }
}
