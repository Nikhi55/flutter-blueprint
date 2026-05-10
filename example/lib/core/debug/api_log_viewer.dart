import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_blueprint_example/core/debug/api_log_interceptor.dart';

class ApiLogViewer extends StatelessWidget {
  const ApiLogViewer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'API Logs',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              TextButton.icon(
                onPressed: ApiLogInterceptor.clear,
                icon: const Icon(Icons.clear_all),
                label: const Text('Clear'),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: StreamBuilder<List<ApiLogEntry>>(
            stream: ApiLogInterceptor.logStream,
            initialData: ApiLogInterceptor.logs,
            builder: (context, snapshot) {
              final entries = snapshot.data ?? const <ApiLogEntry>[];
              if (entries.isEmpty) {
                return const Center(child: Text('No API calls yet'));
              }
              return ListView.separated(
                itemCount: entries.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, i) => _LogTile(entry: entries[i]),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _LogTile extends StatelessWidget {
  const _LogTile({required this.entry});

  final ApiLogEntry entry;

  Color _statusColor(BuildContext context) {
    switch (entry.status) {
      case ApiLogStatus.pending:
        return Colors.grey;
      case ApiLogStatus.success:
        return Colors.green;
      case ApiLogStatus.error:
        return Theme.of(context).colorScheme.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(context);
    return ListTile(
      dense: true,
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.2),
        radius: 16,
        child: Text(
          entry.method.substring(0, entry.method.length.clamp(0, 3)),
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
      title: Text(
        entry.url,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 13),
      ),
      subtitle: Text(
        '${entry.statusCode ?? '...'} • '
        '${entry.duration?.inMilliseconds ?? '-'}ms • '
        '${_time(entry.timestamp)}',
        style: const TextStyle(fontSize: 11),
      ),
      onTap: () => _showDetails(context),
    );
  }

  String _time(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:${t.second.toString().padLeft(2, '0')}';

  void _showDetails(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (_, scroll) => SingleChildScrollView(
          controller: scroll,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${entry.method} ${entry.url}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _section('Status', '${entry.statusCode ?? 'pending'}'),
              _section(
                'Duration',
                '${entry.duration?.inMilliseconds ?? '-'}ms',
              ),
              if (entry.error != null) _section('Error', entry.error!),
              _section('Request Headers', _pretty(entry.requestHeaders)),
              _section('Request Body', _pretty(entry.requestBody)),
              _section('Response Body', _pretty(entry.responseBody)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(String label, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(4),
            ),
            child: SelectableText(
              content,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _pretty(dynamic v) {
    if (v == null) return 'null';
    try {
      return const JsonEncoder.withIndent('  ').convert(v);
    } on Object catch (_) {
      return v.toString();
    }
  }
}
