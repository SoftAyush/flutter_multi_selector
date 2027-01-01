import 'package:flutter_multi_selector_example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Example app shows every section', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('MultiSelector Demo'), findsOneWidget);

    expect(find.text('1. Searchable List & Select All'), findsOneWidget);
    expect(find.text('2. Chip Mode & Validation'), findsOneWidget);
    expect(find.text('3. Custom Styling & Colors'), findsOneWidget);
    expect(find.text('4. BottomSheet — Searchable List'), findsOneWidget);
    expect(find.text('5. BottomSheet — Chip Mode & Colors'), findsOneWidget);

    expect(find.text('Select Fruits'), findsOneWidget);
    expect(find.text('Submit Form'), findsOneWidget);
  });

  testWidgets('Reset button clears the selection', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byIcon(Icons.arrow_drop_down).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('CONFIRM'));
    await tester.pumpAndSettle();
    expect(find.byType(Chip), findsOneWidget);

    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pumpAndSettle();
    expect(find.byType(Chip), findsNothing);
  });
}
