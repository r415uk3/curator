import 'package:flutter/material.dart';

class ArtworkThumb extends StatelessWidget {
  const ArtworkThumb({super.key, required this.url, this.size = 56});

  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    const icon = Icon(Icons.image_outlined);
    final link = url;

    // the coloured box is there from the first frame; the picture
    // arrives on top of it
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: size,
        height: size,
        color: Theme.of(context).colorScheme.secondaryContainer,
        child: link == null
            ? icon
            : Image.network(
                link,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => icon,
              ),
      ),
    );
  }
}
