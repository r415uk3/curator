import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../placement.dart';
import 'placement_tile.dart';

class ExhibitionBody extends StatelessWidget {
  const ExhibitionBody({
    super.key,
    required this.loading,
    required this.error,
    required this.placements,
    required this.busyIds,
    required this.onRetry,
    required this.onBrowse,
    required this.onOpen,
    required this.onToggle,
    required this.onDelete,
  });

  final bool loading;
  final ApiException? error;
  final List<Placement> placements;
  final Set<String> busyIds;
  final Future<void> Function() onRetry;
  final VoidCallback onBrowse;
  final ValueChanged<Placement> onOpen;
  final ValueChanged<Placement> onToggle;
  final Future<void> Function(Placement placement) onDelete;

  @override
  Widget build(BuildContext context) {
    if (loading) return const LoadingView();

    final e = error;
    if (e != null) return ErrorView(error: e, onRetry: onRetry);

    if (placements.isEmpty) {
      return EmptyView(
        message: 'Your exhibition is empty',
        actionLabel: 'Browse the collection',
        onAction: onBrowse,
      );
    }

    return RefreshIndicator(
      onRefresh: onRetry,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 88),
        itemCount: placements.length,
        itemBuilder: (context, i) {
          final placement = placements[i];
          return PlacementTile(
            placement: placement,
            busy: busyIds.contains(placement.id),
            onTap: () => onOpen(placement),
            onToggle: () => onToggle(placement),
            onDelete: () => onDelete(placement),
          );
        },
      ),
    );
  }
}
