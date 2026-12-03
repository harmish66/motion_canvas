import 'dart:async';

import 'package:flutter/widgets.dart';

import 'motion_interaction.dart';

/// Provides optional parallax offset updates from an external tilt stream or
/// falls back gracefully to pointer-based subtle parallax on desktop/web
/// without requesting device permissions.
class GyroscopeInteractionHandler extends StatefulWidget {
  /// Creates a [GyroscopeInteractionHandler].
  const GyroscopeInteractionHandler({
    super.key,
    required this.interaction,
    required this.state,
    required this.child,
    this.tiltStream,
  });

  /// Interaction configuration.
  final MotionInteraction interaction;

  /// Shared interaction state.
  final MotionInteractionState state;

  /// Optional external normalized tilt stream in `[-1.0, 1.0]` per axis.
  final Stream<Offset>? tiltStream;

  /// Child widget subtree.
  final Widget child;

  @override
  State<GyroscopeInteractionHandler> createState() =>
      _GyroscopeInteractionHandlerState();
}

class _GyroscopeInteractionHandlerState
    extends State<GyroscopeInteractionHandler> {
  StreamSubscription<Offset>? _subscription;

  @override
  void initState() {
    super.initState();
    _syncSubscription();
  }

  @override
  void didUpdateWidget(covariant GyroscopeInteractionHandler oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.interaction.enableGyroscope !=
            widget.interaction.enableGyroscope ||
        oldWidget.tiltStream != widget.tiltStream) {
      _syncSubscription();
    }
  }

  void _syncSubscription() {
    unawaited(_subscription?.cancel());
    _subscription = null;

    if (!widget.interaction.enableGyroscope) {
      widget.state.updateParallax(Offset.zero);
      return;
    }

    final stream = widget.tiltStream;
    if (stream != null) {
      _subscription = stream.listen(
        (tilt) {
          final sensitivity = widget.interaction.gyroscopeSensitivity;
          widget.state.updateParallax(
            Offset(
              (tilt.dx.clamp(-1.0, 1.0)) * sensitivity,
              (tilt.dy.clamp(-1.0, 1.0)) * sensitivity,
            ),
          );
        },
        onError: (_) {
          // Graceful fallback on unsupported platforms or stream errors.
          widget.state.updateParallax(Offset.zero);
        },
      );
    }
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.interaction.enableGyroscope || widget.tiltStream != null) {
      return widget.child;
    }

    // Graceful pointer-driven parallax fallback when no hardware stream is supplied.
    return LayoutBuilder(
      builder: (context, constraints) {
        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerHover: (event) {
            _updateFallbackParallax(event.localPosition, constraints.biggest);
          },
          onPointerMove: (event) {
            _updateFallbackParallax(event.localPosition, constraints.biggest);
          },
          child: widget.child,
        );
      },
    );
  }

  void _updateFallbackParallax(Offset localPosition, Size size) {
    if (size.isEmpty) return;
    final nx = ((localPosition.dx / size.width) - 0.5) * 2.0;
    final ny = ((localPosition.dy / size.height) - 0.5) * 2.0;
    final sensitivity = widget.interaction.gyroscopeSensitivity * 0.5;
    widget.state.updateParallax(Offset(nx * sensitivity, ny * sensitivity));
  }
}
