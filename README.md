# Motion Canvas

[![pub package](https://img.shields.io/pub/v/motion_canvas.svg)](https://pub.dev/packages/motion_canvas)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)

A lightweight, customizable animated background and visual effects library for Flutter. Build interactive mesh gradients, liquid waves, floating blobs, particle fields, aurora curtains, touch ripples, and film-grain noise overlays without writing complex `CustomPainter`, `AnimationController`, or shader boilerplate.

## Features

- **8 Built-in Effects**:
  - `MeshGradientBackground` (`MotionEffect.meshGradient`)
  - `LiquidWaveBackground` (`MotionEffect.liquidWaves`)
  - `FloatingBlobsBackground` (`MotionEffect.floatingBlobs`)
  - `ParticleFieldBackground` (`MotionEffect.particleField`)
  - `AuroraBackground` (`MotionEffect.aurora`)
  - `RippleBackground` (`MotionEffect.ripple`)
  - `NoiseBackground` (`MotionEffect.noise`)
  - `StarfieldBackground` (`MotionEffect.starfield`)
- **Layered Composition**: `LayeredMotionCanvas` + `MotionCanvasLayer` to stack multiple effects in a single `RepaintBoundary`.
- **Zero Unnecessary Dependencies**: Built purely on the Flutter SDK (`flutter/widgets.dart`).
- **Programmatic Controller**: `MotionCanvasController` for play, pause, resume, stop, reset, live color updates, intensity, and speed control.
- **Interactive Input**: `MotionInteraction` for touch attraction/repulsion, desktop/web mouse hover, tap ripples, and optional gyroscope tilt stream parallax.
- **Performance-First Architecture**: `RepaintBoundary` isolation, reusable `Paint`/`Path` buffers, `TickerMode` & reduced-motion support, and `MotionPerformanceMode.low` for older devices.

## Screenshots & Demo

Run the included **Motion Canvas Studio** app in `example/` to preview, customize, and export code for all 7 effects.

| Home Grid | Effect Preview | Customization |
| :---: | :---: | :---: |
| ![Home Grid](https://raw.githubusercontent.com/harmish66/motion_canvas/v1.0.2/doc/screenshots/home.png) | ![Effect Preview](https://raw.githubusercontent.com/harmish66/motion_canvas/v1.0.2/doc/screenshots/preview.png) | ![Customization](https://raw.githubusercontent.com/harmish66/motion_canvas/v1.0.2/doc/screenshots/customize.png) |

## Effect Reference

| Effect | Dedicated Widget | Key Parameters | Best For |
| --- | --- | --- | --- |
| `MotionEffect.meshGradient` | `MeshGradientBackground` | `colors`, `gradientStops`, `direction` | Hero banners, auth screens |
| `MotionEffect.liquidWaves` | `LiquidWaveBackground` | `waveAmplitude`, `waveFrequency`, `waveLayers` | Audio/wellness apps, footers |
| `MotionEffect.floatingBlobs` | `FloatingBlobsBackground` | `shapeSize`, `blurRadius`, `blobCount` | Onboarding, ambient cards |
| `MotionEffect.particleField` | `ParticleFieldBackground` | `particleCount`, `connectionDistance` | Tech/AI dashboards, interactive headers |
| `MotionEffect.aurora` | `AuroraBackground` | `waveLayers`, `blurRadius`, `colors` | Dark-mode showcases, splash screens |
| `MotionEffect.ripple` | `RippleBackground` | `rippleRadius`, `rippleDuration` | Tactile surfaces, tap feedback |
| `MotionEffect.noise` | `NoiseBackground` | `noiseIntensity`, `enableGrain` | Subtle film-grain texture overlays |
| `MotionEffect.starfield` | `StarfieldBackground` | `starCount`, `intensity`, `colors` | Space themes, 3D hero backgrounds |

## Installation

Add `motion_canvas` to your `pubspec.yaml`:

```yaml
dependencies:
  motion_canvas: ^1.1.0
```

Then run:

```bash
flutter pub get
```

## Quick Start

```dart
import 'package:flutter/widgets.dart';
import 'package:motion_canvas/motion_canvas.dart';

class MyHeroSection extends StatelessWidget {
  const MyHeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    return MotionCanvas(
      effect: MotionEffect.meshGradient,
      config: const MotionCanvasConfig(
        colors: <Color>[
          Color(0xFF0EA5E9),
          Color(0xFF14B8A6),
          Color(0xFF0F172A),
        ],
        animationDuration: Duration(seconds: 8),
        intensity: 0.8,
      ),
      child: const Center(
        child: Text('Hello Motion Canvas'),
      ),
    );
  }
}
```

## Dedicated Effect Widgets

Each effect also ships as a standalone widget with tailored parameters:

```dart
const MeshGradientBackground(
  colors: <Color>[Color(0xFF0EA5E9), Color(0xFF14B8A6), Color(0xFF3B82F6)],
  child: YourWidget(),
);

const LiquidWaveBackground(
  waveAmplitude: 32.0,
  waveFrequency: 1.5,
  waveLayers: 3,
  child: YourWidget(),
);

const FloatingBlobsBackground(
  shapeSize: 140.0,
  blurRadius: 36.0,
  blobCount: 6,
  child: YourWidget(),
);

const ParticleFieldBackground(
  particleCount: 45,
  connectionDistance: 120.0,
  child: YourWidget(),
);

const AuroraBackground(
  waveLayers: 3,
  blurRadius: 42.0,
  child: YourWidget(),
);

const RippleBackground(
  rippleRadius: 180.0,
  rippleDuration: Duration(milliseconds: 900),
  child: YourWidget(),
);

const NoiseBackground(
  noiseIntensity: 0.2,
  enableGrain: true,
  child: YourWidget(),
);
```

## Controller Usage

Use `MotionCanvasController` to control playback and update parameters dynamically:

```dart
final controller = MotionCanvasController();

// Playback controls
controller.pause();
controller.resume();
controller.stop();
controller.reset();
controller.play();

// Live visual updates
controller.changeColors(const <Color>[
  Color(0xFF22D3EE),
  Color(0xFF2DD4BF),
  Color(0xFF0F172A),
]);
controller.updateIntensity(0.9);
controller.setAnimationSpeed(1.5);

// Always dispose when done
controller.dispose();
```

## Interaction Configuration

```dart
MotionCanvas(
  effect: MotionEffect.particleField,
  interaction: const MotionInteraction(
    enableTouch: true,
    enableMouse: true,
    enableGyroscope: false,
    touchStrength: 0.7,
    mouseInfluenceRadius: 150.0,
    enableRippleOnTap: true,
    repelOnTouch: false,
  ),
  child: const YourWidget(),
)
```

For hardware gyroscope parallax, pass an optional normalized `Stream<Offset>` (`-1.0` to `1.0` per axis) via `tiltStream`. On platforms without a stream, `MotionCanvas` falls back gracefully without requesting device permissions.

## Combining Effects & Theming

Layer multiple effects together (for example, an animated mesh gradient with a subtle film-grain overlay), or share defaults across a subtree with `MotionCanvasTheme`:

```dart
MotionCanvasTheme(
  data: const MotionCanvasThemeData.aurora(),
  child: Stack(
    fit: StackFit.expand,
    children: const <Widget>[
      AuroraBackground(),
      NoiseBackground(noiseIntensity: 0.14, opacity: 0.5),
      Center(child: Text('Layered Motion Canvas')),
    ],
  ),
)
```

## Customization Options

`MotionCanvasConfig` supports:
- `colors` & `gradientStops`
- `animationDuration`, `speed`, `curve`, `direction`
- `intensity`, `opacity`, `blurRadius`, `blendMode`, `backgroundColor`
- `particleCount`, `connectionDistance`, `shapeSize`
- `waveAmplitude`, `waveFrequency`, `waveLayers`
- `rippleRadius`, `rippleDuration`
- `noiseIntensity`, `enableGrain`
- `performanceMode` (`auto`, `high`, `balanced`, `low`)
- `respectReducedMotion`

## Platform Compatibility

| Platform | Supported | Notes |
| --- | --- | --- |
| Android | Yes | Full `CustomPainter` support |
| iOS | Yes | Full `CustomPainter` support |
| Web | Yes | Mouse hover and touch supported |
| macOS | Yes | Mouse hover and pointer parallax supported |
| Windows | Yes | Mouse hover and pointer parallax supported |
| Linux | Yes | Mouse hover and pointer parallax supported |

## Performance Recommendations

See [doc/PERFORMANCE.md](doc/PERFORMANCE.md) for profiling instructions using `flutter run --profile` and Flutter DevTools.

- Use `MotionPerformanceMode.low` on entry-level devices.
- Keep `particleCount` between 30 and 60 when `connectionDistance > 0`.
- Prefer `MotionCanvasTheme` to share consistent configurations across screens.

## Troubleshooting

- **Animation is static**: Check if your device/OS has "Reduce Motion" enabled (`MediaQuery.disableAnimations`) or if `TickerMode` is disabled. Set `respectReducedMotion: false` in `MotionCanvasConfig` if you want to override OS reduced-motion settings.
- **High GPU usage on older devices**: Reduce `blurRadius` or set `performanceMode: MotionPerformanceMode.low`.

## License

Released under the [MIT License](LICENSE).
