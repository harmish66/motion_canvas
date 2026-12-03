import 'dart:ui';

/// Utility functions for color palette normalization, blending, and opacity.
abstract final class ColorUtils {
  /// Default curated palette used when no custom colors are provided.
  static const List<Color> defaultPalette = <Color>[
    Color(0xFF0EA5E9),
    Color(0xFF14B8A6),
    Color(0xFF6366F1),
    Color(0xFF0F172A),
  ];

  /// Ensures at least [minCount] colors exist by cycling or interpolating [colors].
  static List<Color> normalizePalette(
    List<Color> colors, {
    int minCount = 2,
  }) {
    final source = colors.isEmpty ? defaultPalette : colors;
    if (source.length >= minCount) {
      return List<Color>.unmodifiable(source);
    }
    final result = List<Color>.from(source);
    if (result.length == 1) {
      final base = result.first;
      result.add(shiftLightness(base, 0.18));
    }
    while (result.length < minCount) {
      result.add(source[result.length % source.length]);
    }
    return List<Color>.unmodifiable(result);
  }

  /// Samples a smooth color along [colors] at normalized position [t] in `[0, 1]`.
  static Color samplePalette(List<Color> colors, double t) {
    if (colors.isEmpty) return defaultPalette.first;
    if (colors.length == 1) return colors.first;
    final clamped = t.clamp(0.0, 1.0);
    final scaled = clamped * (colors.length - 1);
    final index = scaled.floor().clamp(0, colors.length - 2);
    final localT = scaled - index;
    return Color.lerp(colors[index], colors[index + 1], localT) ??
        colors[index];
  }

  /// Applies an [opacity] multiplier to [color] safely.
  static Color withOpacityFactor(Color color, double opacity) {
    final factor = opacity.clamp(0.0, 1.0);
    if (factor >= 1.0) return color;
    return color.withValues(alpha: (color.a * factor).clamp(0.0, 1.0));
  }

  /// Adjusts the perceived lightness of [color] by [delta] in `[-1.0, 1.0]`.
  static Color shiftLightness(Color color, double delta) {
    final target =
        delta >= 0 ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    return Color.lerp(color, target, delta.abs().clamp(0.0, 1.0)) ?? color;
  }
}
