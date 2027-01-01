import 'package:flutter_multi_selector/flutter_multi_selector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Builds either field with the same arguments, so both get the same tests.
Widget _field({
  required bool sheet,
  List<String> initialValue = const [],
  ValueChanged<List<String>>? onConfirm,
  ValueChanged<List<String>>? onSelectionChanged,
  FormFieldValidator<List<String>>? validator,
  InputDecoration? decoration,
  Widget Function(BuildContext)? buttonBuilder,
  ShapeBorder? fieldShape,
  Text? buttonText,
  bool searchable = false,
  bool showSelectAll = false,
}) {
  final items = [
    MultiSelectorItem('1', 'Apple'),
    MultiSelectorItem('2', 'Banana'),
    MultiSelectorItem('3', 'Cherry'),
  ];

  if (sheet) {
    return MultiSelectorBottomSheetField<String>(
      items: items,
      initialValue: initialValue,
      onConfirm: onConfirm ?? (_) {},
      onSelectionChanged: onSelectionChanged,
      validator: validator,
      decoration: decoration,
      buttonBuilder: buttonBuilder,
      fieldShape: fieldShape,
      buttonText: buttonText,
      searchable: searchable,
      showSelectAll: showSelectAll,
    );
  }
  return MultiSelectorDialogField<String>(
    items: items,
    initialValue: initialValue,
    onConfirm: onConfirm ?? (_) {},
    onSelectionChanged: onSelectionChanged,
    validator: validator,
    decoration: decoration,
    buttonBuilder: buttonBuilder,
    fieldShape: fieldShape,
    buttonText: buttonText,
    searchable: searchable,
    showSelectAll: showSelectAll,
  );
}

Widget _app(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

void _usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(375, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  for (final sheet in [false, true]) {
    final selector =
        sheet
            ? find.byType(MultiSelectorBottomSheet<String>)
            : find.byType(MultiSelectorDialog<String>);
    final confirm = find.text(sheet ? 'DONE' : 'CONFIRM');

    Future<void> openAndConfirm(WidgetTester tester, [String? label]) async {
      await tester.tap(find.byIcon(Icons.arrow_drop_down));
      await tester.pumpAndSettle();
      if (label != null) {
        await tester.tap(
          find.descendant(of: selector, matching: find.text(label)),
        );
        await tester.pumpAndSettle();
      }
      await tester.tap(confirm);
      await tester.pumpAndSettle();
    }

    group(
      sheet ? 'MultiSelectorBottomSheetField' : 'MultiSelectorDialogField',
      () {
        testWidgets('updates when the parent changes initialValue', (
          tester,
        ) async {
          final changes = <List<String>>[];
          var selected = ['1'];
          late StateSetter setParentState;
          await tester.pumpWidget(
            _app(
              StatefulBuilder(
                builder: (context, setState) {
                  setParentState = setState;
                  return _field(
                    sheet: sheet,
                    initialValue: selected,
                    // Calling setState here must be safe.
                    onSelectionChanged:
                        (values) => setState(() => changes.add(values)),
                  );
                },
              ),
            ),
          );
          expect(find.widgetWithText(Chip, 'Apple'), findsOneWidget);

          setParentState(() => selected = ['2', '3']);
          await tester.pumpAndSettle();

          expect(find.widgetWithText(Chip, 'Apple'), findsNothing);
          expect(find.widgetWithText(Chip, 'Banana'), findsOneWidget);
          expect(find.widgetWithText(Chip, 'Cherry'), findsOneWidget);
          expect(changes, [
            ['2', '3'],
          ]);
        });

        testWidgets('keeps the selection when the parent rebuilds', (
          tester,
        ) async {
          await tester.pumpWidget(_app(_field(sheet: sheet)));
          await openAndConfirm(tester, 'Apple');
          await tester.pumpWidget(_app(_field(sheet: sheet)));
          expect(find.widgetWithText(Chip, 'Apple'), findsOneWidget);
        });

        testWidgets('opens when a plain buttonBuilder widget is tapped', (
          tester,
        ) async {
          await tester.pumpWidget(
            _app(
              _field(sheet: sheet, buttonBuilder: (_) => const Text('Pick')),
            ),
          );
          await tester.tap(find.text('Pick'));
          await tester.pumpAndSettle();
          expect(selector, findsOneWidget);
        });

        testWidgets('open() works from a button in buttonBuilder', (
          tester,
        ) async {
          await tester.pumpWidget(
            _app(
              _field(
                sheet: sheet,
                buttonBuilder:
                    (context) => FilledButton(
                      onPressed:
                          () =>
                              sheet
                                  ? MultiSelectorBottomSheetField.open(context)
                                  : MultiSelectorDialogField.open(context),
                      child: const Text('Pick'),
                    ),
              ),
            ),
          );
          await tester.tap(find.text('Pick'));
          await tester.pumpAndSettle();
          expect(selector, findsOneWidget);
        });

        testWidgets('Form.reset() restores the value and the chips', (
          tester,
        ) async {
          final formKey = GlobalKey<FormState>();
          List<String>? saved;
          await tester.pumpWidget(
            _app(
              Form(
                key: formKey,
                child: _field(
                  sheet: sheet,
                  initialValue: ['1'],
                  validator: (values) {
                    saved = values;
                    return null;
                  },
                ),
              ),
            ),
          );
          await openAndConfirm(tester, 'Banana');
          expect(find.byType(Chip), findsNWidgets(2));

          formKey.currentState!.reset();
          await tester.pumpAndSettle();
          formKey.currentState!.validate();

          expect(saved, ['1']);
          expect(find.byType(Chip), findsOneWidget);
          expect(find.widgetWithText(Chip, 'Apple'), findsOneWidget);
        });

        testWidgets('accepts a fieldShape that is not an OutlinedBorder', (
          tester,
        ) async {
          await tester.pumpWidget(
            _app(
              _field(
                sheet: sheet,
                initialValue: ['1'],
                fieldShape: Border.all(),
              ),
            ),
          );
          expect(tester.takeException(), isNull);
          expect(find.widgetWithText(Chip, 'Apple'), findsOneWidget);
        });

        testWidgets('wraps long button text', (tester) async {
          _usePhoneSize(tester);
          await tester.pumpWidget(
            _app(_field(sheet: sheet, buttonText: Text('long text ' * 20))),
          );
          expect(tester.takeException(), isNull);
        });

        testWidgets('fills the width, and fits its content when unbounded', (
          tester,
        ) async {
          _usePhoneSize(tester);
          await tester.pumpWidget(_app(_field(sheet: sheet)));
          final icon = find.byIcon(Icons.arrow_drop_down);
          expect(tester.getTopRight(icon).dx, 375 - 16);

          await tester.pumpWidget(_app(Row(children: [_field(sheet: sheet)])));
          expect(tester.takeException(), isNull);
          expect(tester.getTopRight(icon).dx, lessThan(300));

          await tester.pumpWidget(
            _app(IntrinsicWidth(child: _field(sheet: sheet))),
          );
          expect(tester.takeException(), isNull);
        });

        for (final (name, decoration, buttonBuilder) in [
          ('a decoration', const InputDecoration(), null),
          ('no decoration', null, null),
          (
            'buttonBuilder',
            const InputDecoration(),
            (BuildContext _) => const Text('Pick'),
          ),
        ]) {
          testWidgets('shows the validation message with $name', (
            tester,
          ) async {
            final formKey = GlobalKey<FormState>();
            await tester.pumpWidget(
              _app(
                Form(
                  key: formKey,
                  child: _field(
                    sheet: sheet,
                    decoration: decoration,
                    buttonBuilder: buttonBuilder,
                    validator: (_) => 'Required',
                  ),
                ),
              ),
            );
            expect(find.text('Required'), findsNothing);
            formKey.currentState!.validate();
            await tester.pumpAndSettle();
            expect(find.text('Required'), findsOneWidget);
          });
        }

        testWidgets('onSelectionChanged runs only for real changes', (
          tester,
        ) async {
          final changed = <List<String>>[];
          final confirmed = <List<String>>[];
          await tester.pumpWidget(
            _app(
              _field(
                sheet: sheet,
                onSelectionChanged: changed.add,
                onConfirm: confirmed.add,
              ),
            ),
          );

          await openAndConfirm(tester, 'Apple');
          expect(changed, [
            ['1'],
          ]);

          await openAndConfirm(tester);
          expect(changed, hasLength(1));
          expect(confirmed, hasLength(2));

          await tester.tap(find.byIcon(Icons.close));
          await tester.pumpAndSettle();
          expect(changed.last, isEmpty);
          expect(confirmed.last, isEmpty);
        });

        testWidgets('keeps its buttons above the keyboard', (tester) async {
          _usePhoneSize(tester);
          await tester.pumpWidget(
            _app(
              _field(
                sheet: sheet,
                searchable: true,
                buttonText: const Text('Go'),
              ),
            ),
          );
          await tester.tap(find.text('Go'));
          await tester.pumpAndSettle();
          tester.view.viewInsets = const FakeViewPadding(bottom: 320);
          await tester.pumpAndSettle();
          expect(tester.getBottomLeft(confirm).dy, lessThan(480));
        });

        testWidgets('fits in landscape while searching', (tester) async {
          tester.view.physicalSize = const Size(800, 360);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          List<String>? confirmed;
          await tester.pumpWidget(
            _app(
              _field(
                sheet: sheet,
                searchable: true,
                showSelectAll: true,
                buttonText: const Text('Go'),
                onConfirm: (values) => confirmed = values,
              ),
            ),
          );
          await tester.tap(find.text('Go'));
          await tester.pumpAndSettle();
          await tester.tap(find.byIcon(Icons.search));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          tester.view.viewInsets = const FakeViewPadding(bottom: 180);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          // The search box must keep its focus, or the keyboard would close.
          final input = tester.state<EditableTextState>(
            find.byType(EditableText),
          );
          expect(input.widget.focusNode.hasFocus, isTrue);
          expect(find.byType(TextField).hitTestable(), findsOneWidget);

          await tester.enterText(find.byType(TextField), 'nothing matches');
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.text('No items found'), findsOneWidget);

          await tester.enterText(find.byType(TextField), 'Ban');
          await tester.pumpAndSettle();
          await tester.tap(find.byType(Checkbox));
          await tester.pumpAndSettle();
          expect(tester.getBottomLeft(confirm).dy, lessThan(180));
          await tester.tap(confirm);
          await tester.pumpAndSettle();
          expect(confirmed, ['2']);
        });
      },
    );
  }

  testWidgets('dialogShape keeps checkboxes and dialogPadding is applied', (
    tester,
  ) async {
    const padding = EdgeInsets.all(37);
    await tester.pumpWidget(
      _app(
        MultiSelectorDialogField<String>(
          items: [MultiSelectorItem('1', 'Apple')],
          onConfirm: (_) {},
          dialogShape: const RoundedRectangleBorder(),
          dialogPadding: padding,
        ),
      ),
    );
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();

    expect(find.byType(Checkbox), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is Padding && w.padding == padding),
      findsOneWidget,
    );
  });
}
