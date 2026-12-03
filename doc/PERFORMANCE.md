# Performance & Profiling Guide

`motion_canvas` is architected to minimize CPU and GPU overhead:

1. **Zero Per-Frame Widget Rebuilds**: `MotionCanvas` passes its internal `AnimationController` directly as a `repaint` listenable to `MotionCanvasPainter`. `Widget.build()` is not invoked on animation ticks.
2. **RepaintBoundary Isolation**: Each canvas is wrapped in a `RepaintBoundary` so foreground child widgets and surrounding layout layers do not repaint when the background animates.
3. **Pre-allocated Painters & Buffers**: `Paint`, `Path`, and `CanvasParticle` lists are reused across frames to avoid garbage-collection pressure.
4. **Lifecycle & Reduced Motion Awareness**: Animations automatically pause when `TickerMode` is disabled or when `MediaQuery.disableAnimations` is `true` (configurable via `respectReducedMotion`).
5. **Low-Performance Tier**: Set `performanceMode: MotionPerformanceMode.low` on older hardware to reduce particle counts, wave sampling density, and blur radii.

## Profiling Instructions

Always measure frame times in **profile mode** on real target hardware rather than debug mode:

```bash
cd example
flutter run --profile
```

Then open **Flutter DevTools** -> **Performance** -> **Frame Chart**:

- Inspect **UI** and **Raster** thread frame times against your target budget (16.6 ms for 60 FPS, 8.3 ms for 120 FPS).
- Note that `MaskFilter.blur` in `FloatingBlobs` and `Aurora` increases GPU fragment cost on high-DPI screens. Use `MotionPerformanceMode.low` or lower `blurRadius` if raster times approach your frame budget.
- For `ParticleField`, connection line checks are $O(N^2)$ where $N$ is `particleCount`. Keeping `particleCount` at 30 to 60 provides balanced visual density with minimal CPU cost.

## Benchmark Harness

To benchmark painter execution in isolation, run:

```bash
flutter test
```

Add custom `Stopwatch` frame-time measurements in profile builds around `MotionCanvas` with your target `MotionCanvasConfig` to validate your specific device and screen resolution.
