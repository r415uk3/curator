import 'package:flutter/material.dart';

import '../creator.dart';

class ArtworkMakers extends StatelessWidget {
  const ArtworkMakers({super.key, required this.creators});

  final List<Creator> creators;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Made by', style: Theme.of(context).textTheme.titleMedium),
        if (creators.isEmpty) const Text('Unknown maker'),
        for (final c in creators)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(c.name),
            trailing: Text(c.role ?? ''),
          ),
      ],
    );
  }
}
