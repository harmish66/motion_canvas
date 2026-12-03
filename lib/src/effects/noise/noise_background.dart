import 'package:flutter/widgets.dart';

import '../../core/motion_canvas_config.dart';
import '../../core/motion_canvas_controller.dart';
import '../../core/motion_canvas_widget.dart';
import '../../interactions/motion_interaction.dart';
import '../../models/canvas_color.dart';
import '../../utilities/color_utils.dart';

/// Dedicated widget for rendering an animated [MotionEffect.noise] texture.
class NoiseBackground extends StatelessWidget {
  /// Creates a [NoiseBackground].
  const NoiseBackground({
    super.key,
    this.colors = ColorUtils.defaultPalette,
    this.duration = const Duration(seconds: 4),
    this.speed = 1.0,
    this.noiseIntensity = 0.2,
    this.opacity = 1.0,
    this.enableGrain = true,
    this.backgroundColor,
    this.performanceMode = MotionPerformanceMode.auto,
    this.controller,
    this.child,
  });

  /// Grain tint colors.
  final List<Color> colors;

  /// Animation cycle duration.
  final Duration duration;

  /// Playback speed multiplier.
  final double speed;

  /// Noise strength in `[0.0, 1.0]`.
  final double noiseIntensity;

  /// Overall opacity in `[0.0, 1.0]`.
  final double opacity;

  /// Whether to use fine-grain speckles.
  final bool enableGrain;

  /// Optional solid background fill.
  final Color? backgroundColor;

  /// Performance tier preset.
  final MotionPerformanceMode performanceMode;

  /// Optional programmatic controller.
  final MotionCanvasController? controller;

  /// Optional foreground widget.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return MotionCanvas(
      effect: MotionEffect.noise,
      controller: controller,
      interaction: MotionInteraction.none,
      config: MotionCanvasConfig(
        colors: colors,
        animationDuration: duration,
        speed: speed,
        noiseIntensity: noiseIntensity,
        opacity: opacity,
        enableGrain: enableGrain,
        backgroundColor: backgroundColor,
        performanceMode: performanceMode,
      ),
      child: child,
    );
  }
}
