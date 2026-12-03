import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/api_exception.dart';
import '../../core/routes.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../exhibition/placement.dart';
import '../exhibition/placement_form_screen.dart';
import 'artwork.dart';
import 'artworks_model.dart';
import 'widgets/artwork_detail_body.dart';

class ArtworkDetailScreen extends StatefulWidget {
  const ArtworkDetailScreen({
    super.key,
    required this.artworkId,
    required this.title,
  });

  final int artworkId;
  final String title;

  @override
  State<ArtworkDetailScreen> createState() => _ArtworkDetailScreenState();
}

class _ArtworkDetailScreenState extends State<ArtworkDetailScreen> {
  Artwork? _artwork;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final model = context.read<ArtworksModel>();
    try {
      final artwork = await model.details(widget.artworkId);
      // the screen may have been closed while the request was in flight
      if (!mounted) return;
      setState(() => _artwork = artwork);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e);
    }
  }

  void _retry() {
    setState(() => _error = null);
    _load();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _openLink(String link) async {
    final uri = Uri.tryParse(link);
    var opened = false;
    if (uri != null && uri.scheme == 'https') {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    if (!mounted) return;
    if (!opened) _showMessage('Could not open the link');
  }

  Future<void> _addToExhibition(Artwork artwork) async {
    final saved = await Navigator.push<Placement>(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: Routes.placementForm),
        builder: (_) => PlacementFormScreen(artwork: artwork),
      ),
    );
    if (saved == null) return;
    if (!mounted) return;
    _showMessage('${saved.title} goes to the ${saved.room.label}');
  }

  @override
  Widget build(BuildContext context) {
    final artwork = _artwork;
    final error = _error;

    Widget body;
    if (error != null) {
      body = ErrorView(error: error, onRetry: _retry);
    } else if (artwork == null) {
      body = const LoadingView();
    } else {
      body = ArtworkDetailBody(artwork: artwork, onOpenLink: _openLink);
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: body,
      floatingActionButton: artwork == null
          ? null
          : FloatingActionButton.extended(
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text('Add to my exhibition'),
              onPressed: () => _addToExhibition(artwork),
            ),
    );
  }
}
