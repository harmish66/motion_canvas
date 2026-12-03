/// Mutable particle state used by particle and blob simulations to avoid
/// per-frame object allocations inside paint loops.
class CanvasParticle {
  /// Creates a [CanvasParticle] with position, velocity, and visual attributes.
  CanvasParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.radius,
    required this.opacity,
    required this.colorIndex,
    required this.phase,
    this.speedMultiplier = 1.0,
  });

  /// Normalized or pixel horizontal position.
  double x;

  /// Normalized or pixel vertical position.
  double y;

  /// Horizontal velocity component.
  double vx;

  /// Vertical velocity component.
  double vy;

  /// Base radius in logical pixels.
  double radius;

  /// Base opacity in `[0.0, 1.0]`.
  double opacity;

  /// Index into the active color palette.
  int colorIndex;

  /// Phase offset in radians `[0, 2*pi]` for smooth periodic motion.
  double phase;

  /// Individual speed multiplier.
  double speedMultiplier;
}
