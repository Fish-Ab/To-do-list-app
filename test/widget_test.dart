import 'package:flutter_test/flutter_test.dart';
import 'package:daylist/main.dart';

void main() {
  testWidgets('shows the sample todos', (tester) async {
    await tester.pumpWidget(const TodoApp());

    expect(find.text('To do list'), findsOneWidget);
    expect(find.text('Buy groceries'), findsOneWidget);
    expect(find.text('Read a few pages'), findsOneWidget);
  });
}
