import 'package:flutter_test/flutter_test.dart';
import 'package:motion_canvas_studio/main.dart';

void main() {
  testWidgets('Motion Canvas Studio renders HomeScreen', (tester) async {
    await tester.pumpWidget(const MotionCanvasStudioApp());
    expect(find.text('Motion Canvas Studio'), findsOneWidget);
    expect(find.text('Mesh Gradient'), findsOneWidget);
  });
}
