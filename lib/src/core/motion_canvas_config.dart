import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../models/canvas_color.dart';
import '../utilities/color_utils.dart';

/// Configuration for [MotionCanvas] and individual effect background widgets.
@immutable
class MotionCanvasConfig {
  /// Creates a configuration with sensible defaults for animated effects.
  const MotionCanvasConfig({
    this.colors = ColorUtils.defaultPalette,
    this.animationDuration = const Duration(seconds: 8),
    this.speed = 1.0,
    this.intensity = 0.75,
    this.opacity = 1.0,
    this.blurRadius = 40.0,
    this.particleCount = 45,
    this.connectionDistance = 120.0,
    this.waveAmplitude = 32.0,
    this.waveFrequency = 1.5,
    this.waveLayers = 3,
    this.shapeSize = 140.0,
    this.rippleRadius = 180.0,
    this.rippleDuration = const Duration(milliseconds: 900),
    this.noiseIntensity = 0.15,
    this.enableGrain = true,
    this.direction = MotionDirection.diagonal,
    this.curve = Curves.easeInOut,
    this.blendMode = BlendMode.srcOver,
    this.backgroundColor,
    this.performanceMode = MotionPerformanceMode.auto,
    this.respectReducedMotion = true,
    this.gradientStops,
  });

  /// Palette of colors used by the effect.
  final List<Color> colors;

  /// Optional normalized positions in `[0.0, 1.0]` for mesh or gradient stops.
  final List<Offset>? gradientStops;

  /// Base duration of one full animation cycle.
  final Duration animationDuration;

  /// Playback speed multiplier (`1.0` is normal speed, `0.0` pauses motion).
  final double speed;

  /// Visual intensity in `[0.0, 1.0]` controlling displacement, glow, or force.
  final double intensity;

  /// Overall effect opacity in `[0.0, 1.0]`.
  final double opacity;

  /// Blur radius in logical pixels for glow-based effects.
  final double blurRadius;

  /// Number of particles or blobs spawned by particle/blob effects.
  final int particleCount;

  /// Maximum distance in logical pixels to draw connecting lines between particles.
  final double connectionDistance;

  /// Vertical wave amplitude in logical pixels for liquid wave effects.
  final double waveAmplitude;

  /// Wave cycle frequency multiplier for liquid wave effects.
  final double waveFrequency;

  /// Number of overlapping wave layers for liquid wave effects.
  final int waveLayers;

  /// Base shape diameter in logical pixels for floating blobs.
  final double shapeSize;

  /// Maximum ripple radius in logical pixels for touch ripple effects.
  final double rippleRadius;

  /// Lifetime of a single ripple expansion.
  final Duration rippleDuration;

  /// Noise strength in `[0.0, 1.0]` for noise texture overlays.
  final double noiseIntensity;

  /// Whether to render fine-grain speckles in the noise effect.
  final bool enableGrain;

  /// Primary movement direction preset.
  final MotionDirection direction;

  /// Easing curve applied to periodic transitions where applicable.
  final Curve curve;

  /// Canvas blend mode applied when painting effect layers.
  final BlendMode blendMode;

  /// Optional solid background fill drawn behind the effect.
  final Color? backgroundColor;

  /// Performance tier preset.
  final MotionPerformanceMode performanceMode;

  /// Whether to pause or simplify motion when the OS requests reduced motion.
  final bool respectReducedMotion;

  /// Validates all numeric and duration fields, throwing an [ArgumentError]
  /// if any value is out of its valid range.
  void validate() {
    if (animationDuration <= Duration.zero) {
      throw ArgumentError.value(
        animationDuration,
        'animationDuration',
        'must be greater than Duration.zero',
      );
    }
    if (rippleDuration <= Duration.zero) {
      throw ArgumentError.value(
        rippleDuration,
        'rippleDuration',
        'must be greater than Duration.zero',
      );
    }
    if (speed < 0.0 || speed.isNaN || speed.isInfinite) {
      throw ArgumentError.value(speed, 'speed', 'must be finite and >= 0.0');
    }
    if (intensity < 0.0 || intensity > 1.0 || intensity.isNaN) {
      throw ArgumentError.value(
        intensity,
        'intensity',
        'must be between 0.0 and 1.0',
      );
    }
    if (opacity < 0.0 || opacity > 1.0 || opacity.isNaN) {
      throw ArgumentError.value(
        opacity,
        'opacity',
        'must be between 0.0 and 1.0',
      );
    }
    if (blurRadius < 0.0 || blurRadius.isNaN) {
      throw ArgumentError.value(blurRadius, 'blurRadius', 'must be >= 0.0');
    }
    if (particleCount < 0) {
      throw ArgumentError.value(
        particleCount,
        'particleCount',
        'must be >= 0',
      );
    }
    if (connectionDistance < 0.0 || connectionDistance.isNaN) {
      throw ArgumentError.value(
        connectionDistance,
        'connectionDistance',
        'must be >= 0.0',
      );
    }
    if (waveAmplitude < 0.0 || waveAmplitude.isNaN) {
      throw ArgumentError.value(
        waveAmplitude,
        'waveAmplitude',
        'must be >= 0.0',
      );
    }
    if (waveFrequency <= 0.0 || waveFrequency.isNaN) {
      throw ArgumentError.value(
        waveFrequency,
        'waveFrequency',
        'must be > 0.0',
      );
    }
    if (waveLayers < 1) {
      throw ArgumentError.value(waveLayers, 'waveLayers', 'must be >= 1');
    }
    if (shapeSize <= 0.0 || shapeSize.isNaN) {
      throw ArgumentError.value(shapeSize, 'shapeSize', 'must be > 0.0');
    }
    if (rippleRadius <= 0.0 || rippleRadius.isNaN) {
      throw ArgumentError.value(rippleRadius, 'rippleRadius', 'must be > 0.0');
    }
    if (noiseIntensity < 0.0 || noiseIntensity > 1.0 || noiseIntensity.isNaN) {
      throw ArgumentError.value(
        noiseIntensity,
        'noiseIntensity',
        'must be between 0.0 and 1.0',
      );
    }
  }

  /// Returns a safely clamped copy of this configuration for resilient rendering.
  MotionCanvasConfig sanitized() {
    return MotionCanvasConfig(
      colors: colors.isEmpty ? ColorUtils.defaultPalette : colors,
      gradientStops: gradientStops,
      animationDuration: animationDuration <= Duration.zero
          ? const Duration(seconds: 8)
          : animationDuration,
      speed: speed.isNaN || speed.isInfinite ? 1.0 : speed.clamp(0.0, 20.0),
      intensity: intensity.isNaN ? 0.75 : intensity.clamp(0.0, 1.0),
      opacity: opacity.isNaN ? 1.0 : opacity.clamp(0.0, 1.0),
      blurRadius: blurRadius.isNaN ? 0.0 : blurRadius.clamp(0.0, 200.0),
      particleCount: particleCount < 0 ? 0 : particleCount,
      connectionDistance: connectionDistance.isNaN
          ? 0.0
          : connectionDistance.clamp(0.0, 1000.0),
      waveAmplitude:
          waveAmplitude.isNaN ? 0.0 : waveAmplitude.clamp(0.0, 500.0),
      waveFrequency:
          waveFrequency.isNaN || waveFrequency <= 0.0 ? 1.0 : waveFrequency,
      waveLayers: waveLayers < 1 ? 1 : waveLayers,
      shapeSize: shapeSize.isNaN || shapeSize <= 0.0 ? 140.0 : shapeSize,
      rippleRadius:
          rippleRadius.isNaN || rippleRadius <= 0.0 ? 180.0 : rippleRadius,
      rippleDuration: rippleDuration <= Duration.zero
          ? const Duration(milliseconds: 900)
          : rippleDuration,
      noiseIntensity:
          noiseIntensity.isNaN ? 0.15 : noiseIntensity.clamp(0.0, 1.0),
      enableGrain: enableGrain,
      direction: direction,
      curve: curve,
      blendMode: blendMode,
      backgroundColor: backgroundColor,
      performanceMode: performanceMode,
      respectReducedMotion: respectReducedMotion,
    );
  }

  /// Returns a copy of this configuration with the given fields replaced.
  MotionCanvasConfig copyWith({
    List<Color>? colors,
    List<Offset>? gradientStops,
    Duration? animationDuration,
    double? speed,
    double? intensity,
    double? opacity,
    double? blurRadius,
    int? particleCount,
    double? connectionDistance,
    double? waveAmplitude,
    double? waveFrequency,
    int? waveLayers,
    double? shapeSize,
    double? rippleRadius,
    Duration? rippleDuration,
    double? noiseIntensity,
    bool? enableGrain,
    MotionDirection? direction,
    Curve? curve,
    BlendMode? blendMode,
    Color? backgroundColor,
    MotionPerformanceMode? performanceMode,
    bool? respectReducedMotion,
  }) {
    return MotionCanvasConfig(
      colors: colors ?? this.colors,
      gradientStops: gradientStops ?? this.gradientStops,
      animationDuration: animationDuration ?? this.animationDuration,
      speed: speed ?? this.speed,
      intensity: intensity ?? this.intensity,
      opacity: opacity ?? this.opacity,
      blurRadius: blurRadius ?? this.blurRadius,
      particleCount: particleCount ?? this.particleCount,
      connectionDistance: connectionDistance ?? this.connectionDistance,
      waveAmplitude: waveAmplitude ?? this.waveAmplitude,
      waveFrequency: waveFrequency ?? this.waveFrequency,
      waveLayers: waveLayers ?? this.waveLayers,
      shapeSize: shapeSize ?? this.shapeSize,
      rippleRadius: rippleRadius ?? this.rippleRadius,
      rippleDuration: rippleDuration ?? this.rippleDuration,
      noiseIntensity: noiseIntensity ?? this.noiseIntensity,
      enableGrain: enableGrain ?? this.enableGrain,
      direction: direction ?? this.direction,
      curve: curve ?? this.curve,
      blendMode: blendMode ?? this.blendMode,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      performanceMode: performanceMode ?? this.performanceMode,
      respectReducedMotion: respectReducedMotion ?? this.respectReducedMotion,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MotionCanvasConfig &&
        listEquals(other.colors, colors) &&
        listEquals(other.gradientStops, gradientStops) &&
        other.animationDuration == animationDuration &&
        other.speed == speed &&
        other.intensity == intensity &&
        other.opacity == opacity &&
        other.blurRadius == blurRadius &&
        other.particleCount == particleCount &&
        other.connectionDistance == connectionDistance &&
        other.waveAmplitude == waveAmplitude &&
        other.waveFrequency == waveFrequency &&
        other.waveLayers == waveLayers &&
        other.shapeSize == shapeSize &&
        other.rippleRadius == rippleRadius &&
        other.rippleDuration == rippleDuration &&
        other.noiseIntensity == noiseIntensity &&
        other.enableGrain == enableGrain &&
        other.direction == direction &&
        other.curve == curve &&
        other.blendMode == blendMode &&
        other.backgroundColor == backgroundColor &&
        other.performanceMode == performanceMode &&
        other.respectReducedMotion == respectReducedMotion;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        Object.hashAll(colors),
        gradientStops == null ? null : Object.hashAll(gradientStops!),
        animationDuration,
        speed,
        intensity,
        opacity,
        blurRadius,
        particleCount,
        connectionDistance,
        waveAmplitude,
        waveFrequency,
        waveLayers,
        shapeSize,
        rippleRadius,
        rippleDuration,
        noiseIntensity,
        enableGrain,
        direction,
        curve,
        blendMode,
        backgroundColor,
        performanceMode,
        respectReducedMotion,
      ]);
}
