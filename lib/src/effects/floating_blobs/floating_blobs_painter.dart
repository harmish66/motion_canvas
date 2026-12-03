import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../core/motion_canvas_config.dart';
import '../../core/motion_canvas_painter.dart';
import '../../models/canvas_particle.dart';
import '../../utilities/animation_utils.dart';
import '../../utilities/color_utils.dart';

/// Paints organic, softly glowing floating blob shapes with smooth morphing
/// and directional drift.
class FloatingBlobsPainter extends MotionCanvasPainter {
  /// Creates a [FloatingBlobsPainter].
  FloatingBlobsPainter({
    required super.progressListenable,
    required super.config,
    super.interaction,
    super.interactionState,
    super.elapsedProvider,
    this.blobCount,
  });

  /// Optional explicit blob count. When `null`, derived from
  /// [MotionCanvasConfig.particleCount].
  final int? blobCount;

  final List<CanvasParticle> _blobs = <CanvasParticle>[];
  final Path _blobPath = Path();
  final Paint _blobPaint = Paint()..style = PaintingStyle.fill;
  final Paint _glowPaint = Paint()..style = PaintingStyle.fill;

  int _lastCount = -1;
  double _lastBlur = -1.0;

  void _ensureBlobs(int count) {
    if (_lastCount == count && _blobs.length == count) return;
    _blobs.clear();
    final rng = math.Random(42);
    for (var i = 0; i < count; i++) {
      _blobs.add(
        CanvasParticle(
          x: 0.15 + rng.nextDouble() * 0.7,
          y: 0.15 + rng.nextDouble() * 0.7,
          vx: (rng.nextDouble() - 0.5) * 0.25,
          vy: (rng.nextDouble() - 0.5) * 0.25,
          radius: 0.7 + rng.nextDouble() * 0.6,
          opacity: 0.55 + rng.nextDouble() * 0.35,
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
    final rawCount =
        blobCount ?? (safeConfig.particleCount / 8).round().clamp(3, 10);
    final count =
        AnimationUtils.effectiveCount(rawCount, safeConfig.performanceMode);
    _ensureBlobs(count);

    final blur = AnimationUtils.effectiveBlur(
      safeConfig.blurRadius * 0.55,
      safeConfig.performanceMode,
    );
    if ((blur - _lastBlur).abs() > 0.1) {
      _glowPaint.maskFilter =
          blur > 0.5 ? ui.MaskFilter.blur(ui.BlurStyle.normal, blur) : null;
      _lastBlur = blur;
    }

    final dirVec =
        AnimationUtils.directionVector(safeConfig.direction, progress);
    final pointer = interactionState?.pointerPosition;
    final t = progress * AnimationUtils.twoPi;

    for (var i = 0; i < _blobs.length; i++) {
      final blob = _blobs[i];
      final angle = t + blob.phase;

      final nx = (blob.x +
              math.cos(angle) * 0.14 * safeConfig.intensity +
              dirVec.dx * 0.08 * safeConfig.intensity)
          .clamp(0.05, 0.95);
      final ny = (blob.y +
              math.sin(angle * 0.9 + 0.7) * 0.14 * safeConfig.intensity +
              dirVec.dy * 0.08 * safeConfig.intensity)
          .clamp(0.05, 0.95);

      var center = Offset(nx * size.width, ny * size.height);

      if (pointer != null &&
          (interaction.enableTouch || interaction.enableMouse)) {
        final delta = pointer - center;
        final dist = delta.distance;
        final maxDist = math.max(1.0, interaction.mouseInfluenceRadius * 1.8);
        if (dist < maxDist && dist > 0.001) {
          final force = (1.0 - dist / maxDist) *
              interaction.touchStrength *
              0.25 *
              (interaction.repelOnTouch ? -1.0 : 1.0);
          center += delta * force;
        }
      }

      final baseRadius = safeConfig.shapeSize * 0.5 * blob.radius;
      _buildOrganicBlobPath(center, baseRadius, angle, safeConfig.intensity);

      final color = colors[blob.colorIndex % colors.length];
      final effectiveOpacity =
          (blob.opacity * safeConfig.opacity).clamp(0.0, 1.0);

      // Soft outer glow pass.
      if (blur > 0.5) {
        _glowPaint
          ..color = ColorUtils.withOpacityFactor(color, effectiveOpacity * 0.45)
          ..blendMode = safeConfig.blendMode;
        canvas.drawPath(_blobPath, _glowPaint);
      }

      // Main radial-shaded blob body.
      _blobPaint
        ..shader = ui.Gradient.radial(
          center - Offset(baseRadius * 0.25, baseRadius * 0.25),
          baseRadius * 1.3,
          <Color>[
            ColorUtils.withOpacityFactor(
              ColorUtils.shiftLightness(color, 0.2),
              effectiveOpacity,
            ),
            ColorUtils.withOpacityFactor(color, effectiveOpacity * 0.85),
          ],
        )
        ..blendMode = safeConfig.blendMode;
      canvas.drawPath(_blobPath, _blobPaint);
    }
  }

  void _buildOrganicBlobPath(
    Offset center,
    double radius,
    double angle,
    double intensity,
  ) {
    const segments = 16;
    final wobble = 0.16 * intensity;
    _blobPath.reset();

    for (var i = 0; i <= segments; i++) {
      final theta = (i / segments) * AnimationUtils.twoPi;
      final harmonic = 1.0 +
          wobble * math.sin(3 * theta + angle) +
          wobble * 0.5 * math.cos(2 * theta - angle * 1.3);
      final r = radius * harmonic;
      final px = center.dx + math.cos(theta) * r;
      final py = center.dy + math.sin(theta) * r;
      if (i == 0) {
        _blobPath.moveTo(px, py);
      } else {
        _blobPath.lineTo(px, py);
      }
    }
    _blobPath.close();
  }
}
