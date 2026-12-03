import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../artworks/artworks_screen.dart';
import '../exhibition/exhibition_screen.dart';
import '../exhibition/widgets/exhibition_badge_icon.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_index == 0 ? 'Collection' : 'My exhibition'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, Routes.settings),
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: [
          const ArtworksScreen(),
          ExhibitionScreen(onBrowse: () => setState(() => _index = 0)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.palette_outlined),
            label: 'Collection',
          ),
          NavigationDestination(
            icon: ExhibitionBadgeIcon(),
            label: 'My exhibition',
          ),
        ],
      ),
    );
  }
}
