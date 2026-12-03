import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../core/motion_canvas_config.dart';
import '../../core/motion_canvas_painter.dart';
import '../../models/canvas_color.dart';
import '../../utilities/animation_utils.dart';
import '../../utilities/color_utils.dart';

/// Paints layered, smoothly flowing liquid waves with configurable amplitude,
/// frequency, direction, and interactive pointer wake.
class LiquidWavesPainter extends MotionCanvasPainter {
  /// Creates a [LiquidWavesPainter].
  LiquidWavesPainter({
    required super.progressListenable,
    required super.config,
    super.interaction,
    super.interactionState,
    super.elapsedProvider,
  });

  final Path _wavePath = Path();
  final Paint _wavePaint = Paint()..style = PaintingStyle.fill;

  @override
  void paintEffect(Canvas canvas, Size size, MotionCanvasConfig safeConfig) {
    final colors = ColorUtils.normalizePalette(safeConfig.colors, minCount: 2);
    final layerCount = safeConfig.performanceMode == MotionPerformanceMode.low
        ? math.min(2, safeConfig.waveLayers)
        : safeConfig.waveLayers;

    final amplitude =
        safeConfig.waveAmplitude * (0.35 + 0.65 * safeConfig.intensity);
    final frequency = safeConfig.waveFrequency;
    final opacity = safeConfig.opacity;
    final pointer = interactionState?.pointerPosition;
    final isHorizontalFlip = safeConfig.direction == MotionDirection.vertical;

    final step =
        safeConfig.performanceMode == MotionPerformanceMode.low ? 14.0 : 8.0;

    for (var layer = 0; layer < layerCount; layer++) {
      final layerRatio = layerCount == 1 ? 0.5 : layer / (layerCount - 1);
      final baseHeight = size.height * (0.42 + layerRatio * 0.28);
      final phase = layer * 1.35;
      final speedFactor = (layer.isEven ? 1.0 : -1.0) * (1.0 + layer * 0.25);
      final wavePhase = progress * AnimationUtils.twoPi * speedFactor + phase;

      final color = colors[layer % colors.length];
      final layerOpacity =
          (opacity * (0.45 + 0.4 * (1.0 - layerRatio))).clamp(0.0, 1.0);
      final topColor = ColorUtils.withOpacityFactor(color, layerOpacity);
      final bottomColor = ColorUtils.withOpacityFactor(
        ColorUtils.shiftLightness(color, -0.25),
        (layerOpacity * 0.85).clamp(0.0, 1.0),
      );

      _wavePath.reset();
      _wavePath.moveTo(0, size.height);

      final count = (size.width / step).ceil();
      for (var i = 0; i <= count; i++) {
        final x = math.min(size.width, i * step);
        final nx = x / size.width;

        final primary =
            math.sin(nx * AnimationUtils.twoPi * frequency + wavePhase);
        final secondary = 0.45 *
            math.cos(
                nx * AnimationUtils.twoPi * frequency * 1.7 - wavePhase * 0.8);

        var y = baseHeight + (primary + secondary) * amplitude;

        if (isHorizontalFlip) {
          y += math.sin(progress * AnimationUtils.twoPi + layer) *
              amplitude *
              0.4;
        }

        if (pointer != null &&
            (interaction.enableTouch || interaction.enableMouse)) {
          final dx = x - pointer.dx;
          final dy = y - pointer.dy;
          final dist = math.sqrt(dx * dx + dy * dy);
          final radius = math.max(1.0, interaction.mouseInfluenceRadius);
          if (dist < radius) {
            final push = (1.0 - dist / radius) *
                interaction.touchStrength *
                amplitude *
                0.9 *
                (interaction.repelOnTouch ? 1.0 : -1.0);
            y += push;
          }
        }

        _wavePath.lineTo(x, y);
      }

      _wavePath
        ..lineTo(size.width, size.height)
        ..close();

      _wavePaint
        ..shader = ui.Gradient.linear(
          Offset(0, baseHeight - amplitude),
          Offset(0, size.height),
          <Color>[topColor, bottomColor],
        )
        ..blendMode = safeConfig.blendMode;

      canvas.drawPath(_wavePath, _wavePaint);
    }
  }
}
