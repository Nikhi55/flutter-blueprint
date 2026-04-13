import 'dart:io';

import 'package:path/path.dart' as p;

import 'cli_runner.dart';

class PubspecModifier {
  PubspecModifier({
    required this.projectRoot,
    required this.choice,
  });

  final String projectRoot;
  final StateManagement choice;

  String get _removeTag {
    switch (choice) {
      case StateManagement.riverpod:
        return 'BLOC';
      case StateManagement.bloc:
        return 'RIVERPOD';
    }
  }

  String get _keepTag {
    switch (choice) {
      case StateManagement.riverpod:
        return 'RIVERPOD';
      case StateManagement.bloc:
        return 'BLOC';
    }
  }

  void modify() {
    final pubspecFile = File(p.join(projectRoot, 'pubspec.yaml'));
    final lines = pubspecFile.readAsLinesSync();
    final result = <String>[];

    final removeMarkers = [
      '# ${_removeTag}_DEPS_START',
      '# ${_removeTag}_DEPS_END',
      '# ${_removeTag}_DEV_DEPS_START',
      '# ${_removeTag}_DEV_DEPS_END',
    ];

    final keepMarkers = [
      '# ${_keepTag}_DEPS_START',
      '# ${_keepTag}_DEPS_END',
      '# ${_keepTag}_DEV_DEPS_START',
      '# ${_keepTag}_DEV_DEPS_END',
    ];

    var skipping = false;

    for (final line in lines) {
      final trimmed = line.trim();

      // Start skipping removed variant's deps
      if (trimmed == removeMarkers[0] || trimmed == removeMarkers[2]) {
        skipping = true;
        continue;
      }

      // Stop skipping
      if (trimmed == removeMarkers[1] || trimmed == removeMarkers[3]) {
        skipping = false;
        continue;
      }

      if (skipping) continue;

      // Remove kept variant's markers but keep content
      if (keepMarkers.contains(trimmed)) {
        continue;
      }

      result.add(line);
    }

    pubspecFile.writeAsStringSync(result.join('\n'));
  }
}
