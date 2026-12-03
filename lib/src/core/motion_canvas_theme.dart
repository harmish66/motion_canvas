import 'package:flutter/widgets.dart';

import 'motion_canvas_config.dart';

/// Curated visual theme presets and an [InheritedWidget] for sharing default
/// [MotionCanvasConfig] values across a widget subtree.
class MotionCanvasTheme extends InheritedWidget {
  /// Creates a [MotionCanvasTheme] providing [data] to descendants.
  const MotionCanvasTheme({
    super.key,
    required this.data,
    required super.child,
  });

  /// Default configuration inherited by descendant [MotionCanvas] widgets.
  final MotionCanvasThemeData data;

  /// Returns the nearest [MotionCanvasThemeData] above [context], if any.
  static MotionCanvasThemeData? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<MotionCanvasTheme>()
        ?.data;
  }

  /// Returns the nearest [MotionCanvasThemeData], falling back to defaults.
  static MotionCanvasThemeData of(BuildContext context) {
    return maybeOf(context) ?? const MotionCanvasThemeData.midnight();
  }

  @override
  bool updateShouldNotify(MotionCanvasTheme oldWidget) {
    return data != oldWidget.data;
  }
}

/// Theme data holding curated color palettes and default effect settings.
@immutable
class MotionCanvasThemeData {
  /// Creates a [MotionCanvasThemeData].
  const MotionCanvasThemeData({
    required this.name,
    required this.colors,
    this.backgroundColor = const Color(0xFF0A0F1E),
    this.defaultConfig = const MotionCanvasConfig(),
  });

  /// Deep midnight navy and cyan-indigo palette.
  const MotionCanvasThemeData.midnight()
      : name = 'Midnight',
        backgroundColor = const Color(0xFF090E1A),
        colors = const <Color>[
          Color(0xFF0EA5E9),
          Color(0xFF14B8A6),
          Color(0xFF3B82F6),
          Color(0xFF0F172A),
        ],
        defaultConfig = const MotionCanvasConfig(
          backgroundColor: Color(0xFF090E1A),
          colors: <Color>[
            Color(0xFF0EA5E9),
            Color(0xFF14B8A6),
            Color(0xFF3B82F6),
            Color(0xFF0F172A),
          ],
        );

  /// Northern lights mint, emerald, and deep teal palette.
  const MotionCanvasThemeData.aurora()
      : name = 'Aurora',
        backgroundColor = const Color(0xFF06131A),
        colors = const <Color>[
          Color(0xFF2DD4BF),
          Color(0xFF34D399),
          Color(0xFF38BDF8),
          Color(0xFF0E7490),
        ],
        defaultConfig = const MotionCanvasConfig(
          backgroundColor: Color(0xFF06131A),
          colors: <Color>[
            Color(0xFF2DD4BF),
            Color(0xFF34D399),
            Color(0xFF38BDF8),
            Color(0xFF0E7490),
          ],
        );

  /// Deep ocean blue and aqua palette.
  const MotionCanvasThemeData.ocean()
      : name = 'Ocean',
        backgroundColor = const Color(0xFF041C2C),
        colors = const <Color>[
          Color(0xFF0284C7),
          Color(0xFF06B6D4),
          Color(0xFF22D3EE),
          Color(0xFF0C4A6E),
        ],
        defaultConfig = const MotionCanvasConfig(
          backgroundColor: Color(0xFF041C2C),
          colors: <Color>[
            Color(0xFF0284C7),
            Color(0xFF06B6D4),
            Color(0xFF22D3EE),
            Color(0xFF0C4A6E),
          ],
        );

  /// Warm coral, amber, and rose-gold palette.
  const MotionCanvasThemeData.sunset()
      : name = 'Sunset',
        backgroundColor = const Color(0xFF1A0F14),
        colors = const <Color>[
          Color(0xFFF97316),
          Color(0xFFF43F5E),
          Color(0xFFFBBF24),
          Color(0xFF881337),
        ],
        defaultConfig = const MotionCanvasConfig(
          backgroundColor: Color(0xFF1A0F14),
          colors: <Color>[
            Color(0xFFF97316),
            Color(0xFFF43F5E),
            Color(0xFFFBBF24),
            Color(0xFF881337),
          ],
        );

  /// Human-readable theme name.
  final String name;

  /// Primary color palette for this theme.
  final List<Color> colors;

  /// Recommended canvas background fill color.
  final Color backgroundColor;

  /// Default configuration associated with this theme.
  final MotionCanvasConfig defaultConfig;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MotionCanvasThemeData &&
        other.name == name &&
        other.backgroundColor == backgroundColor &&
        other.defaultConfig == defaultConfig;
  }

  @override
  int get hashCode => Object.hash(name, backgroundColor, defaultConfig);
}
