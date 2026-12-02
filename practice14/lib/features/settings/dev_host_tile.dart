import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import 'settings_model.dart';

// debug builds only: lets a tester point the app at another host at runtime.
// a --dart-define can't do this, its value is fixed when the app is built
class DevHostTile extends StatelessWidget {
  const DevHostTile({super.key});

  static const _hosts = [
    'jsonplaceholder.typicode.com',
    '10.0.2.2:8080', // the laptop, seen from the emulator
    'example.invalid', // a host that does not exist
  ];

  Future<void> _pick(BuildContext context) async {
    final settings = context.read<SettingsModel>();
    final picked = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('API host'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, ''),
            child: const Text('Default (${Env.host})'),
          ),
          for (final h in _hosts)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, h),
              child: Text(h),
            ),
        ],
      ),
    );
    if (picked == null) return; // dialog closed
    await settings.setDevHost(picked.isEmpty ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final devHost = context.watch<SettingsModel>().devHost;
    return ListTile(
      leading: const Icon(Icons.developer_mode),
      title: const Text('Developer: API host'),
      subtitle: Text('${devHost ?? Env.host} · applies after restart'),
      onTap: () => _pick(context),
    );
  }
}
