import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_error_text.dart';
import '../../core/api/api_exception.dart';
import '../../core/routes.dart';
import 'placement.dart';
import 'placement_form_screen.dart';
import 'exhibition_model.dart';
import 'widgets/exhibition_body.dart';

class ExhibitionScreen extends StatelessWidget {
  const ExhibitionScreen({super.key, required this.onBrowse});

  final VoidCallback onBrowse;

  void _showMessage(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _openForm(BuildContext context, Placement? placement) async {
    final saved = await Navigator.push<Placement>(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: Routes.placementForm),
        builder: (_) => PlacementFormScreen(placement: placement),
      ),
    );
    if (saved == null) return;
    if (!context.mounted) return;
    _showMessage(context, 'Saved ${saved.title}');
  }

  Future<void> _toggle(BuildContext context, Placement placement) async {
    try {
      await context.read<ExhibitionModel>().toggleHung(placement);
    } on ApiException catch (e) {
      if (!context.mounted) return;
      _showMessage(context, apiErrorText(e));
    }
  }

  Future<void> _delete(BuildContext context, Placement placement) async {
    final model = context.read<ExhibitionModel>();
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove this work from the exhibition?'),
        content: Text(placement.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (yes != true) return;

    try {
      await model.remove(placement.id);
    } on ApiException catch (e) {
      if (!context.mounted) return;
      _showMessage(context, apiErrorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ExhibitionModel>();

    return Scaffold(
      body: ExhibitionBody(
        loading: model.loading,
        error: model.error,
        placements: model.sorted,
        busyIds: model.busyIds,
        onRetry: model.load,
        onBrowse: onBrowse,
        onOpen: (placement) => _openForm(context, placement),
        onToggle: (placement) => _toggle(context, placement),
        onDelete: (placement) => _delete(context, placement),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context, null),
        child: const Icon(Icons.add),
      ),
    );
  }
}
