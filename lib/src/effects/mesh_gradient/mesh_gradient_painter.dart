import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../core/motion_canvas_config.dart';
import '../../core/motion_canvas_painter.dart';
import '../../models/canvas_color.dart';
import '../../utilities/animation_utils.dart';
import '../../utilities/color_utils.dart';

/// Paints a smooth, seamlessly looping multi-node animated mesh gradient.
class MeshGradientPainter extends MotionCanvasPainter {
  /// Creates a [MeshGradientPainter].
  MeshGradientPainter({
    required super.progressListenable,
    required super.config,
    super.interaction,
    super.interactionState,
    super.elapsedProvider,
  });

  final Paint _basePaint = Paint();
  final Paint _nodePaint = Paint();

  static const List<Offset> _defaultStops = <Offset>[
    Offset(0.20, 0.25),
    Offset(0.82, 0.22),
    Offset(0.75, 0.80),
    Offset(0.22, 0.78),
    Offset(0.50, 0.50),
  ];

  @override
  void paintEffect(Canvas canvas, Size size, MotionCanvasConfig safeConfig) {
    final colors = ColorUtils.normalizePalette(safeConfig.colors, minCount: 3);
    final t = safeConfig.curve.transform(progress.clamp(0.0, 1.0));
    final dirVec =
        AnimationUtils.directionVector(safeConfig.direction, progress);
    final intensity = safeConfig.intensity;
    final opacity = safeConfig.opacity;

    // 1. Base gradient backdrop that shifts subtly over the cycle.
    final baseShift = 0.25 * intensity;
    final baseStart = Color.lerp(
          colors[0],
          colors[1 % colors.length],
          AnimationUtils.periodicUnit(progress, phase: 0.4),
        ) ??
        colors[0];
    final baseEnd = Color.lerp(
          colors.last,
          colors[(colors.length - 2).clamp(0, colors.length - 1)],
          AnimationUtils.periodicUnit(progress, phase: 2.1),
        ) ??
        colors.last;

    final rect = Offset.zero & size;
    _basePaint
      ..shader = ui.Gradient.linear(
        Offset(
          size.width * (0.1 + dirVec.dx * baseShift),
          size.height * (0.1 + dirVec.dy * baseShift),
        ),
        Offset(
          size.width * (0.9 - dirVec.dx * baseShift),
          size.height * (0.9 - dirVec.dy * baseShift),
        ),
        <Color>[
          ColorUtils.withOpacityFactor(baseStart, opacity),
          ColorUtils.withOpacityFactor(baseEnd, opacity),
        ],
      )
      ..blendMode = safeConfig.blendMode;
    canvas.drawRect(rect, _basePaint);

    // 2. Orbiting radial mesh nodes.
    final stops = (safeConfig.gradientStops != null &&
            safeConfig.gradientStops!.isNotEmpty)
        ? safeConfig.gradientStops!
        : _defaultStops;

    final nodeCount = safeConfig.performanceMode == MotionPerformanceMode.low
        ? math.min(3, math.max(colors.length, 3))
        : math.max(colors.length, stops.length).clamp(3, 6);

    final shortestSide = size.shortestSide;
    final longestSide = size.longestSide;
    final pointer = interactionState?.pointerPosition;

    for (var i = 0; i < nodeCount; i++) {
      final anchor = stops[i % stops.length];
      final phase = (i / nodeCount) * AnimationUtils.twoPi;
      final orbitRadiusX = 0.16 * intensity * (1.0 + (i.isEven ? 0.2 : -0.1));
      final orbitRadiusY = 0.16 * intensity * (1.0 + (i.isOdd ? 0.2 : -0.1));

      final nx = anchor.dx +
          orbitRadiusX *
              AnimationUtils.periodicCos(t, cycles: 1.0, phase: phase) +
          dirVec.dx * 0.06 * intensity;
      final ny = anchor.dy +
          orbitRadiusY *
              AnimationUtils.periodicSin(t, cycles: 1.0, phase: phase + 0.8) +
          dirVec.dy * 0.06 * intensity;

      var center = Offset(nx * size.width, ny * size.height);

      // Subtle pointer attraction/repulsion if interactive.
      if (pointer != null &&
          (interaction.enableTouch || interaction.enableMouse)) {
        final delta = pointer - center;
        final dist = delta.distance;
        final maxDist = math.max(1.0, interaction.mouseInfluenceRadius * 2.2);
        if (dist < maxDist && dist > 0.001) {
          final factor = (1.0 - dist / maxDist) *
              interaction.touchStrength *
              0.28 *
              (interaction.repelOnTouch ? -1.0 : 1.0);
          center += delta * factor;
        }
      }

      final radius = (longestSide * 0.55 + shortestSide * 0.25) *
          (0.75 + 0.25 * intensity);
      final colorA = colors[i % colors.length];
      final colorB = colors[(i + 1) % colors.length];
      final blended = Color.lerp(
            colorA,
            colorB,
            AnimationUtils.periodicUnit(progress, phase: phase),
          ) ??
          colorA;

      final nodeColor = ColorUtils.withOpacityFactor(
        blended,
        opacity * (0.55 + 0.25 * intensity),
      );

      _nodePaint
        ..shader = ui.Gradient.radial(
          center,
          radius,
          <Color>[
            nodeColor,
            nodeColor.withValues(alpha: 0.0),
          ],
          const <double>[0.0, 1.0],
        )
        ..blendMode = BlendMode.srcOver;

      canvas.drawCircle(center, radius, _nodePaint);
    }
  }
}
