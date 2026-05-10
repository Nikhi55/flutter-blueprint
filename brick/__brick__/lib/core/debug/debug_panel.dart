// DEBUG_FILE
import 'package:flutter/material.dart';
import 'package:{{project_name.snakeCase()}}/core/debug/api_log_viewer.dart';
import 'package:{{project_name.snakeCase()}}/core/debug/device_info_viewer.dart';
import 'package:{{project_name.snakeCase()}}/core/debug/prefs_editor.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DebugPanel extends StatelessWidget {
  const DebugPanel({required this.onClose, super.key});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Material(
        elevation: 16,
        color: Theme.of(context).colorScheme.surface,
        child: SafeArea(
          child: Column(
            children: [
              Container(
                color: Theme.of(context).colorScheme.primaryContainer,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Icon(Icons.bug_report),
                    ),
                    const Expanded(
                      child: Text(
                        'Debug Panel',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: onClose,
                    ),
                  ],
                ),
              ),
              const TabBar(
                isScrollable: true,
                tabs: [
                  Tab(icon: Icon(Icons.network_check), text: 'API'),
                  Tab(icon: Icon(Icons.storage), text: 'Prefs'),
                  Tab(icon: Icon(Icons.info_outline), text: 'Device'),
                  Tab(icon: Icon(Icons.flash_on), text: 'Actions'),
                ],
              ),
              const Expanded(
                child: TabBarView(
                  children: [
                    ApiLogViewer(),
                    PrefsEditor(),
                    DeviceInfoViewer(),
                    _ActionsTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionsTab extends StatelessWidget {
  const _ActionsTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        _actionTile(
          context,
          icon: Icons.logout,
          title: 'Force Logout',
          subtitle: 'Clear tokens from secure storage',
          onTap: () async {
            const storage = FlutterSecureStorage();
            await storage.deleteAll();
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Tokens cleared')),
              );
            }
          },
        ),
        _actionTile(
          context,
          icon: Icons.restart_alt,
          title: 'Switch Environment',
          subtitle: 'Change ENV (restart required to take effect)',
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Rebuild with --dart-define=ENV=dev|staging|prod',
                ),
              ),
            );
          },
        ),
        _actionTile(
          context,
          icon: Icons.cleaning_services,
          title: 'Clear Cache',
          subtitle: 'Remove all cached API responses',
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Use CacheManager.clearAll() from DI — wire up in your code',
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _actionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
