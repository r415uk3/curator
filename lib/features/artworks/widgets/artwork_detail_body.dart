import 'package:flutter/material.dart';

import '../artwork.dart';
import 'artwork_makers.dart';

class ArtworkDetailBody extends StatelessWidget {
  const ArtworkDetailBody({
    super.key,
    required this.artwork,
    required this.onOpenLink,
  });

  final Artwork artwork;
  final ValueChanged<String> onOpenLink;

  // the museum's texts carry a few <em> tags
  String _plain(String text) => text.replaceAll(RegExp('<[^>]+>'), '');

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleMedium;
    final imageUrl = artwork.imageUrl;
    final page = artwork.page;
    final fact = artwork.didYouKnow;
    final location = artwork.location;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        if (imageUrl != null)
          Image.network(
            imageUrl,
            height: 260,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final label in [
              ?artwork.type,
              ?artwork.date,
              ?artwork.technique,
              ?artwork.culture,
            ])
              Chip(label: Text(label)),
          ],
        ),
        const SizedBox(height: 8),
        ArtworkMakers(creators: artwork.creators),
        const SizedBox(height: 8),
        Text('About', style: titleStyle),
        const SizedBox(height: 4),
        Text(_plain(artwork.description ?? 'The museum has no text for it.')),
        if (fact != null) ...[
          const SizedBox(height: 12),
          Text('Did you know', style: titleStyle),
          const SizedBox(height: 4),
          Text(_plain(fact)),
        ],
        const SizedBox(height: 12),
        Text(
          location == null
              ? 'Not on view in the museum now'
              : 'On view: $location',
        ),
        const SizedBox(height: 16),
        if (page != null)
          OutlinedButton.icon(
            icon: const Icon(Icons.open_in_new),
            label: const Text('Open the museum page'),
            onPressed: () => onOpenLink(page),
          ),
      ],
    );
  }
}
