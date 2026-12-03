## 1.1.0

* Added `MotionEffect.starfield` (`StarfieldBackground` & `StarfieldPainter`) for 3D perspective twinkling starfields with motion streaks and pointer steering.
* Added `LayeredMotionCanvas` and `MotionCanvasLayer` for declaratively stacking multiple animated effects within a single `RepaintBoundary`.
* Added **Starfield Warp** to the Motion Canvas Studio example app.

## 1.0.2

* Added pub.dev and MIT license badges, an Effect Reference table, and a Combining Effects & Theming guide to `README.md`.
* Pinned `README.md` screenshot URLs to `v1.0.2` for reliable image caching on pub.dev.

## 1.0.1

* Shortened `pubspec.yaml` package description to meet pub.dev 180-character limit.
* Updated Studio screenshots with bundled Roboto and MaterialIcons rendering.

## 1.0.0

* Initial production release of `motion_canvas`.
* Implemented seven `CustomPainter`-based animated visual effects:
  * `MotionEffect.meshGradient` (`MeshGradientBackground`)
  * `MotionEffect.liquidWaves` (`LiquidWaveBackground`)
  * `MotionEffect.floatingBlobs` (`FloatingBlobsBackground`)
  * `MotionEffect.particleField` (`ParticleFieldBackground`)
  * `MotionEffect.aurora` (`AuroraBackground`)
  * `MotionEffect.ripple` (`RippleBackground`)
  * `MotionEffect.noise` (`NoiseBackground`)
* Added `MotionCanvasController` for programmatic playback (`play`, `pause`, `resume`, `stop`, `reset`), live color updates, intensity updates, and speed scaling.
* Added `MotionInteraction` supporting touch attraction/repulsion, mouse hover, tap ripples, and optional gyroscope tilt stream parallax with graceful fallback.
* Added `MotionCanvasTheme`, `MotionPerformanceMode`, `TickerMode` awareness, and reduced-motion (`MediaQuery.disableAnimations`) support.
* Added the `Motion Canvas Studio` example application in `example/`.
