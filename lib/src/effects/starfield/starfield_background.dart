import 'package:flutter/widgets.dart';

import '../../core/motion_canvas_config.dart';
import '../../core/motion_canvas_controller.dart';
import '../../core/motion_canvas_widget.dart';
import '../../interactions/motion_interaction.dart';
import '../../models/canvas_color.dart';

/// Dedicated widget for rendering a 3D perspective [MotionEffect.starfield].
class StarfieldBackground extends StatelessWidget {
  /// Creates a [StarfieldBackground].
  const StarfieldBackground({
    super.key,
    this.colors = const <Color>[
      Color(0xFFE2E8F0),
      Color(0xFF38BDF8),
      Color(0xFF2DD4BF),
    ],
    this.duration = const Duration(seconds: 10),
    this.speed = 1.0,
    this.intensity = 0.75,
    this.opacity = 1.0,
    this.starCount = 80,
    this.backgroundColor = const Color(0xFF050814),
    this.performanceMode = MotionPerformanceMode.auto,
    this.controller,
    this.interaction = const MotionInteraction(),
    this.child,
  });

  /// Star and streak color palette.
  final List<Color> colors;

  /// Duration of one seamless warp cycle.
  final Duration duration;

  /// Playback speed multiplier.
  final double speed;

  /// Motion streak and brightness intensity in `[0.0, 1.0]`.
  final double intensity;

  /// Overall opacity in `[0.0, 1.0]`.
  final double opacity;

  /// Number of stars rendered.
  final int starCount;

  /// Background fill color behind the starfield.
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
      effect: MotionEffect.starfield,
      controller: controller,
      interaction: interaction,
      config: MotionCanvasConfig(
        colors: colors,
        animationDuration: duration,
        speed: speed,
        intensity: intensity,
        opacity: opacity,
        particleCount: starCount,
        backgroundColor: backgroundColor,
        performanceMode: performanceMode,
      ),
      child: child,
    );
  }
}
