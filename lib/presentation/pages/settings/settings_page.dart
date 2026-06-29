import 'package:flutter/material.dart';
import 'package:personal_budget/presentation/pages/dashboard/dashboard_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          const ListTile(
            leading: Icon(Icons.settings_outlined),
            title: Text('General'),
            subtitle: Text('App preferences & currency'),
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.key_outlined),
            title: Text('Security'),
            subtitle: Text('Pin & biometric lock'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.cloud_upload_outlined),
            title: const Text('Backup & Restore'),
            subtitle: const Text('Google Drive integration'),
            onTap: () {},
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            subtitle: const Text('Version 1.0.0'),
          ),
        ],
      ),
    );
  }
}
