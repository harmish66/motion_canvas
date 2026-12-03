import 'package:flutter/widgets.dart';

import '../effects/aurora/aurora_painter.dart';
import '../effects/floating_blobs/floating_blobs_painter.dart';
import '../effects/liquid_waves/liquid_waves_painter.dart';
import '../effects/mesh_gradient/mesh_gradient_painter.dart';
import '../effects/noise/noise_painter.dart';
import '../effects/particle_field/particle_field_painter.dart';
import '../effects/ripple/ripple_painter.dart';
import '../effects/starfield/starfield_painter.dart';
import '../interactions/gyroscope_interaction.dart';
import '../interactions/motion_interaction.dart';
import '../interactions/mouse_interaction.dart';
import '../interactions/touch_interaction.dart';
import '../utilities/animation_utils.dart';
import 'motion_canvas_config.dart';
import 'motion_canvas_controller.dart';
import 'motion_canvas_painter.dart';
import 'motion_canvas_theme.dart';

/// Available built-in visual effects for [MotionCanvas].
enum MotionEffect {
  /// Multi-node animated mesh gradient.
  meshGradient,

  /// Layered flowing liquid waves.
  liquidWaves,

  /// Organic glowing floating blobs.
  floatingBlobs,

  /// Interactive floating particle field with connecting lines.
  particleField,

  /// Northern-lights-inspired flowing aurora ribbons.
  aurora,

  /// Interactive concentric touch ripples.
  ripple,

  /// Subtle animated film-grain and noise texture.
  noise,

  /// 3D perspective starfield with twinkling stars and motion streaks.
  starfield,
}

/// Primary widget for rendering customizable animated backgrounds and visual
/// effects behind an optional [child] widget.
class MotionCanvas extends StatefulWidget {
  /// Creates a [MotionCanvas] rendering the specified [effect].
  const MotionCanvas({
    super.key,
    required this.effect,
    this.config = const MotionCanvasConfig(),
    this.controller,
    this.interaction = const MotionInteraction(),
    this.tiltStream,
    this.child,
  });

  /// Visual effect to render.
  final MotionEffect effect;

  /// Configuration controlling colors, speed, intensity, and layout.
  final MotionCanvasConfig config;

  /// Optional programmatic controller for playback and live updates.
  final MotionCanvasController? controller;

  /// Optional touch, mouse, and gyroscope interaction settings.
  final MotionInteraction interaction;

  /// Optional normalized tilt stream in `[-1.0, 1.0]` for gyroscope parallax.
  final Stream<Offset>? tiltStream;

  /// Optional foreground widget rendered above the animated canvas.
  final Widget? child;

  @override
  State<MotionCanvas> createState() => _MotionCanvasState();
}

class _MotionCanvasState extends State<MotionCanvas>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late MotionInteractionState _interactionState;
  final Stopwatch _elapsedStopwatch = Stopwatch();

  bool _reduceMotion = false;
  bool _tickerEnabled = true;

  @override
  void initState() {
    super.initState();
    _interactionState = MotionInteractionState();
    _animationController = AnimationController(
      vsync: this,
      duration: _effectiveDuration(),
    )..addListener(() {
        widget.controller?.updateProgress(_animationController.value);
      });
    _attachController(widget.controller);
    _syncPlayback();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextReduce = widget.config.respectReducedMotion &&
        AnimationUtils.shouldReduceMotion(context);
    final nextTickerEnabled = TickerMode.valuesOf(context).enabled;
    if (nextReduce != _reduceMotion || nextTickerEnabled != _tickerEnabled) {
      _reduceMotion = nextReduce;
      _tickerEnabled = nextTickerEnabled;
      _syncPlayback();
    }
  }

  @override
  void didUpdateWidget(covariant MotionCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.detach();
      oldWidget.controller?.removeListener(_handleControllerChanged);
      _attachController(widget.controller);
    }

    if (oldWidget.config.animationDuration != widget.config.animationDuration ||
        oldWidget.config.speed != widget.config.speed) {
      _updateDuration();
    }

    if (oldWidget.config.respectReducedMotion !=
        widget.config.respectReducedMotion) {
      _reduceMotion = widget.config.respectReducedMotion &&
          AnimationUtils.shouldReduceMotion(context);
      _syncPlayback();
    }
  }

  void _attachController(MotionCanvasController? controller) {
    if (controller == null) return;
    controller.addListener(_handleControllerChanged);
    controller.attach(
      onPlay: _startAnimation,
      onPause: _pauseAnimation,
      onStop: _stopAnimation,
      onReset: _resetAnimation,
      onSpeedChanged: (_) => _updateDuration(),
    );
  }

  void _handleControllerChanged() {
    if (!mounted) return;
    _updateDuration();
    setState(() {});
  }

  Duration _effectiveDuration() {
    final baseMs = widget.config.animationDuration.inMilliseconds.clamp(
      16,
      600000,
    );
    final speed = widget.controller?.speed ?? widget.config.speed;
    if (speed <= 0.001) {
      return Duration(milliseconds: baseMs);
    }
    final scaledMs = (baseMs / speed).round().clamp(16, 600000);
    return Duration(milliseconds: scaledMs);
  }

  void _updateDuration() {
    final next = _effectiveDuration();
    if (_animationController.duration != next) {
      final wasAnimating = _animationController.isAnimating;
      _animationController.duration = next;
      if (wasAnimating) {
        _animationController.repeat();
      }
    }
    _syncPlayback();
  }

  void _syncPlayback() {
    final speed = widget.controller?.speed ?? widget.config.speed;
    final wantsPlay = (widget.controller?.isPlaying ?? true) && speed > 0.001;

    if (!_tickerEnabled || _reduceMotion || !wantsPlay) {
      _pauseAnimation();
      if (widget.controller?.isStopped ?? false) {
        _animationController.value = 0.0;
      }
    } else {
      _startAnimation();
    }
  }

  void _startAnimation() {
    if (!_tickerEnabled || _reduceMotion) return;
    final speed = widget.controller?.speed ?? widget.config.speed;
    if (speed <= 0.001) return;
    if (!_elapsedStopwatch.isRunning) {
      _elapsedStopwatch.start();
    }
    if (!_animationController.isAnimating) {
      _animationController.repeat();
    }
  }

  void _pauseAnimation() {
    if (_elapsedStopwatch.isRunning) {
      _elapsedStopwatch.stop();
    }
    if (_animationController.isAnimating) {
      _animationController.stop(canceled: false);
    }
  }

  void _stopAnimation() {
    _elapsedStopwatch
      ..stop()
      ..reset();
    _animationController
      ..stop(canceled: false)
      ..value = 0.0;
  }

  void _resetAnimation() {
    final wasPlaying = _animationController.isAnimating;
    _animationController.value = 0.0;
    if (wasPlaying) {
      _animationController.repeat();
    }
  }

  MotionCanvasConfig _resolvedConfig(BuildContext context) {
    final theme = MotionCanvasTheme.maybeOf(context);
    var resolved = widget.config;
    if (theme != null && widget.config == const MotionCanvasConfig()) {
      resolved = theme.defaultConfig;
    }

    final controller = widget.controller;
    if (controller != null) {
      resolved = resolved.copyWith(
        colors: controller.colors,
        intensity: controller.intensity,
        speed: controller.speed,
      );
    }
    return resolved;
  }

  MotionCanvasPainter _buildPainter(MotionCanvasConfig config) {
    Duration elapsedProvider() => _elapsedStopwatch.elapsed;

    switch (widget.effect) {
      case MotionEffect.meshGradient:
        return MeshGradientPainter(
          progressListenable: _animationController,
          config: config,
          interaction: widget.interaction,
          interactionState: _interactionState,
          elapsedProvider: elapsedProvider,
        );
      case MotionEffect.liquidWaves:
        return LiquidWavesPainter(
          progressListenable: _animationController,
          config: config,
          interaction: widget.interaction,
          interactionState: _interactionState,
          elapsedProvider: elapsedProvider,
        );
      case MotionEffect.floatingBlobs:
        return FloatingBlobsPainter(
          progressListenable: _animationController,
          config: config,
          interaction: widget.interaction,
          interactionState: _interactionState,
          elapsedProvider: elapsedProvider,
        );
      case MotionEffect.particleField:
        return ParticleFieldPainter(
          progressListenable: _animationController,
          config: config,
          interaction: widget.interaction,
          interactionState: _interactionState,
          elapsedProvider: elapsedProvider,
        );
      case MotionEffect.aurora:
        return AuroraPainter(
          progressListenable: _animationController,
          config: config,
          interaction: widget.interaction,
          interactionState: _interactionState,
          elapsedProvider: elapsedProvider,
        );
      case MotionEffect.ripple:
        return RipplePainter(
          progressListenable: _animationController,
          config: config,
          interaction: widget.interaction,
          interactionState: _interactionState,
          elapsedProvider: elapsedProvider,
        );
      case MotionEffect.noise:
        return NoisePainter(
          progressListenable: _animationController,
          config: config,
          interaction: widget.interaction,
          interactionState: _interactionState,
          elapsedProvider: elapsedProvider,
        );
      case MotionEffect.starfield:
        return StarfieldPainter(
          progressListenable: _animationController,
          config: config,
          interaction: widget.interaction,
          interactionState: _interactionState,
          elapsedProvider: elapsedProvider,
        );
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_handleControllerChanged);
    widget.controller?.detach();
    _elapsedStopwatch.stop();
    _animationController.dispose();
    _interactionState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = _resolvedConfig(context);
    final painter = _buildPainter(config);

    Widget content = RepaintBoundary(
      child: CustomPaint(
        painter: painter,
        isComplex: true,
        willChange: true,
        child: widget.child ?? const SizedBox.expand(),
      ),
    );

    content = MouseInteractionHandler(
      interaction: widget.interaction,
      state: _interactionState,
      child: content,
    );

    content = TouchInteractionHandler(
      interaction: widget.interaction,
      state: _interactionState,
      elapsedProvider: () => _elapsedStopwatch.elapsed,
      child: content,
    );

    content = GyroscopeInteractionHandler(
      interaction: widget.interaction,
      state: _interactionState,
      tiltStream: widget.tiltStream,
      child: content,
    );

    return content;
  }
}
