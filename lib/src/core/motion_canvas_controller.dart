import 'package:flutter/widgets.dart';

/// Playback state of a [MotionCanvasController].
enum MotionPlaybackState {
  /// Animation is actively advancing.
  playing,

  /// Animation is paused at its current progress.
  paused,

  /// Animation is stopped and reset to the beginning.
  stopped,
}

/// Programmatic controller for [MotionCanvas] and dedicated background widgets.
///
/// Allows starting, pausing, resuming, stopping, resetting, and dynamically
/// updating colors, intensity, and playback speed without exposing internal
/// Flutter [AnimationController] instances.
class MotionCanvasController extends ChangeNotifier {
  /// Creates a [MotionCanvasController].
  MotionCanvasController({
    bool autoPlay = true,
    double initialSpeed = 1.0,
    double initialIntensity = 0.75,
    List<Color>? initialColors,
  })  : _state =
            autoPlay ? MotionPlaybackState.playing : MotionPlaybackState.paused,
        _speed = initialSpeed.clamp(0.0, 20.0),
        _intensity = initialIntensity.clamp(0.0, 1.0),
        _colors = initialColors == null
            ? null
            : List<Color>.unmodifiable(initialColors);

  MotionPlaybackState _state;
  double _speed;
  double _intensity;
  List<Color>? _colors;
  double _progress = 0.0;
  bool _disposed = false;

  VoidCallback? _onPlay;
  VoidCallback? _onPause;
  VoidCallback? _onStop;
  VoidCallback? _onReset;
  ValueChanged<double>? _onSpeedChanged;

  /// Current playback state.
  MotionPlaybackState get playbackState => _state;

  /// Whether the animation is currently playing.
  bool get isPlaying => _state == MotionPlaybackState.playing;

  /// Whether the animation is currently paused.
  bool get isPaused => _state == MotionPlaybackState.paused;

  /// Whether the animation is currently stopped.
  bool get isStopped => _state == MotionPlaybackState.stopped;

  /// Current animation speed multiplier.
  double get speed => _speed;

  /// Current effect intensity in `[0.0, 1.0]`.
  double get intensity => _intensity;

  /// Current overridden color palette, or `null` if using widget config colors.
  List<Color>? get colors => _colors;

  /// Current normalized animation progress in `[0.0, 1.0]`.
  double get progress => _progress;

  /// Whether this controller has been disposed.
  bool get isDisposed => _disposed;

  /// Starts or restarts playback from the current position.
  void play() {
    if (_disposed) return;
    _state = MotionPlaybackState.playing;
    _onPlay?.call();
    notifyListeners();
  }

  /// Pauses playback at the current frame.
  void pause() {
    if (_disposed) return;
    _state = MotionPlaybackState.paused;
    _onPause?.call();
    notifyListeners();
  }

  /// Resumes playback if paused or stopped.
  void resume() {
    if (_disposed) return;
    if (_state != MotionPlaybackState.playing) {
      _state = MotionPlaybackState.playing;
      _onPlay?.call();
      notifyListeners();
    }
  }

  /// Stops playback and resets progress to `0.0`.
  void stop() {
    if (_disposed) return;
    _state = MotionPlaybackState.stopped;
    _progress = 0.0;
    _onStop?.call();
    notifyListeners();
  }

  /// Resets animation progress to `0.0` while preserving playback state.
  void reset() {
    if (_disposed) return;
    _progress = 0.0;
    _onReset?.call();
    notifyListeners();
  }

  /// Dynamically updates the active color palette.
  void changeColors(List<Color> colors) {
    if (_disposed) return;
    if (colors.isEmpty) {
      throw ArgumentError.value(colors, 'colors', 'must not be empty');
    }
    _colors = List<Color>.unmodifiable(colors);
    notifyListeners();
  }

  /// Dynamically updates the effect intensity in `[0.0, 1.0]`.
  void updateIntensity(double intensity) {
    if (_disposed) return;
    if (intensity.isNaN) {
      throw ArgumentError.value(intensity, 'intensity', 'must not be NaN');
    }
    _intensity = intensity.clamp(0.0, 1.0);
    notifyListeners();
  }

  /// Dynamically updates the animation speed multiplier (`>= 0.0`).
  void setAnimationSpeed(double speed) {
    if (_disposed) return;
    if (speed < 0.0 || speed.isNaN || speed.isInfinite) {
      throw ArgumentError.value(speed, 'speed', 'must be finite and >= 0.0');
    }
    _speed = speed.clamp(0.0, 20.0);
    _onSpeedChanged?.call(_speed);
    notifyListeners();
  }

  /// Internal hook used by [MotionCanvas] to bind ticker callbacks.
  void attach({
    required VoidCallback onPlay,
    required VoidCallback onPause,
    required VoidCallback onStop,
    required VoidCallback onReset,
    required ValueChanged<double> onSpeedChanged,
  }) {
    _onPlay = onPlay;
    _onPause = onPause;
    _onStop = onStop;
    _onReset = onReset;
    _onSpeedChanged = onSpeedChanged;
  }

  /// Internal hook used by [MotionCanvas] to update the normalized progress.
  void updateProgress(double value) {
    _progress = value;
  }

  /// Internal hook used by [MotionCanvas] to unbind ticker callbacks on dispose.
  void detach() {
    _onPlay = null;
    _onPause = null;
    _onStop = null;
    _onReset = null;
    _onSpeedChanged = null;
  }

  @override
  void dispose() {
    _disposed = true;
    detach();
    super.dispose();
  }
}
