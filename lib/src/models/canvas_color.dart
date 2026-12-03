import 'dart:ui';

/// Movement direction presets for animated effects.
enum MotionDirection {
  /// Left-to-right or horizontal oscillation.
  horizontal,

  /// Top-to-bottom or vertical oscillation.
  vertical,

  /// Diagonal flow across the canvas.
  diagonal,

  /// Expanding or pulsing from the center.
  radial,

  /// Smooth orbital or circular motion.
  circular,

  /// Organic multi-axis motion.
  random,
}

/// Performance tier presets that trade visual density for lower CPU/GPU load.
enum MotionPerformanceMode {
  /// Automatically adapts detail based on platform and device constraints.
  auto,

  /// Maximum visual fidelity and layer counts.
  high,

  /// Balanced detail suitable for most mobile and desktop targets.
  balanced,

  /// Reduced particle counts, blur, and layer counts for older devices.
  low,
}

/// Represents a color stop with an optional normalized position and weight.
class CanvasColor {
  /// Creates a [CanvasColor] wrapping a [color] with optional [stop] and [opacity].
  const CanvasColor({
    required this.color,
    this.stop,
    this.opacity = 1.0,
  }) : assert(opacity >= 0.0 && opacity <= 1.0,
            'opacity must be between 0.0 and 1.0');

  /// The underlying Flutter color.
  final Color color;

  /// Optional normalized gradient stop in `[0.0, 1.0]`.
  final double? stop;

  /// Opacity multiplier in `[0.0, 1.0]`.
  final double opacity;

  /// Returns the effective [Color] with [opacity] applied.
  Color get effectiveColor =>
      opacity >= 1.0 ? color : color.withValues(alpha: color.a * opacity);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CanvasColor &&
        other.color == color &&
        other.stop == stop &&
        other.opacity == opacity;
  }

  @override
  int get hashCode => Object.hash(color, stop, opacity);
}
