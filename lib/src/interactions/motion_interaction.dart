import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Configuration for interactive input handling in [MotionCanvas].
@immutable
class MotionInteraction {
  /// Creates a [MotionInteraction] configuration.
  const MotionInteraction({
    this.enableTouch = true,
    this.enableMouse = true,
    this.enableGyroscope = false,
    this.touchStrength = 0.7,
    this.mouseInfluenceRadius = 150.0,
    this.enableRippleOnTap = true,
    this.repelOnTouch = false,
    this.gyroscopeSensitivity = 16.0,
  });

  /// Disabled interaction preset.
  static const MotionInteraction none = MotionInteraction(
    enableTouch: false,
    enableMouse: false,
    enableGyroscope: false,
    enableRippleOnTap: false,
  );

  /// Whether pointer/touch drag and tap attraction or repulsion is active.
  final bool enableTouch;

  /// Whether desktop/web mouse hover influences particles and gradients.
  final bool enableMouse;

  /// Whether optional gyroscope/accelerometer parallax is enabled when supported.
  final bool enableGyroscope;

  /// Attraction or repulsion force multiplier in `[0.0, 2.0]`.
  final double touchStrength;

  /// Radius in logical pixels within which mouse/touch affects elements.
  final double mouseInfluenceRadius;

  /// Whether tapping spawns a ripple wave (when supported by the effect).
  final bool enableRippleOnTap;

  /// If `true`, touch/mouse repels particles instead of attracting them.
  final bool repelOnTouch;

  /// Maximum pixel parallax offset when gyroscope is active.
  final double gyroscopeSensitivity;

  /// Returns a copy with overridden properties.
  MotionInteraction copyWith({
    bool? enableTouch,
    bool? enableMouse,
    bool? enableGyroscope,
    double? touchStrength,
    double? mouseInfluenceRadius,
    bool? enableRippleOnTap,
    bool? repelOnTouch,
    double? gyroscopeSensitivity,
  }) {
    return MotionInteraction(
      enableTouch: enableTouch ?? this.enableTouch,
      enableMouse: enableMouse ?? this.enableMouse,
      enableGyroscope: enableGyroscope ?? this.enableGyroscope,
      touchStrength: touchStrength ?? this.touchStrength,
      mouseInfluenceRadius: mouseInfluenceRadius ?? this.mouseInfluenceRadius,
      enableRippleOnTap: enableRippleOnTap ?? this.enableRippleOnTap,
      repelOnTouch: repelOnTouch ?? this.repelOnTouch,
      gyroscopeSensitivity: gyroscopeSensitivity ?? this.gyroscopeSensitivity,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MotionInteraction &&
        other.enableTouch == enableTouch &&
        other.enableMouse == enableMouse &&
        other.enableGyroscope == enableGyroscope &&
        other.touchStrength == touchStrength &&
        other.mouseInfluenceRadius == mouseInfluenceRadius &&
        other.enableRippleOnTap == enableRippleOnTap &&
        other.repelOnTouch == repelOnTouch &&
        other.gyroscopeSensitivity == gyroscopeSensitivity;
  }

  @override
  int get hashCode => Object.hash(
        enableTouch,
        enableMouse,
        enableGyroscope,
        touchStrength,
        mouseInfluenceRadius,
        enableRippleOnTap,
        repelOnTouch,
        gyroscopeSensitivity,
      );
}

/// Active touch/mouse/parallax state passed to painters without allocating
/// widget trees on every pointer move.
class MotionInteractionState extends ChangeNotifier {
  Offset? _pointerPosition;
  bool _isPointerDown = false;
  Offset _parallaxOffset = Offset.zero;
  final List<RippleEntry> _ripples = <RippleEntry>[];

  /// Current pointer position in local canvas coordinates, or `null`.
  Offset? get pointerPosition => _pointerPosition;

  /// Whether a pointer is currently pressed down.
  bool get isPointerDown => _isPointerDown;

  /// Current gyroscope or pointer-driven parallax offset in logical pixels.
  Offset get parallaxOffset => _parallaxOffset;

  /// Active ripples spawned by taps.
  List<RippleEntry> get ripples => _ripples;

  /// Updates the current pointer position and pressed state.
  void updatePointer(Offset? position, {bool? isDown}) {
    final nextDown = isDown ?? _isPointerDown;
    if (_pointerPosition == position && _isPointerDown == nextDown) return;
    _pointerPosition = position;
    _isPointerDown = nextDown;
    notifyListeners();
  }

  /// Updates the parallax offset.
  void updateParallax(Offset offset) {
    if (_parallaxOffset == offset) return;
    _parallaxOffset = offset;
    notifyListeners();
  }

  /// Adds a new ripple at [origin] starting at [startTime].
  void addRipple(Offset origin, Duration startTime) {
    _ripples.add(RippleEntry(origin: origin, startTime: startTime));
    notifyListeners();
  }

  /// Removes expired ripples older than [lifetime] relative to [now].
  void pruneRipples(Duration now, Duration lifetime) {
    if (_ripples.isEmpty) return;
    final initialLength = _ripples.length;
    _ripples.removeWhere((r) => now - r.startTime >= lifetime);
    if (_ripples.length != initialLength) {
      notifyListeners();
    }
  }

  /// Clears all active ripples.
  void clearRipples() {
    if (_ripples.isEmpty) return;
    _ripples.clear();
    notifyListeners();
  }
}

/// Represents a single active touch ripple.
class RippleEntry {
  /// Creates a [RippleEntry] at [origin] started at [startTime].
  const RippleEntry({
    required this.origin,
    required this.startTime,
  });

  /// Local canvas coordinates where the ripple originated.
  final Offset origin;

  /// Elapsed ticker timestamp when the ripple was created.
  final Duration startTime;
}
