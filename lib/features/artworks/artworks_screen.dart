import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import 'artwork.dart';
import 'artwork_detail_screen.dart';
import 'artworks_model.dart';
import 'widgets/type_row.dart';
import 'widgets/artworks_body.dart';

class ArtworksScreen extends StatefulWidget {
  const ArtworksScreen({super.key});

  @override
  State<ArtworksScreen> createState() => _ArtworksScreenState();
}

class _ArtworksScreenState extends State<ArtworksScreen> {
  final _search = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  // wait until the user stops typing, then ask the API once
  void _onChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      context.read<ArtworksModel>().search(text);
    });
  }

  void _onSubmitted(String text) {
    _debounce?.cancel();
    context.read<ArtworksModel>().search(text);
  }

  void _clear() {
    _debounce?.cancel();
    _search.clear();
    context.read<ArtworksModel>().search('');
  }

  void _open(Artwork artwork) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: Routes.artworkDetail),
        builder: (_) =>
            ArtworkDetailScreen(artworkId: artwork.id, title: artwork.title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ArtworksModel>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: TextField(
            controller: _search,
            decoration: InputDecoration(
              hintText: 'Search the collection',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: _clear,
              ),
            ),
            textInputAction: TextInputAction.search,
            onChanged: _onChanged,
            onSubmitted: _onSubmitted,
            onTapOutside: (_) => FocusScope.of(context).unfocus(),
          ),
        ),
        TypeRow(selected: model.type, onSelected: model.setType),
        Expanded(
          child: ArtworksBody(
            loading: model.loading,
            error: model.error,
            fromCache: model.fromCache,
            artworks: model.items,
            onRetry: model.load,
            onClear: _clear,
            onOpen: _open,
          ),
        ),
      ],
    );
  }
}
