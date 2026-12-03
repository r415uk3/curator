import 'package:flutter/material.dart';

import '../placement_status.dart';

class PlacementStatusLabel extends StatelessWidget {
  const PlacementStatusLabel({super.key, required this.status});

  final PlacementStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (text, color) = switch (status) {
      PlacementStatus.hung => ('hung', colors.outline),
      PlacementStatus.today => ('hang today', colors.primary),
      PlacementStatus.upcoming => ('upcoming', colors.onSurface),
      PlacementStatus.overdue => ('overdue', colors.error),
    };
    return Text(text, style: TextStyle(color: color));
  }
}
