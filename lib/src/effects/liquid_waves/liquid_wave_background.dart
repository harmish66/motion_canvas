import 'package:flutter/widgets.dart';

import '../../core/motion_canvas_config.dart';
import '../../core/motion_canvas_controller.dart';
import '../../core/motion_canvas_widget.dart';
import '../../interactions/motion_interaction.dart';
import '../../models/canvas_color.dart';
import '../../utilities/color_utils.dart';

/// Dedicated widget for rendering layered animated [MotionEffect.liquidWaves].
class LiquidWaveBackground extends StatelessWidget {
  /// Creates a [LiquidWaveBackground].
  const LiquidWaveBackground({
    super.key,
    this.colors = ColorUtils.defaultPalette,
    this.duration = const Duration(seconds: 7),
    this.speed = 1.0,
    this.intensity = 0.75,
    this.opacity = 1.0,
    this.waveAmplitude = 32.0,
    this.waveFrequency = 1.5,
    this.waveLayers = 3,
    this.direction = MotionDirection.horizontal,
    this.backgroundColor,
    this.performanceMode = MotionPerformanceMode.auto,
    this.controller,
    this.interaction = const MotionInteraction(),
    this.child,
  });

  /// Wave layer colors.
  final List<Color> colors;

  /// Duration of one seamless wave cycle.
  final Duration duration;

  /// Playback speed multiplier.
  final double speed;

  /// Motion intensity in `[0.0, 1.0]`.
  final double intensity;

  /// Overall opacity in `[0.0, 1.0]`.
  final double opacity;

  /// Vertical wave height in logical pixels.
  final double waveAmplitude;

  /// Horizontal wave frequency multiplier.
  final double waveFrequency;

  /// Number of overlapping wave layers.
  final int waveLayers;

  /// Primary wave direction.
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
      effect: MotionEffect.liquidWaves,
      controller: controller,
      interaction: interaction,
      config: MotionCanvasConfig(
        colors: colors,
        animationDuration: duration,
        speed: speed,
        intensity: intensity,
        opacity: opacity,
        waveAmplitude: waveAmplitude,
        waveFrequency: waveFrequency,
        waveLayers: waveLayers,
        direction: direction,
        backgroundColor: backgroundColor,
        performanceMode: performanceMode,
      ),
      child: child,
    );
  }
}
