import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import '../interactions/motion_interaction.dart';
import '../utilities/color_utils.dart';
import 'motion_canvas_config.dart';

/// Base [CustomPainter] for all Motion Canvas effects.
///
/// Subclasses override [paintEffect] and reuse cached [Paint] instances to
/// avoid per-frame allocations inside [paint].
abstract class MotionCanvasPainter extends CustomPainter {
  /// Creates a [MotionCanvasPainter].
  MotionCanvasPainter({
    required this.progressListenable,
    required this.config,
    this.interaction = MotionInteraction.none,
    this.interactionState,
    this.elapsedProvider,
  }) : super(
          repaint: interactionState != null
              ? Listenable.merge(<Listenable>[
                  progressListenable,
                  interactionState,
                ])
              : progressListenable,
        );

  /// Normalized animation progress in `[0.0, 1.0]`.
  final ValueListenable<double> progressListenable;

  /// Active effect configuration.
  final MotionCanvasConfig config;

  /// Active interaction settings.
  final MotionInteraction interaction;

  /// Live interaction state (pointer, parallax, ripples).
  final MotionInteractionState? interactionState;

  /// Optional provider returning the elapsed ticker duration for time-based
  /// sub-animations such as touch ripples.
  final Duration Function()? elapsedProvider;

  final Paint _backgroundPaint = Paint();

  /// Current normalized progress in `[0.0, 1.0]`.
  double get progress => progressListenable.value;

  /// Current normalized palette with at least 2 colors.
  List<Color> get effectiveColors => ColorUtils.normalizePalette(config.colors);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || config.opacity <= 0.0) return;

    final safeConfig = config.sanitized();
    final rect = Offset.zero & size;

    if (safeConfig.backgroundColor != null) {
      _backgroundPaint.color = safeConfig.backgroundColor!;
      canvas.drawRect(rect, _backgroundPaint);
    }

    canvas.save();
    canvas.clipRect(rect);

    final parallax = interactionState?.parallaxOffset ?? Offset.zero;
    if (parallax != Offset.zero) {
      canvas.translate(parallax.dx, parallax.dy);
    }

    paintEffect(canvas, size, safeConfig);
    canvas.restore();
  }

  /// Renders the specific visual effect onto [canvas] within [size].
  void paintEffect(Canvas canvas, Size size, MotionCanvasConfig safeConfig);

  @override
  bool shouldRepaint(covariant MotionCanvasPainter oldDelegate) {
    return oldDelegate.config != config ||
        oldDelegate.interaction != interaction ||
        oldDelegate.progressListenable != progressListenable ||
        oldDelegate.interactionState != interactionState;
  }
}
