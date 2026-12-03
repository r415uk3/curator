import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:curator/main.dart' as app;

// Run with the fakes, on a device or a simulator:
// flutter test integration_test --dart-define=USE_FAKES=true
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> tapSave(WidgetTester tester) async {
    // with the keyboard open the button is scrolled out and not built
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final save = find.widgetWithText(ElevatedButton, 'Save');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
  }

  Future<void> look(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await Future<void>.delayed(const Duration(seconds: 4));
  }

  testWidgets('sign in, add an artwork, see it in the exhibition', (
    tester,
  ) async {
    await app.main();
    await tester.pumpAndSettle();

    if (find.text('Password').evaluate().isNotEmpty) {
      await tester.enterText(find.byType(TextFormField).first, 'ali@kbtu.kz');
      await tester.enterText(find.byType(TextFormField).last, 'long-enough');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
      await tester.pumpAndSettle(const Duration(seconds: 2));
    }

    expect(find.text('Water Lilies (Agapanthus)'), findsOneWidget);
    await look(tester);

    await tester.tap(find.text('The Thinker'));
    await look(tester);
    expect(find.text('Made by'), findsOneWidget);

    await tester.tap(find.text('Add to my exhibition'));
    await look(tester);

    // place 1 of the entrance hall is already taken in the fake data
    await tapSave(tester);
    await look(tester);
    expect(
      find.text('This place in the Entrance hall is taken'),
      findsOneWidget,
    );

    await tester.enterText(find.widgetWithText(TextFormField, '1'), '2');
    await tester.pumpAndSettle();
    await tapSave(tester);
    await look(tester);
    expect(find.textContaining('goes to the'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('My exhibition'));
    await look(tester);
    expect(find.text('The Thinker'), findsOneWidget);
    expect(find.text('Entrance hall · place 2'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.settings));
    await look(tester);
    await tester.tap(find.text('About'));
    await look(tester);
  });
}
