import 'package:flutter_test/flutter_test.dart';
import 'package:khedma/main.dart';

void main() {
  testWidgets('app shell renders', (tester) async {
    await tester.pumpWidget(const KhedmaApp());
    expect(find.text('Khedma'), findsOneWidget);
  });
}
