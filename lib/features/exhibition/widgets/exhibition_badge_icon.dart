import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../exhibition_model.dart';

class ExhibitionBadgeIcon extends StatelessWidget {
  const ExhibitionBadgeIcon({super.key});

  @override
  Widget build(BuildContext context) {
    // select, not watch: the navigation bar icon rebuilds only when the
    // number of works still to hang changes, not on every notifyListeners
    // of ExhibitionModel (loading, busy ids, an edited wall label)
    final open = context.select<ExhibitionModel, int>((m) => m.openCount);

    return Badge(
      isLabelVisible: open > 0,
      label: Text('$open'),
      child: const Icon(Icons.museum_outlined),
    );
  }
}
