import 'package:flutter/widgets.dart';

import '../../core/motion_canvas_config.dart';
import '../../core/motion_canvas_controller.dart';
import '../../core/motion_canvas_widget.dart';
import '../../interactions/motion_interaction.dart';
import '../../models/canvas_color.dart';
import '../../utilities/color_utils.dart';

/// Dedicated widget for rendering organic [MotionEffect.floatingBlobs].
class FloatingBlobsBackground extends StatelessWidget {
  /// Creates a [FloatingBlobsBackground].
  const FloatingBlobsBackground({
    super.key,
    this.colors = ColorUtils.defaultPalette,
    this.duration = const Duration(seconds: 10),
    this.speed = 1.0,
    this.intensity = 0.75,
    this.opacity = 1.0,
    this.shapeSize = 140.0,
    this.blurRadius = 36.0,
    this.blobCount = 6,
    this.direction = MotionDirection.random,
    this.backgroundColor,
    this.performanceMode = MotionPerformanceMode.auto,
    this.controller,
    this.interaction = const MotionInteraction(),
    this.child,
  });

  /// Blob palette colors.
  final List<Color> colors;

  /// Duration of one seamless cycle.
  final Duration duration;

  /// Playback speed multiplier.
  final double speed;

  /// Motion and morphing intensity in `[0.0, 1.0]`.
  final double intensity;

  /// Overall opacity in `[0.0, 1.0]`.
  final double opacity;

  /// Base blob diameter in logical pixels.
  final double shapeSize;

  /// Outer glow blur radius in logical pixels.
  final double blurRadius;

  /// Number of floating blobs.
  final int blobCount;

  /// Movement pattern preset.
  final MotionDirection direction;

  /// Optional solid background fill.
  final Color? backgroundColor;

  /// Performance tier preset.
  final MotionPerformanceMode performanceMode;

  /// Optional programmatic controller.
  final MotionCanvasController? controller;

  /// Optional interaction settings.
  final MotionInteraction interaction;

  /// Optional foreground widget.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return MotionCanvas(
      effect: MotionEffect.floatingBlobs,
      controller: controller,
      interaction: interaction,
      config: MotionCanvasConfig(
        colors: colors,
        animationDuration: duration,
        speed: speed,
        intensity: intensity,
        opacity: opacity,
        shapeSize: shapeSize,
        blurRadius: blurRadius,
        particleCount: blobCount * 8,
        direction: direction,
        backgroundColor: backgroundColor,
        performanceMode: performanceMode,
      ),
      child: child,
    );
  }
}
