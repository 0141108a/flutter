
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'settings_model.dart';

import '../../core/env.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  String get buildMode {
    if (kReleaseMode) return 'release';
    if (kProfileMode) return 'profile';
    return 'debug';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final info = snapshot.data!;

          return ListView(
            children: [
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Version'),
                subtitle: Text(
                  '${info.version} (${info.buildNumber})',
                ),
              ),
              ListTile(
                leading: const Icon(Icons.build),
                title: const Text('Build mode'),
                subtitle: Text(buildMode),
              ),
              ListTile(
                leading: const Icon(Icons.settings),
                title: const Text('Environment'),
                subtitle: Text(Env.name),
              ),
              ListTile(
                leading: const Icon(Icons.cloud),
                title: const Text('API host'),
                subtitle: Text(context.watch<SettingsModel>().host),
              ),
              ListTile(
                leading: const Icon(Icons.description),
                title: const Text('Open source licenses'),
                onTap: () {
                  showLicensePage(context: context);
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
