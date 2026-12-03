import 'package:flutter/widgets.dart';

import '../../core/motion_canvas_config.dart';
import '../../core/motion_canvas_controller.dart';
import '../../core/motion_canvas_widget.dart';
import '../../interactions/motion_interaction.dart';
import '../../models/canvas_color.dart';
import '../../utilities/color_utils.dart';

/// Dedicated widget for rendering an animated [MotionEffect.meshGradient].
class MeshGradientBackground extends StatelessWidget {
  /// Creates a [MeshGradientBackground].
  const MeshGradientBackground({
    super.key,
    this.colors = ColorUtils.defaultPalette,
    this.gradientStops,
    this.duration = const Duration(seconds: 8),
    this.speed = 1.0,
    this.intensity = 0.75,
    this.opacity = 1.0,
    this.direction = MotionDirection.diagonal,
    this.backgroundColor,
    this.performanceMode = MotionPerformanceMode.auto,
    this.controller,
    this.interaction = const MotionInteraction(),
    this.child,
  });

  /// Palette of colors used for the mesh nodes.
  final List<Color> colors;

  /// Optional normalized positions in `[0.0, 1.0]` for mesh nodes.
  final List<Offset>? gradientStops;

  /// Duration of one seamless animation cycle.
  final Duration duration;

  /// Playback speed multiplier.
  final double speed;

  /// Motion and glow intensity in `[0.0, 1.0]`.
  final double intensity;

  /// Overall effect opacity in `[0.0, 1.0]`.
  final double opacity;

  /// Primary drift direction.
  final MotionDirection direction;

  /// Optional solid background color.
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
      effect: MotionEffect.meshGradient,
      controller: controller,
      interaction: interaction,
      config: MotionCanvasConfig(
        colors: colors,
        gradientStops: gradientStops,
        animationDuration: duration,
        speed: speed,
        intensity: intensity,
        opacity: opacity,
        direction: direction,
        backgroundColor: backgroundColor,
        performanceMode: performanceMode,
      ),
      child: child,
    );
  }
}
