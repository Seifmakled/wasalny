import 'package:flutter_test/flutter_test.dart';
import 'package:wasalny/main.dart';

void main() {
  testWidgets('home screen renders search pill and nav', (tester) async {
    await tester.pumpWidget(const WasalnyApp());

    expect(find.text('Where to?'), findsOneWidget);
    expect(find.text('Suggestions'), findsOneWidget);
    expect(find.text('Activity'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
  });
}
