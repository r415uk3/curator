import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'features/account/auth_model.dart';
import 'features/account/settings_model.dart';
import 'features/home/app.dart';
import 'features/artworks/fake_artwork_repository.dart';
import 'features/artworks/http_artwork_repository.dart';
import 'features/artworks/artwork_repository.dart';
import 'features/artworks/artworks_cache.dart';
import 'features/artworks/artworks_model.dart';
import 'features/exhibition/fake_placement_repository.dart';
import 'features/exhibition/http_placement_repository.dart';
import 'features/exhibition/placement_repository.dart';
import 'features/exhibition/exhibition_model.dart';

// The composition root: the only place that names an Http... class.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // read before runApp, so the first frame already has the right theme
  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false;
  final type = await prefs.getString('defaultType');
  final avatarPath = await prefs.getString('avatarPath');

  const store = SecureStore();
  final token = await store.readToken();
  final email = await store.readEmail();

  final ArtworkRepository artworks;
  final PlacementRepository placements;
  if (Env.useFakes) {
    artworks = FakeArtworkRepository();
    placements = FakePlacementRepository();
  } else {
    artworks = HttpArtworkRepository(
      ApiClient.live(host: Env.artHost),
      ArtworksCache(),
    );
    placements = HttpPlacementRepository(
      ApiClient.live(host: Env.exhibitHost, store: store),
      path: Env.exhibitPath,
    );
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsModel(
            prefs,
            dark: dark,
            defaultType: type,
            avatarPath: avatarPath,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthModel(store, token: token, email: email),
        ),
        ChangeNotifierProvider(
          create: (_) => ArtworksModel(artworks, type: type)..load(),
        ),
        ChangeNotifierProvider(
          create: (_) {
            final model = ExhibitionModel(placements);
            // the placements belong to a signed-in user
            if (token != null) model.load();
            return model;
          },
        ),
      ],
      child: const App(),
    ),
  );
}
