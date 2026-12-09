import 'dart:io';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../../core/routes.dart';
import '../../auth/state/auth_notifier.dart';
import '../data/photo_outcome.dart';
import '../data/photo_service.dart';
import '../state/settings_notifier.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _takePhoto(BuildContext context) async {
    final settings = context.read<SettingsNotifier>();
    final result = await context.read<PhotoService>().takeProfilePhoto(
      replacing: settings.photoPath,
    );
    if (!context.mounted) {
      return;
    }
    switch (result.outcome) {
      case PhotoOutcome.saved:
        await settings.setPhotoPath(result.path);
      case PhotoOutcome.cancelled:
        break;
      case PhotoOutcome.denied:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('The camera permission is needed for a photo.'),
          ),
        );
      case PhotoOutcome.permanentlyDenied:
        await _offerSettings(context);
    }
  }

  Future<void> _offerSettings(BuildContext context) async {
    final open = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Camera is turned off'),
        content: const Text(
          'Allow the camera for this app in the system settings to take a photo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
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
    final settings = context.watch<SettingsNotifier>();
    final photo = settings.photoPath;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: CircleAvatar(
              radius: 48,
              backgroundImage: photo == null ? null : FileImage(File(photo)),
              child: photo == null ? const Icon(Icons.person, size: 48) : null,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: () => _takePhoto(context),
              icon: const Icon(Icons.photo_camera),
              label: const Text('Take a profile photo'),
            ),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.darkMode,
            onChanged: settings.setDarkMode,
          ),
          ListTile(
            title: const Text('Default region'),
            subtitle: const Text('Shown in the countries list'),
            trailing: DropdownButton<String>(
              value: settings.defaultRegion,
              items: [
                for (final region in SettingsNotifier.regions)
                  DropdownMenuItem(value: region, child: Text(region)),
              ],
              onChanged: (value) {
                if (value != null) {
                  settings.setDefaultRegion(value);
                }
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.pushNamed(context, Routes.about),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => context.read<AuthNotifier>().signOut(),
          ),
        ],
      ),
    );
  }
}
