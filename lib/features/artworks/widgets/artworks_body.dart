import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/offline_banner.dart';
import '../artwork.dart';
import 'artworks_grid.dart';

class ArtworksBody extends StatelessWidget {
  const ArtworksBody({
    super.key,
    required this.loading,
    required this.error,
    required this.fromCache,
    required this.artworks,
    required this.onRetry,
    required this.onClear,
    required this.onOpen,
  });

  final bool loading;
  final ApiException? error;
  final bool fromCache;
  final List<Artwork> artworks;
  final Future<void> Function() onRetry;
  final VoidCallback onClear;
  final ValueChanged<Artwork> onOpen;

  @override
  Widget build(BuildContext context) {
    if (loading) return const LoadingView();

    final e = error;
    if (e != null) return ErrorView(error: e, onRetry: onRetry);

    return Column(
      children: [
        if (fromCache) OfflineBanner(onRetry: onRetry),
        Expanded(
          child: artworks.isEmpty
              ? EmptyView(
                  message: 'No artworks match your search',
                  actionLabel: 'Clear search',
                  onAction: onClear,
                )
              : ArtworksGrid(
                  artworks: artworks,
                  onRefresh: onRetry,
                  onOpen: onOpen,
                ),
        ),
      ],
    );
  }
}
