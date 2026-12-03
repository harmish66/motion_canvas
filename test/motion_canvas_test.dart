import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_canvas/motion_canvas.dart';

void main() {
  group('MotionCanvasConfig', () {
    test('provides sensible defaults', () {
      const config = MotionCanvasConfig();
      expect(config.colors, isNotEmpty);
      expect(config.animationDuration, const Duration(seconds: 8));
      expect(config.speed, 1.0);
      expect(config.intensity, 0.75);
      expect(config.opacity, 1.0);
      expect(config.particleCount, 45);
      expect(config.waveLayers, 3);
      expect(config.respectReducedMotion, isTrue);
      expect(() => config.validate(), returnsNormally);
    });

    test('validate throws ArgumentError for invalid configurations', () {
      expect(
        () => const MotionCanvasConfig(speed: -1.0).validate(),
        throwsArgumentError,
      );
      expect(
        () => const MotionCanvasConfig(intensity: 1.5).validate(),
        throwsArgumentError,
      );
      expect(
        () => const MotionCanvasConfig(opacity: -0.1).validate(),
        throwsArgumentError,
      );
      expect(
        () => const MotionCanvasConfig(particleCount: -5).validate(),
        throwsArgumentError,
      );
      expect(
        () => const MotionCanvasConfig(waveLayers: 0).validate(),
        throwsArgumentError,
      );
      expect(
        () => const MotionCanvasConfig(
          animationDuration: Duration.zero,
        ).validate(),
        throwsArgumentError,
      );
      expect(
        () => const MotionCanvasConfig(rippleRadius: 0).validate(),
        throwsArgumentError,
      );
    });

    test('sanitized clamps invalid values safely', () {
      final safe = const MotionCanvasConfig(
        colors: <Color>[],
        speed: -2.0,
        intensity: 3.0,
        opacity: -0.5,
        particleCount: -10,
        waveLayers: 0,
        animationDuration: Duration.zero,
      ).sanitized();

      expect(safe.colors, isNotEmpty);
      expect(safe.speed, 0.0);
      expect(safe.intensity, 1.0);
      expect(safe.opacity, 0.0);
      expect(safe.particleCount, 0);
      expect(safe.waveLayers, 1);
      expect(safe.animationDuration, const Duration(seconds: 8));
      expect(() => safe.validate(), returnsNormally);
    });

    test('copyWith and equality work as expected', () {
      const a = MotionCanvasConfig(speed: 1.5, intensity: 0.6);
      final b = a.copyWith(intensity: 0.9);
      expect(a == b, isFalse);
      expect(b.speed, 1.5);
      expect(b.intensity, 0.9);
    });
  });

  group('MotionCanvas widgets', () {
    testWidgets('renders all MotionEffect variants with child', (tester) async {
      for (final effect in MotionEffect.values) {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: MotionCanvas(
              effect: effect,
              config: const MotionCanvasConfig(
                colors: <Color>[Color(0xFF0EA5E9), Color(0xFF14B8A6)],
                backgroundColor: Color(0xFF070B16),
              ),
              child: Text('Child-${effect.name}'),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Child-${effect.name}'), findsOneWidget);
      }
    });

    testWidgets('renders all dedicated background widgets', (tester) async {
      final widgets = <Widget>[
        const MeshGradientBackground(child: Text('mesh')),
        const LiquidWaveBackground(child: Text('waves')),
        const FloatingBlobsBackground(child: Text('blobs')),
        const ParticleFieldBackground(child: Text('particles')),
        const AuroraBackground(child: Text('aurora')),
        const RippleBackground(child: Text('ripple')),
        const NoiseBackground(child: Text('noise')),
        const StarfieldBackground(child: Text('starfield')),
        const LayeredMotionCanvas(
          layers: <MotionCanvasLayer>[
            MotionCanvasLayer(effect: MotionEffect.meshGradient),
            MotionCanvasLayer(effect: MotionEffect.starfield),
          ],
          child: Text('layered'),
        ),
      ];

      for (final widget in widgets) {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: widget,
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(find.text('layered'), findsOneWidget);
    });

    testWidgets('inherits MotionCanvasTheme when using default config',
        (tester) async {
      const themeData = MotionCanvasThemeData.aurora();
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: MotionCanvasTheme(
            data: themeData,
            child: MotionCanvas(
              effect: MotionEffect.aurora,
              child: Text('Themed'),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Themed'), findsOneWidget);
    });

    testWidgets('respects reduced motion and ticker disable without errors',
        (tester) async {
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: TickerMode(
              enabled: false,
              child: MotionCanvas(
                effect: MotionEffect.particleField,
                child: Text('Static'),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Static'), findsOneWidget);
    });
  });
}
