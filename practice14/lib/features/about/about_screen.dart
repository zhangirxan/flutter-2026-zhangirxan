import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import '../settings/settings_model.dart';

// "which build am I holding": version, mode, environment, host
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  // a field, so a rebuild doesn't ask the platform again
  final _info = PackageInfo.fromPlatform();

  String get _mode => kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    final devHost = context.watch<SettingsModel>().devHost;
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: _info,
        builder: (context, snapshot) {
          final info = snapshot.data;
          final version = info == null
              ? '…'
              : '${info.version} (${info.buildNumber})';
          return ListView(
            children: [
              ListTile(
                title: Text('Version $version'),
                subtitle: Text('$_mode · ${Env.name} · ${Env.host}'),
              ),
              ListTile(title: const Text('Build mode'), trailing: Text(_mode)),
              const ListTile(
                title: Text('Environment'),
                trailing: Text(Env.name),
              ),
              ListTile(
                title: const Text('API host'),
                subtitle: devHost == null
                    ? null
                    : Text('developer override: $devHost'),
                trailing: const Text(Env.host),
              ),
              if (Env.useFakes)
                const ListTile(
                  title: Text('Fake data'),
                  trailing: Text('no network'),
                ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.description),
                title: const Text('Licences'),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Users',
                  applicationVersion: version,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
