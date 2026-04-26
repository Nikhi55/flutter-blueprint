import 'dart:io';

import 'package:path/path.dart' as p;

import 'cli_runner.dart';

class FileCleaner {
  FileCleaner({
    required this.projectRoot,
    required this.options,
  });

  final String projectRoot;
  final SetupOptions options;

  Set<String> get _removeTags => options.removeTags;
  Set<String> get _keepTags => options.keepTags;

  /// Delete files and directories belonging to deselected features / state mgmt.
  void clean() {
    final libDir = Directory(p.join(projectRoot, 'lib'));

    // Delete directories named after unused state management variants
    // (matches `bloc/` or `riverpod/` dirs under presentation/state/)
    for (final tag in _removeTags) {
      if (tag == 'BLOC' || tag == 'RIVERPOD') {
        _deleteMatchingDirs(libDir, tag.toLowerCase());
      }
    }

    // Delete entire feature directories for deselected features
    if (_removeTags.contains('CACHE')) {
      _deleteDir(p.join(projectRoot, 'lib', 'core', 'cache'));
    }
    if (_removeTags.contains('RESPONSIVE')) {
      _deleteDir(p.join(projectRoot, 'lib', 'core', 'responsive'));
    }
    if (_removeTags.contains('DEBUG')) {
      _deleteDir(p.join(projectRoot, 'lib', 'core', 'debug'));
    }

    // Delete files marked with any {TAG}_FILE comment on line 1
    _deleteMarkedFiles(libDir);

    // Delete state-management-specific top-level files
    _deleteStateManagementFiles();
  }

  void _deleteDir(String path) {
    final dir = Directory(path);
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  }

  void _deleteMatchingDirs(Directory dir, String dirName) {
    if (!dir.existsSync()) return;
    for (final entity in dir.listSync(recursive: true)) {
      if (entity is Directory && p.basename(entity.path) == dirName) {
        if (entity.existsSync()) entity.deleteSync(recursive: true);
      }
    }
  }

  /// Delete files whose first line matches `// {TAG}_FILE` for any removed tag.
  void _deleteMarkedFiles(Directory dir) {
    if (!dir.existsSync()) return;

    final markers = _removeTags.map((t) => '// ${t}_FILE').toSet();

    for (final entity in dir.listSync(recursive: true)) {
      if (entity is File && entity.path.endsWith('.dart')) {
        final firstLine = _readFirstLine(entity);
        if (firstLine != null && markers.contains(firstLine.trim())) {
          entity.deleteSync();
        }
      }
    }
  }

  String? _readFirstLine(File file) {
    try {
      final lines = file.readAsLinesSync();
      return lines.isNotEmpty ? lines.first : null;
    } catch (_) {
      return null;
    }
  }

  /// Delete DI/theme/router files specific to the unused state management.
  void _deleteStateManagementFiles() {
    final toDelete = <String>[];

    if (_removeTags.contains('BLOC')) {
      toDelete.addAll([
        'lib/core/di/injection.dart',
        'lib/core/theme/theme_cubit.dart',
        'lib/core/router/router_notifier.bloc.dart',
      ]);
    }
    if (_removeTags.contains('RIVERPOD')) {
      toDelete.addAll([
        'lib/core/di/providers.dart',
        'lib/core/theme/theme_provider.dart',
        'lib/core/router/router_notifier.dart',
      ]);
    }

    for (final rel in toDelete) {
      final f = File(p.join(projectRoot, rel));
      if (f.existsSync()) f.deleteSync();
    }
  }

  /// Strip comment blocks (`// {TAG}_START` ... `// {TAG}_END`) from all Dart files.
  /// For removed tags: delete the entire block including markers.
  /// For kept tags: delete only the marker lines, keep the content.
  void stripCommentBlocks() {
    final libDir = Directory(p.join(projectRoot, 'lib'));
    if (!libDir.existsSync()) return;

    for (final entity in libDir.listSync(recursive: true)) {
      if (entity is File && entity.path.endsWith('.dart')) {
        _stripBlocksFromFile(entity);
      }
    }
  }

  /// Parse a marker line to (tag, isStart, isInverted) or null.
  /// Standard markers: `// CACHE_START` / `// CACHE_END` — kept when tag is in keepTags.
  /// Inverted markers: `// CACHE_OFF_START` / `// CACHE_OFF_END` — kept when tag is in removeTags.
  ({String tag, bool isStart, bool isInverted})? _parseMarker(String trimmed) {
    if (!trimmed.startsWith('// ')) return null;
    final rest = trimmed.substring(3);

    String? coreFromSuffix(String suffix) {
      if (!rest.endsWith(suffix)) return null;
      return rest.substring(0, rest.length - suffix.length);
    }

    final isStart = rest.endsWith('_START');
    final isEnd = rest.endsWith('_END');
    if (!isStart && !isEnd) return null;

    final core = isStart
        ? rest.substring(0, rest.length - 6)
        : rest.substring(0, rest.length - 4);

    final isInverted = core.endsWith('_OFF');
    final coreNoOff = isInverted ? core.substring(0, core.length - 4) : core;

    final tag = coreNoOff
        .replaceFirst(RegExp(r'_DEV_DEPS$'), '')
        .replaceFirst(RegExp(r'_DEPS$'), '');

    return (tag: tag, isStart: isStart, isInverted: isInverted);
  }

  void _stripBlocksFromFile(File file) {
    final lines = file.readAsLinesSync();
    final result = <String>[];

    // Stack of tags currently being skipped (supports nested markers).
    final skipStack = <String>[];

    for (final line in lines) {
      final trimmed = line.trim();
      final marker = _parseMarker(trimmed);

      if (marker != null) {
        final tag = marker.tag;
        final isStart = marker.isStart;
        final isInverted = marker.isInverted;

        // Block is "active to skip" when:
        //   - Standard marker + tag is in removeTags
        //   - Inverted marker + tag is in keepTags
        final shouldSkipThisBlock = isInverted
            ? _keepTags.contains(tag)
            : _removeTags.contains(tag);

        if (shouldSkipThisBlock) {
          final stackKey = isInverted ? '${tag}_OFF' : tag;
          if (isStart) {
            skipStack.add(stackKey);
          } else if (skipStack.isNotEmpty && skipStack.last == stackKey) {
            skipStack.removeLast();
          }
          continue;
        }

        // Marker line for a block we're keeping — strip the marker.
        final isKnownTag =
            _keepTags.contains(tag) || _removeTags.contains(tag);
        if (isKnownTag) continue;
      }

      if (skipStack.isNotEmpty) continue;
      result.add(line);
    }

    // Collapse runs of blank lines to max 2
    final cleaned = <String>[];
    var consecutiveBlank = 0;
    for (final line in result) {
      if (line.trim().isEmpty) {
        consecutiveBlank++;
        if (consecutiveBlank <= 2) cleaned.add(line);
      } else {
        consecutiveBlank = 0;
        cleaned.add(line);
      }
    }

    // Strip trailing blank lines, then add a single trailing newline
    while (cleaned.isNotEmpty && cleaned.last.trim().isEmpty) {
      cleaned.removeLast();
    }

    file.writeAsStringSync('${cleaned.join('\n')}\n');
  }
}
