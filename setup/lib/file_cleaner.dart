import 'dart:io';

import 'package:path/path.dart' as p;

import 'cli_runner.dart';

class FileCleaner {
  FileCleaner({
    required this.projectRoot,
    required this.choice,
  });

  final String projectRoot;
  final StateManagement choice;

  /// The tag to KEEP (chosen by the user)
  String get _keepTag {
    switch (choice) {
      case StateManagement.riverpod:
        return 'RIVERPOD';
      case StateManagement.bloc:
        return 'BLOC';
    }
  }

  /// The tag to REMOVE
  String get _removeTag {
    switch (choice) {
      case StateManagement.riverpod:
        return 'BLOC';
      case StateManagement.bloc:
        return 'RIVERPOD';
    }
  }

  /// Delete files and directories belonging to the unused state management.
  void clean() {
    final libDir = Directory(p.join(projectRoot, 'lib'));

    // Delete directories named after the unused variant
    _deleteMatchingDirs(libDir, _removeTag.toLowerCase());

    // Delete files with the unused variant marker comment
    _deleteMarkedFiles(libDir);

    // Delete specific known files
    _deleteSpecificFiles();
  }

  /// Delete directories matching the unused state management name.
  /// e.g., `riverpod/` or `bloc/` directories under `state/`
  void _deleteMatchingDirs(Directory dir, String dirName) {
    if (!dir.existsSync()) return;

    for (final entity in dir.listSync(recursive: true)) {
      if (entity is Directory && p.basename(entity.path) == dirName) {
        entity.deleteSync(recursive: true);
      }
    }
  }

  /// Delete files that have a comment marker for the unused variant.
  /// Files with `// BLOC_FILE` or `// RIVERPOD_FILE` at the top.
  void _deleteMarkedFiles(Directory dir) {
    if (!dir.existsSync()) return;

    final marker = '// ${_removeTag}_FILE';

    for (final entity in dir.listSync(recursive: true)) {
      if (entity is File && entity.path.endsWith('.dart')) {
        final firstLine = _readFirstLine(entity);
        if (firstLine != null && firstLine.trim() == marker) {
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

  /// Delete specific files based on choice.
  void _deleteSpecificFiles() {
    final filesToDelete = <String>[];

    if (choice == StateManagement.riverpod) {
      // Remove Bloc-specific files
      filesToDelete.addAll([
        'lib/core/di/injection.dart',
        'lib/core/theme/theme_cubit.dart',
        'lib/core/router/router_notifier.bloc.dart',
      ]);
    } else {
      // Remove Riverpod-specific files
      filesToDelete.addAll([
        'lib/core/di/providers.dart',
        'lib/core/theme/theme_provider.dart',
        'lib/core/router/router_notifier.dart',
      ]);
    }

    for (final filePath in filesToDelete) {
      final file = File(p.join(projectRoot, filePath));
      if (file.existsSync()) {
        file.deleteSync();
      }
    }
  }

  /// Strip comment blocks from all Dart files.
  /// Removes lines between `// {TAG}_START` and `// {TAG}_END` (inclusive)
  /// for the unused variant, and removes just the markers for the kept variant.
  void stripCommentBlocks() {
    final libDir = Directory(p.join(projectRoot, 'lib'));
    if (!libDir.existsSync()) return;

    for (final entity in libDir.listSync(recursive: true)) {
      if (entity is File && entity.path.endsWith('.dart')) {
        _stripBlocksFromFile(entity);
      }
    }
  }

  void _stripBlocksFromFile(File file) {
    final lines = file.readAsLinesSync();
    final result = <String>[];

    final removeStart = '// ${_removeTag}_START';
    final removeEnd = '// ${_removeTag}_END';
    final keepStart = '// ${_keepTag}_START';
    final keepEnd = '// ${_keepTag}_END';

    // Also handle dep markers in pubspec-like comments
    final removeDepsStart = '// ${_removeTag}_DEPS_START';
    final removeDepsEnd = '// ${_removeTag}_DEPS_END';
    final removeDevDepsStart = '// ${_removeTag}_DEV_DEPS_START';
    final removeDevDepsEnd = '// ${_removeTag}_DEV_DEPS_END';

    var skipping = false;

    for (final line in lines) {
      final trimmed = line.trim();

      // Start skipping the removed variant's block
      if (trimmed == removeStart ||
          trimmed == removeDepsStart ||
          trimmed == removeDevDepsStart) {
        skipping = true;
        continue;
      }

      // Stop skipping
      if (trimmed == removeEnd ||
          trimmed == removeDepsEnd ||
          trimmed == removeDevDepsEnd) {
        skipping = false;
        continue;
      }

      if (skipping) continue;

      // Remove the kept variant's markers (but keep the content)
      if (trimmed == keepStart || trimmed == keepEnd) {
        continue;
      }

      // Remove KEEP dep markers too
      if (trimmed == '// ${_keepTag}_DEPS_START' ||
          trimmed == '// ${_keepTag}_DEPS_END' ||
          trimmed == '// ${_keepTag}_DEV_DEPS_START' ||
          trimmed == '// ${_keepTag}_DEV_DEPS_END') {
        continue;
      }

      result.add(line);
    }

    // Remove consecutive blank lines (more than 2)
    final cleaned = <String>[];
    var consecutiveBlank = 0;
    for (final line in result) {
      if (line.trim().isEmpty) {
        consecutiveBlank++;
        if (consecutiveBlank <= 2) {
          cleaned.add(line);
        }
      } else {
        consecutiveBlank = 0;
        cleaned.add(line);
      }
    }

    file.writeAsStringSync(cleaned.join('\n'));
  }
}
