import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../core/motion_canvas_config.dart';
import '../../core/motion_canvas_painter.dart';
import '../../models/canvas_color.dart';
import '../../utilities/animation_utils.dart';
import '../../utilities/color_utils.dart';

/// Paints northern-lights-inspired flowing aurora ribbons with soft glow
/// and vertical luminance gradients.
class AuroraPainter extends MotionCanvasPainter {
  /// Creates an [AuroraPainter].
  AuroraPainter({
    required super.progressListenable,
    required super.config,
    super.interaction,
    super.interactionState,
    super.elapsedProvider,
  });

  final Path _ribbonPath = Path();
  final Paint _ribbonPaint = Paint()..style = PaintingStyle.fill;
  double _lastBlur = -1.0;

  @override
  void paintEffect(Canvas canvas, Size size, MotionCanvasConfig safeConfig) {
    final colors = ColorUtils.normalizePalette(safeConfig.colors, minCount: 3);
    final layerCount = safeConfig.performanceMode == MotionPerformanceMode.low
        ? 2
        : safeConfig.waveLayers.clamp(2, 5);

    final blur = AnimationUtils.effectiveBlur(
      safeConfig.blurRadius * 0.65,
      safeConfig.performanceMode,
    );
    if ((blur - _lastBlur).abs() > 0.1) {
      _ribbonPaint.maskFilter =
          blur > 0.5 ? ui.MaskFilter.blur(ui.BlurStyle.normal, blur) : null;
      _lastBlur = blur;
    }

    final t = progress * AnimationUtils.twoPi;
    final pointer = interactionState?.pointerPosition;
    final step =
        safeConfig.performanceMode == MotionPerformanceMode.low ? 18.0 : 10.0;
    final count = (size.width / step).ceil();

    for (var layer = 0; layer < layerCount; layer++) {
      final phase = layer * 1.65;
      final baseCenterY = size.height * (0.28 + layer * 0.12);
      final ribbonThickness =
          size.height * (0.22 + 0.12 * safeConfig.intensity);
      final amp = (safeConfig.waveAmplitude + 18.0) *
          (0.45 + 0.55 * safeConfig.intensity);

      _ribbonPath.reset();

      // Top edge of aurora curtain.
      for (var i = 0; i <= count; i++) {
        final x = math.min(size.width, i * step);
        final nx = x / size.width;
        final wave = math.sin(nx * 4.5 + t + phase) * amp +
            math.cos(nx * 8.2 - t * 1.4 + phase) * (amp * 0.45);
        var y = baseCenterY + wave - ribbonThickness * 0.5;

        if (pointer != null &&
            (interaction.enableTouch || interaction.enableMouse)) {
          final dist = (Offset(x, y) - pointer).distance;
          final radius = math.max(1.0, interaction.mouseInfluenceRadius * 1.5);
          if (dist < radius) {
            y += (1.0 - dist / radius) *
                interaction.touchStrength *
                24.0 *
                (interaction.repelOnTouch ? 1.0 : -1.0);
          }
        }

        if (i == 0) {
          _ribbonPath.moveTo(x, y);
        } else {
          _ribbonPath.lineTo(x, y);
        }
      }

      // Bottom edge of aurora curtain.
      for (var i = count; i >= 0; i--) {
        final x = math.min(size.width, i * step);
        final nx = x / size.width;
        final wave = math.sin(nx * 4.5 + t + phase + 0.5) * amp * 0.8 +
            math.sin(nx * 7.0 - t + phase) * (amp * 0.35);
        final y = baseCenterY + wave + ribbonThickness * 0.5;
        _ribbonPath.lineTo(x, y);
      }
      _ribbonPath.close();

      final colorA = colors[layer % colors.length];
      final colorB = colors[(layer + 1) % colors.length];
      final alpha = (safeConfig.opacity * (0.38 + 0.25 * safeConfig.intensity))
          .clamp(0.0, 1.0);

      _ribbonPaint
        ..shader = ui.Gradient.linear(
          Offset(0, baseCenterY - ribbonThickness),
          Offset(size.width * 0.25, baseCenterY + ribbonThickness),
          <Color>[
            colorA.withValues(alpha: 0.0),
            ColorUtils.withOpacityFactor(colorA, alpha),
            ColorUtils.withOpacityFactor(colorB, alpha * 0.85),
            colorB.withValues(alpha: 0.0),
          ],
          const <double>[0.0, 0.35, 0.7, 1.0],
        )
        ..blendMode = safeConfig.blendMode == BlendMode.srcOver
            ? BlendMode.plus
            : safeConfig.blendMode;

      canvas.drawPath(_ribbonPath, _ribbonPaint);
    }
  }
}
