import 'package:curator/features/artworks/fake_artwork_repository.dart';
import 'package:curator/features/exhibition/exhibition_model.dart';
import 'package:curator/features/exhibition/fake_placement_repository.dart';
import 'package:curator/features/exhibition/placement.dart';
import 'package:curator/features/exhibition/placement_form_screen.dart';
import 'package:curator/features/exhibition/room.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('a new work is offered a free place and refused a taken one', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final model = ExhibitionModel(
      FakePlacementRepository(
        seed: [
          Placement(
            id: '1',
            title: 'Water Lilies',
            room: Room.entrance,
            position: 1,
            installOn: DateTime(2026, 12, 8),
          ),
        ],
      ),
    );
    await model.load();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: MaterialApp(
          home: PlacementFormScreen(artwork: FakeArtworkRepository.artworks[2]),
        ),
      ),
    );

    final place = find.widgetWithText(TextFormField, 'Place in the room');
    expect(
      find.descendant(of: place, matching: find.text('2')),
      findsOneWidget,
    );

    await tester.enterText(place, '1');
    await tester.pump();
    expect(
      find.text('This place in the Entrance hall is taken'),
      findsOneWidget,
    );

    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(model.items.length, 1);

    await tester.enterText(place, '2');
    await tester.pump();
    expect(find.text('This place in the Entrance hall is taken'), findsNothing);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(model.items.length, 2);
    expect(model.items.last.title, 'The Thinker');
    expect(model.items.last.position, 2);
  });
}
