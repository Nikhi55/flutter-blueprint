// DEBUG_FILE
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:{{project_name.snakeCase()}}/core/constants/app_constants.dart';
import 'package:{{project_name.snakeCase()}}/core/env/env_config.dart';

class DeviceInfoViewer extends StatelessWidget {
  const DeviceInfoViewer({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    final brightness = Theme.of(context).brightness;
    final locale = Localizations.maybeLocaleOf(context);

    final rows = <_InfoRow>[
      const _InfoRow('App name', AppConstants.appName),
      _InfoRow('Environment', EnvConfig.env),
      _InfoRow('Base URL', EnvConfig.baseUrl),
      _InfoRow('Platform', _platform()),
      _InfoRow('OS Version', _osVersion()),
      _InfoRow('Screen', '${size.width.toInt()} × ${size.height.toInt()}'),
      _InfoRow('Pixel Ratio', devicePixelRatio.toStringAsFixed(2)),
      _InfoRow('Dart Version', Platform.version.split(' ').first),
      _InfoRow('Locale', locale?.toString() ?? 'unknown'),
      _InfoRow('Brightness', brightness.name),
      const _InfoRow('Push Token', 'Not configured (integrate FCM)'),
    ];

    return ListView.separated(
      itemCount: rows.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (_, i) => _buildRow(context, rows[i]),
    );
  }

  String _platform() {
    if (Platform.isAndroid) return 'Android';
    if (Platform.isIOS) return 'iOS';
    if (Platform.isMacOS) return 'macOS';
    if (Platform.isWindows) return 'Windows';
    if (Platform.isLinux) return 'Linux';
    if (Platform.isFuchsia) return 'Fuchsia';
    return 'Unknown';
  }

  String _osVersion() {
    try {
      return Platform.operatingSystemVersion;
    } on Object catch (_) {
      return 'unknown';
    }
  }

  Widget _buildRow(BuildContext context, _InfoRow row) {
    return ListTile(
      dense: true,
      title: Text(row.label, style: const TextStyle(fontSize: 12)),
      subtitle: Text(
        row.value,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.copy, size: 16),
        onPressed: () async {
          await Clipboard.setData(ClipboardData(text: row.value));
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Copied: ${row.label}'),
                duration: const Duration(seconds: 1),
              ),
            );
          }
        },
      ),
    );
  }
}

class _InfoRow {
  const _InfoRow(this.label, this.value);
  final String label;
  final String value;
}
