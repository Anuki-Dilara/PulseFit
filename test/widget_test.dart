import 'package:flutter_test/flutter_test.dart';
import 'package:pulsefit/main.dart';

void main() {
  testWidgets('PulseFit application displays its name', (tester) async {
    await tester.pumpWidget(const PulseFitApp());

    expect(find.text('PulseFit'), findsOneWidget);
  });
}
