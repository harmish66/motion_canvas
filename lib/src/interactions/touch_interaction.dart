import 'package:flutter/widgets.dart';

import 'motion_interaction.dart';

/// Handles pointer touch down, drag, and tap events for [MotionInteractionState].
class TouchInteractionHandler extends StatelessWidget {
  /// Creates a [TouchInteractionHandler].
  const TouchInteractionHandler({
    super.key,
    required this.interaction,
    required this.state,
    required this.elapsedProvider,
    required this.child,
  });

  /// Interaction configuration.
  final MotionInteraction interaction;

  /// Shared interaction state.
  final MotionInteractionState state;

  /// Provider returning the current elapsed animation duration.
  final Duration Function() elapsedProvider;

  /// Child widget subtree.
  final Widget child;

  void _handlePointerDown(PointerDownEvent event) {
    if (!interaction.enableTouch) return;
    state.updatePointer(event.localPosition, isDown: true);
    if (interaction.enableRippleOnTap) {
      state.addRipple(event.localPosition, elapsedProvider());
    }
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (!interaction.enableTouch) return;
    state.updatePointer(event.localPosition, isDown: true);
  }

  void _handlePointerUp(PointerUpEvent event) {
    if (!interaction.enableTouch) return;
    state.updatePointer(
      interaction.enableMouse ? event.localPosition : null,
      isDown: false,
    );
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    if (!interaction.enableTouch) return;
    state.updatePointer(null, isDown: false);
  }

  @override
  Widget build(BuildContext context) {
    if (!interaction.enableTouch) return child;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _handlePointerDown,
      onPointerMove: _handlePointerMove,
      onPointerUp: _handlePointerUp,
      onPointerCancel: _handlePointerCancel,
      child: child,
    );
  }
}
