import 'package:flutter_test/flutter_test.dart';
import 'package:vision_attend/main.dart';

void main() {
  testWidgets('VisionAttend renders splash screen', (tester) async {
    await tester.pumpWidget(const VisionAttendApp());

    expect(find.text('VisionAttend'), findsOneWidget);
  });
}
