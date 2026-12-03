import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import 'auth_model.dart';
import 'settings_model.dart';

class ProfilePhoto extends StatefulWidget {
  const ProfilePhoto({super.key});

  @override
  State<ProfilePhoto> createState() => _ProfilePhotoState();
}

class _ProfilePhotoState extends State<ProfilePhoto> {
  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pick(ImageSource source) async {
    final settings = context.read<SettingsModel>();
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1024,
      imageQuality: 85,
    );
    // Cancel in the camera or the gallery gives null
    if (picked == null) return;

    // the picker saves into a temporary folder; the photo is kept in documents
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/avatar.jpg';
    await File(picked.path).copy(path);
    await FileImage(File(path)).evict();
    await settings.setAvatarPath(path);
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _takePhoto() async {
    final status = await Permission.camera.request();
    if (!mounted) return;

    switch (status) {
      case PermissionStatus.granted:
      case PermissionStatus.limited:
        await _pick(ImageSource.camera);
      case PermissionStatus.denied:
        _showMessage('We need the camera to take your profile photo');
      case PermissionStatus.permanentlyDenied:
        await _showSettingsDialog();
      case PermissionStatus.restricted:
      case PermissionStatus.provisional:
        _showMessage('The camera is not allowed on this device');
    }
  }

  Future<void> _showSettingsDialog() async {
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Camera is turned off'),
        content: const Text(
          'You said No to the camera. To take a profile photo, '
          'allow the camera in the app settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Not now'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (open == true) {
      await openAppSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = context.watch<SettingsModel>().avatarPath;
    final email = context.watch<AuthModel>().email ?? '?';
    final hasPhoto = path != null && File(path).existsSync();

    return Column(
      children: [
        CircleAvatar(
          radius: 48,
          backgroundImage: hasPhoto ? FileImage(File(path)) : null,
          child: hasPhoto
              ? null
              : Text(
                  email.substring(0, 1).toUpperCase(),
                  style: const TextStyle(fontSize: 32),
                ),
        ),
        const SizedBox(height: 8),
        Text(email),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton.icon(
              icon: const Icon(Icons.photo),
              label: const Text('Choose photo'),
              onPressed: () => _pick(ImageSource.gallery),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.camera_alt),
              label: const Text('Take photo'),
              onPressed: _takePhoto,
            ),
          ],
        ),
      ],
    );
  }
}
