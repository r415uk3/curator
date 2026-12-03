import 'package:flutter/material.dart';

import '../artwork.dart';
import 'artwork_card.dart';

class ArtworksGrid extends StatelessWidget {
  const ArtworksGrid({
    super.key,
    required this.artworks,
    required this.onRefresh,
    required this.onOpen,
  });

  final List<Artwork> artworks;
  final Future<void> Function() onRefresh;
  final ValueChanged<Artwork> onOpen;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 600) {
            return GridView.count(
              crossAxisCount: 2,
              childAspectRatio: 4,
              children: [
                for (final a in artworks)
                  ArtworkCard(artwork: a, onTap: () => onOpen(a)),
              ],
            );
          }
          return ListView.builder(
            itemCount: artworks.length,
            itemBuilder: (context, i) {
              return ArtworkCard(
                artwork: artworks[i],
                onTap: () => onOpen(artworks[i]),
              );
            },
          );
        },
      ),
    );
  }
}
