import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:curator/core/api/api_exception.dart';
import 'package:curator/features/artworks/fake_artwork_repository.dart';
import 'package:curator/features/artworks/artworks_model.dart';
import 'package:curator/features/artworks/artworks_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('shows the offline view, and Retry loads the list', (
    tester,
  ) async {
    final repo = FakeArtworkRepository(
      error: const NoConnectionException(),
      delay: const Duration(milliseconds: 100),
    );
    final model = ArtworksModel(repo);
    // widget tests run on a fake clock; runAsync lets this first load
    // really wait its 100 ms
    await tester.runAsync(() => model.load());

    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider.value(
          value: model,
          child: const Scaffold(body: ArtworksScreen()),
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
    expect(find.text('The Thinker'), findsOneWidget);
  });
}
