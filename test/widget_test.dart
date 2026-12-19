// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:daylist/main.dart';

void main() {
  testWidgets('shows a simple task list', (WidgetTester tester) async {
    await tester.pumpWidget(const TodoApp());

    expect(find.text('To do list'), findsOneWidget);
    expect(find.text('You have no todos yet.'), findsOneWidget);
    expect(find.text('Add your first todo'), findsOneWidget);
  });
}
