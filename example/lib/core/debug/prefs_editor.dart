import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrefsEditor extends StatefulWidget {
  const PrefsEditor({super.key});

  @override
  State<PrefsEditor> createState() => _PrefsEditorState();
}

class _PrefsEditorState extends State<PrefsEditor> {
  SharedPreferences? _prefs;
  String _filter = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() => _prefs = prefs);
  }

  Future<void> _editKey(String key) async {
    final current = _prefs?.get(key);
    final controller = TextEditingController(text: current?.toString() ?? '');

    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Edit $key'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result == null || _prefs == null) return;

    final existing = _prefs!.get(key);
    if (existing is int) {
      await _prefs!.setInt(key, int.tryParse(result) ?? 0);
    } else if (existing is double) {
      await _prefs!.setDouble(key, double.tryParse(result) ?? 0);
    } else if (existing is bool) {
      await _prefs!.setBool(key, result.toLowerCase() == 'true');
    } else {
      await _prefs!.setString(key, result);
    }

    if (mounted) setState(() {});
  }

  Future<void> _deleteKey(String key) async {
    await _prefs?.remove(key);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (_prefs == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final keys =
        _prefs!
            .getKeys()
            .where(
              (k) => k.toLowerCase().contains(_filter.toLowerCase()),
            )
            .toList()
          ..sort();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Filter keys...',
              prefixIcon: Icon(Icons.search),
              isDense: true,
              border: OutlineInputBorder(),
            ),
            onChanged: (v) => setState(() => _filter = v),
          ),
        ),
        Expanded(
          child: keys.isEmpty
              ? const Center(child: Text('No keys'))
              : ListView.separated(
                  itemCount: keys.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final key = keys[i];
                    final value = _prefs!.get(key);
                    return Dismissible(
                      key: ValueKey(key),
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 16),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) => _deleteKey(key),
                      child: ListTile(
                        dense: true,
                        title: Text(
                          key,
                          style: const TextStyle(fontSize: 13),
                        ),
                        subtitle: Text(
                          '${value.runtimeType}: $value',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11),
                        ),
                        trailing: const Icon(Icons.edit, size: 16),
                        onTap: () => _editKey(key),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
