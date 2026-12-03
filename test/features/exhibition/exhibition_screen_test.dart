import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:curator/core/api/api_exception.dart';
import 'package:curator/features/exhibition/fake_placement_repository.dart';
import 'package:curator/features/exhibition/placement.dart';
import 'package:curator/features/exhibition/room.dart';
import 'package:curator/features/exhibition/exhibition_model.dart';
import 'package:curator/features/exhibition/exhibition_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('shows the offline view, and Retry loads the placements', (
    tester,
  ) async {
    final repo = FakePlacementRepository(
      seed: [
        Placement(
          id: '1',
          title: 'Wave',
          room: Room.annex,
          position: 2,
          installOn: DateTime(2026, 12, 9),
        ),
      ],
      error: const NoConnectionException(),
      delay: const Duration(milliseconds: 100),
    );
    final model = ExhibitionModel(repo);
    await tester.runAsync(() => model.load());

    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider.value(
          value: model,
          child: ExhibitionScreen(onBrowse: () {}),
        ),
      ),
    );

    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    repo.error = null;
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('No connection'), findsNothing);
    expect(find.text('Wave'), findsOneWidget);
  });

  testWidgets('an empty exhibition offers to browse the collection', (
    tester,
  ) async {
    var browsed = false;
    final model = ExhibitionModel(FakePlacementRepository(seed: []));
    await tester.runAsync(() => model.load());

    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider.value(
          value: model,
          child: ExhibitionScreen(onBrowse: () => browsed = true),
        ),
      ),
    );

    await tester.tap(find.text('Browse the collection'));

    expect(browsed, true);
  });
}
