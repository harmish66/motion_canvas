import 'package:flutter/widgets.dart';

import '../../core/motion_canvas_config.dart';
import '../../core/motion_canvas_controller.dart';
import '../../core/motion_canvas_widget.dart';
import '../../interactions/motion_interaction.dart';
import '../../models/canvas_color.dart';

/// Dedicated widget for rendering northern-lights [MotionEffect.aurora].
class AuroraBackground extends StatelessWidget {
  /// Creates an [AuroraBackground].
  const AuroraBackground({
    super.key,
    this.colors = const <Color>[
      Color(0xFF2DD4BF),
      Color(0xFF34D399),
      Color(0xFF38BDF8),
      Color(0xFF0E7490),
    ],
    this.duration = const Duration(seconds: 9),
    this.speed = 1.0,
    this.intensity = 0.8,
    this.opacity = 1.0,
    this.blurRadius = 42.0,
    this.waveLayers = 3,
    this.backgroundColor = const Color(0xFF06131A),
    this.performanceMode = MotionPerformanceMode.auto,
    this.controller,
    this.interaction = const MotionInteraction(),
    this.child,
  });

  /// Aurora ribbon color palette.
  final List<Color> colors;

  /// Duration of one seamless cycle.
  final Duration duration;

  /// Playback speed multiplier.
  final double speed;

  /// Ribbon undulation and brightness intensity in `[0.0, 1.0]`.
  final double intensity;

  /// Overall opacity in `[0.0, 1.0]`.
  final double opacity;

  /// Soft glow blur radius in logical pixels.
  final double blurRadius;

  /// Number of flowing aurora layers.
  final int waveLayers;

  /// Background fill color behind the aurora.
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
      effect: MotionEffect.aurora,
      controller: controller,
      interaction: interaction,
      config: MotionCanvasConfig(
        colors: colors,
        animationDuration: duration,
        speed: speed,
        intensity: intensity,
        opacity: opacity,
        blurRadius: blurRadius,
        waveLayers: waveLayers,
        backgroundColor: backgroundColor,
        performanceMode: performanceMode,
      ),
      child: child,
    );
  }
}
