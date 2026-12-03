import 'dart:math' as math;
import 'dart:ui';

/// A lightweight 2D point and velocity vector used by motion canvas effects.
class CanvasPoint {
  /// Creates a [CanvasPoint] at ([x], [y]).
  const CanvasPoint(this.x, this.y);

  /// The horizontal coordinate.
  final double x;

  /// The vertical coordinate.
  final double y;

  /// Origin point `(0, 0)`.
  static const CanvasPoint zero = CanvasPoint(0, 0);

  /// Converts this point to a Flutter [Offset].
  Offset toOffset() => Offset(x, y);

  /// Returns the Euclidean distance to [other].
  double distanceTo(CanvasPoint other) {
    final dx = x - other.x;
    final dy = y - other.y;
    return math.sqrt(dx * dx + dy * dy);
  }

  /// Linearly interpolates between [a] and [b] by factor [t].
  static CanvasPoint lerp(CanvasPoint a, CanvasPoint b, double t) {
    return CanvasPoint(
      a.x + (b.x - a.x) * t,
      a.y + (b.y - a.y) * t,
    );
  }

  /// Returns a translated copy of this point.
  CanvasPoint translate(double dx, double dy) => CanvasPoint(x + dx, y + dy);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CanvasPoint && other.x == x && other.y == y;
  }

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'CanvasPoint($x, $y)';
}
