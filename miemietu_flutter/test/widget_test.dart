import 'package:flutter_test/flutter_test.dart';
import 'package:miemietu/main.dart';

void main() {
  testWidgets('App should start', (WidgetTester tester) async {
    await tester.pumpWidget(const MiemieTuApp());
    expect(find.text('咩咩兔'), findsWidgets);
  });
}