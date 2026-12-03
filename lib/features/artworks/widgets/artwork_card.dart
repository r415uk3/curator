import 'package:flutter/material.dart';

import '../artwork.dart';
import 'artwork_thumb.dart';

class ArtworkCard extends StatelessWidget {
  const ArtworkCard({super.key, required this.artwork, required this.onTap});

  final Artwork artwork;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final details = [?artwork.artist, ?artwork.date].join(' · ');

    return ListTile(
      leading: ArtworkThumb(url: artwork.imageUrl),
      title: Text(artwork.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: details.isEmpty
          ? null
          : Text(details, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: artwork.onView
          ? const Tooltip(
              message: 'On view in the museum',
              child: Icon(Icons.visibility_outlined, size: 18),
            )
          : null,
      onTap: onTap,
    );
  }
}
