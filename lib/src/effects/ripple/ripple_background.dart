import 'package:flutter/widgets.dart';

import '../../core/motion_canvas_config.dart';
import '../../core/motion_canvas_controller.dart';
import '../../core/motion_canvas_widget.dart';
import '../../interactions/motion_interaction.dart';
import '../../models/canvas_color.dart';
import '../../utilities/color_utils.dart';

/// Dedicated widget for rendering interactive [MotionEffect.ripple].
class RippleBackground extends StatelessWidget {
  /// Creates a [RippleBackground].
  const RippleBackground({
    super.key,
    this.colors = ColorUtils.defaultPalette,
    this.rippleRadius = 180.0,
    this.rippleDuration = const Duration(milliseconds: 900),
    this.intensity = 0.8,
    this.opacity = 1.0,
    this.backgroundColor,
    this.performanceMode = MotionPerformanceMode.auto,
    this.controller,
    this.interaction = const MotionInteraction(enableRippleOnTap: true),
    this.child,
  });

  /// Ripple ring colors.
  final List<Color> colors;

  /// Maximum ripple expansion radius in logical pixels.
  final double rippleRadius;

  /// Lifetime of a single ripple expansion.
  final Duration rippleDuration;

  /// Ripple stroke and fill intensity in `[0.0, 1.0]`.
  final double intensity;

  /// Overall opacity in `[0.0, 1.0]`.
  final double opacity;

  /// Optional solid background fill.
  final Color? backgroundColor;

  /// Performance tier preset.
  final MotionPerformanceMode performanceMode;

  /// Optional programmatic controller.
  final MotionCanvasController? controller;

  /// Interaction settings (touch ripple is enabled by default).
  final MotionInteraction interaction;

  /// Optional foreground widget.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return MotionCanvas(
      effect: MotionEffect.ripple,
      controller: controller,
      interaction: interaction,
      config: MotionCanvasConfig(
        colors: colors,
        rippleRadius: rippleRadius,
        rippleDuration: rippleDuration,
        intensity: intensity,
        opacity: opacity,
        backgroundColor: backgroundColor,
        performanceMode: performanceMode,
      ),
      child: child,
    );
  }
}
