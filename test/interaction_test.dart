import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_canvas/motion_canvas.dart';

void main() {
  group('MotionInteraction', () {
    testWidgets('touch tap and drag work on ParticleField and Ripple',
        (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: 300,
            height: 300,
            child: RippleBackground(
              interaction: MotionInteraction(
                enableTouch: true,
                enableRippleOnTap: true,
              ),
              child: Text('TapArea'),
            ),
          ),
        ),
      );

      await tester.tapAt(const Offset(150, 150));
      await tester.pump(const Duration(milliseconds: 120));

      final gesture = await tester.startGesture(const Offset(100, 100));
      await gesture.moveBy(const Offset(50, 40));
      await tester.pump(const Duration(milliseconds: 80));
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 80));

      expect(find.text('TapArea'), findsOneWidget);
    });

    testWidgets('mouse hover updates interaction cleanly', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: 300,
            height: 300,
            child: ParticleFieldBackground(
              interaction: MotionInteraction(enableMouse: true),
              child: Text('HoverArea'),
            ),
          ),
        ),
      );

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await tester.pump();
      await gesture.moveTo(const Offset(120, 140));
      await tester.pump(const Duration(milliseconds: 60));

      expect(find.text('HoverArea'), findsOneWidget);
    });

    testWidgets('gyroscope tiltStream updates parallax and handles errors',
        (tester) async {
      final streamController = StreamController<Offset>();
      addTearDown(streamController.close);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: 300,
            height: 300,
            child: MotionCanvas(
              effect: MotionEffect.meshGradient,
              interaction: const MotionInteraction(
                enableGyroscope: true,
                gyroscopeSensitivity: 20.0,
              ),
              tiltStream: streamController.stream,
              child: const Text('TiltArea'),
            ),
          ),
        ),
      );

      streamController.add(const Offset(0.5, -0.5));
      await tester.pump(const Duration(milliseconds: 50));

      streamController.addError(Exception('sensor unavailable'));
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('TiltArea'), findsOneWidget);
    });
  });
}
