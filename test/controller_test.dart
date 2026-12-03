import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_canvas/motion_canvas.dart';

void main() {
  group('MotionCanvasController', () {
    test('supports play, pause, resume, stop, and reset lifecycle', () {
      final controller = MotionCanvasController(autoPlay: false);
      expect(controller.isPaused, isTrue);
      expect(controller.isPlaying, isFalse);

      controller.play();
      expect(controller.isPlaying, isTrue);

      controller.pause();
      expect(controller.isPaused, isTrue);

      controller.resume();
      expect(controller.isPlaying, isTrue);

      controller.stop();
      expect(controller.isStopped, isTrue);
      expect(controller.progress, 0.0);

      controller.play();
      controller.reset();
      expect(controller.progress, 0.0);
      expect(controller.isPlaying, isTrue);

      controller.dispose();
      expect(controller.isDisposed, isTrue);
    });

    test('updates colors, intensity, and speed with validation', () {
      final controller = MotionCanvasController();
      controller.changeColors(const <Color>[
        Color(0xFFFF0000),
        Color(0xFF00FF00),
      ]);
      expect(controller.colors, hasLength(2));

      controller.updateIntensity(0.42);
      expect(controller.intensity, 0.42);

      controller.setAnimationSpeed(2.5);
      expect(controller.speed, 2.5);

      expect(
        () => controller.changeColors(const <Color>[]),
        throwsArgumentError,
      );
      expect(
        () => controller.setAnimationSpeed(-1.0),
        throwsArgumentError,
      );
      expect(
        () => controller.updateIntensity(double.nan),
        throwsArgumentError,
      );

      controller.dispose();
    });

    testWidgets('drives MotionCanvas widget and disposes cleanly',
        (tester) async {
      final controller = MotionCanvasController();

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MotionCanvas(
            effect: MotionEffect.meshGradient,
            controller: controller,
            child: const Text('Controlled'),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 120));
      expect(controller.isPlaying, isTrue);

      controller.pause();
      await tester.pump(const Duration(milliseconds: 50));
      expect(controller.isPaused, isTrue);

      controller.changeColors(const <Color>[
        Color(0xFF22D3EE),
        Color(0xFF0F172A),
      ]);
      controller.updateIntensity(0.5);
      controller.setAnimationSpeed(2.0);
      controller.resume();
      await tester.pump(const Duration(milliseconds: 80));

      // Remove widget before disposing controller to verify clean detach.
      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
      expect(controller.isDisposed, isTrue);
    });
  });
}
