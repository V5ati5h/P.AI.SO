import 'package:flutter_test/flutter_test.dart';
import 'package:pai_so/main.dart';

void main() {
  testWidgets('App loads without errors', (WidgetTester tester) async {
    await tester.pumpWidget(const PaiSoApp());
    expect(find.text('P.AI.SO'), findsNothing);
  });
}
