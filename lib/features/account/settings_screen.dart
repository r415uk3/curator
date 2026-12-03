import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../artworks/artwork_types.dart';
import '../exhibition/exhibition_model.dart';
import 'auth_model.dart';
import 'profile_photo.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final auth = context.read<AuthModel>();
    final placements = context.read<ExhibitionModel>();
    Navigator.popUntil(context, (route) => route.isFirst);
    await auth.logout();
    placements.clear();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ProfilePhoto(),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.dark,
            onChanged: settings.setDark,
          ),
          DropdownButtonFormField<String?>(
            initialValue: settings.defaultType,
            decoration: const InputDecoration(
              labelText: 'Type shown when the app opens',
            ),
            items: [
              const DropdownMenuItem(value: null, child: Text('All types')),
              for (final c in artworkTypes)
                DropdownMenuItem(value: c, child: Text(c)),
            ],
            onChanged: settings.setDefaultType,
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.pushNamed(context, Routes.about),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => _signOut(context),
          ),
        ],
      ),
    );
  }
}
