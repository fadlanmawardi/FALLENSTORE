import 'package:flutter_test/flutter_test.dart';
import 'package:fallenstore/main.dart';

void main() {
  testWidgets('App renders splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const FallenStoreApp());
    expect(find.text('FALLENSTORE'), findsOneWidget);
  });
}
