import 'package:flutter/widgets.dart';

import '../../core/motion_canvas_config.dart';
import '../../core/motion_canvas_controller.dart';
import '../../core/motion_canvas_widget.dart';
import '../../interactions/motion_interaction.dart';
import '../../models/canvas_color.dart';
import '../../utilities/color_utils.dart';

/// Dedicated widget for rendering an interactive [MotionEffect.particleField].
class ParticleFieldBackground extends StatelessWidget {
  /// Creates a [ParticleFieldBackground].
  const ParticleFieldBackground({
    super.key,
    this.colors = ColorUtils.defaultPalette,
    this.duration = const Duration(seconds: 12),
    this.speed = 1.0,
    this.intensity = 0.75,
    this.opacity = 1.0,
    this.particleCount = 45,
    this.connectionDistance = 120.0,
    this.direction = MotionDirection.diagonal,
    this.backgroundColor,
    this.performanceMode = MotionPerformanceMode.auto,
    this.controller,
    this.interaction = const MotionInteraction(),
    this.child,
  });

  /// Particle and connection line colors.
  final List<Color> colors;

  /// Duration of one seamless drift cycle.
  final Duration duration;

  /// Playback speed multiplier.
  final double speed;

  /// Drift and line brightness intensity in `[0.0, 1.0]`.
  final double intensity;

  /// Overall opacity in `[0.0, 1.0]`.
  final double opacity;

  /// Number of particles rendered.
  final int particleCount;

  /// Maximum distance in logical pixels to draw connecting lines.
  final double connectionDistance;

  /// Primary drift direction.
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
      effect: MotionEffect.particleField,
      controller: controller,
      interaction: interaction,
      config: MotionCanvasConfig(
        colors: colors,
        animationDuration: duration,
        speed: speed,
        intensity: intensity,
        opacity: opacity,
        particleCount: particleCount,
        connectionDistance: connectionDistance,
        direction: direction,
        backgroundColor: backgroundColor,
        performanceMode: performanceMode,
      ),
      child: child,
    );
  }
}
