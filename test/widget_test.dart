import 'package:flutter_test/flutter_test.dart';
import 'package:listenleaf/main.dart';

void main() {
  testWidgets('ListenLeaf placeholder renders', (WidgetTester tester) async {
    await tester.pumpWidget(const ListenLeafPlaceholderApp());
    expect(find.text('ListenLeaf'), findsOneWidget);
  });
}
