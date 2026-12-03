import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import 'motion_interaction.dart';

/// Handles desktop and web mouse hover tracking for [MotionInteractionState].
class MouseInteractionHandler extends StatelessWidget {
  /// Creates a [MouseInteractionHandler].
  const MouseInteractionHandler({
    super.key,
    required this.interaction,
    required this.state,
    required this.child,
  });

  /// Interaction configuration.
  final MotionInteraction interaction;

  /// Shared interaction state.
  final MotionInteractionState state;

  /// Child widget subtree.
  final Widget child;

  void _handleHover(PointerHoverEvent event) {
    if (!interaction.enableMouse) return;
    state.updatePointer(event.localPosition);
  }

  void _handleExit(PointerExitEvent event) {
    if (!interaction.enableMouse) return;
    if (!state.isPointerDown) {
      state.updatePointer(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!interaction.enableMouse) return child;
    return MouseRegion(
      opaque: false,
      onHover: _handleHover,
      onExit: _handleExit,
      child: child,
    );
  }
}
