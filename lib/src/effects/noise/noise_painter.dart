import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../core/motion_canvas_config.dart';
import '../../core/motion_canvas_painter.dart';
import '../../models/canvas_color.dart';
import '../../utilities/color_utils.dart';

/// Paints a subtle animated noise and film-grain overlay without requiring
/// external image assets or custom shader files.
class NoisePainter extends MotionCanvasPainter {
  /// Creates a [NoisePainter].
  NoisePainter({
    required super.progressListenable,
    required super.config,
    super.interaction,
    super.interactionState,
    super.elapsedProvider,
  });

  final Paint _lightGrainPaint = Paint()
    ..style = PaintingStyle.fill
    ..strokeCap = StrokeCap.square;

  final Paint _darkGrainPaint = Paint()
    ..style = PaintingStyle.fill
    ..strokeCap = StrokeCap.square;

  final List<Offset> _lightPoints = <Offset>[];
  final List<Offset> _darkPoints = <Offset>[];

  static final List<double> _normalizedSeeds = _generateSeeds(1800);

  static List<double> _generateSeeds(int count) {
    final rng = math.Random(9001);
    return List<double>.generate(count * 2, (_) => rng.nextDouble(),
        growable: false);
  }

  @override
  void paintEffect(Canvas canvas, Size size, MotionCanvasConfig safeConfig) {
    final strength = safeConfig.noiseIntensity * safeConfig.intensity;
    if (strength <= 0.005) return;

    final colors = ColorUtils.normalizePalette(safeConfig.colors, minCount: 2);
    final baseCount =
        safeConfig.performanceMode == MotionPerformanceMode.low ? 300 : 850;
    final pointCount =
        (baseCount * (0.4 + 0.6 * strength)).round().clamp(60, 900);

    final shiftX = (progress * 7.0) % 1.0;
    final shiftY = (progress * 11.0) % 1.0;

    _lightPoints.clear();
    _darkPoints.clear();

    for (var i = 0; i < pointCount; i++) {
      final sx = (_normalizedSeeds[i * 2] + shiftX) % 1.0;
      final sy = (_normalizedSeeds[i * 2 + 1] + shiftY) % 1.0;
      final pt = Offset(sx * size.width, sy * size.height);
      if (i.isEven) {
        _lightPoints.add(pt);
      } else {
        _darkPoints.add(pt);
      }
    }

    final alpha = (strength * safeConfig.opacity * 0.35).clamp(0.0, 0.65);
    final strokeSize = safeConfig.enableGrain ? 1.4 : 2.2;

    _lightGrainPaint
      ..color = ColorUtils.withOpacityFactor(
        ColorUtils.shiftLightness(colors.first, 0.55),
        alpha,
      )
      ..strokeWidth = strokeSize
      ..blendMode = safeConfig.blendMode;

    _darkGrainPaint
      ..color = ColorUtils.withOpacityFactor(
        ColorUtils.shiftLightness(colors.last, -0.55),
        alpha * 0.85,
      )
      ..strokeWidth = strokeSize
      ..blendMode = safeConfig.blendMode;

    if (_lightPoints.isNotEmpty) {
      canvas.drawPoints(ui.PointMode.points, _lightPoints, _lightGrainPaint);
    }
    if (_darkPoints.isNotEmpty) {
      canvas.drawPoints(ui.PointMode.points, _darkPoints, _darkGrainPaint);
    }
  }
}
