import 'package:flutter/widgets.dart';

import '../interactions/motion_interaction.dart';
import 'motion_canvas_config.dart';
import 'motion_canvas_controller.dart';
import 'motion_canvas_widget.dart';

/// Describes a single effect layer inside a [LayeredMotionCanvas].
@immutable
class MotionCanvasLayer {
  /// Creates a [MotionCanvasLayer] for the given [effect].
  const MotionCanvasLayer({
    required this.effect,
    this.config = const MotionCanvasConfig(),
    this.controller,
    this.interaction = MotionInteraction.none,
  });

  /// Visual effect to render in this layer.
  final MotionEffect effect;

  /// Configuration for this layer.
  final MotionCanvasConfig config;

  /// Optional controller for this layer.
  final MotionCanvasController? controller;

  /// Optional interaction configuration for this layer.
  final MotionInteraction interaction;
}

/// Stacks multiple [MotionCanvasLayer] effects declaratively behind an optional
/// [child] widget within a single [RepaintBoundary].
class LayeredMotionCanvas extends StatelessWidget {
  /// Creates a [LayeredMotionCanvas] from an ordered list of [layers].
  const LayeredMotionCanvas({
    super.key,
    required this.layers,
    this.child,
  });

  /// Ordered list of visual effect layers painted from bottom to top.
  final List<MotionCanvasLayer> layers;

  /// Optional foreground widget rendered above all effect layers.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          for (final layer in layers)
            MotionCanvas(
              effect: layer.effect,
              config: layer.config,
              controller: layer.controller,
              interaction: layer.interaction,
            ),
          if (child != null) child!,
        ],
      ),
    );
  }
}
