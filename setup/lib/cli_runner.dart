import 'dart:io';

import 'build_runner_executor.dart';
import 'file_cleaner.dart';
import 'pubspec_modifier.dart';

enum StateManagement {
  riverpod,
  bloc;

  String get displayName {
    switch (this) {
      case StateManagement.riverpod:
        return 'Riverpod';
      case StateManagement.bloc:
        return 'Bloc';
    }
  }
}

class SetupOptions {
  const SetupOptions({
    required this.stateManagement,
    required this.includeCache,
    required this.includeResponsive,
    required this.includeDebug,
  });

  final StateManagement stateManagement;
  final bool includeCache;
  final bool includeResponsive;
  final bool includeDebug;

  /// Tags to remove: the unused state management + any deselected features.
  Set<String> get removeTags {
    final tags = <String>{
      stateManagement == StateManagement.riverpod ? 'BLOC' : 'RIVERPOD',
    };
    if (!includeCache) tags.add('CACHE');
    if (!includeResponsive) tags.add('RESPONSIVE');
    if (!includeDebug) tags.add('DEBUG');
    return tags;
  }

  /// Tags to keep (strip markers but retain content).
  Set<String> get keepTags {
    final tags = <String>{
      stateManagement == StateManagement.riverpod ? 'RIVERPOD' : 'BLOC',
    };
    if (includeCache) tags.add('CACHE');
    if (includeResponsive) tags.add('RESPONSIVE');
    if (includeDebug) tags.add('DEBUG');
    return tags;
  }
}

class CliRunner {
  CliRunner({
    required this.projectRoot,
    required this.options,
  });

  final String projectRoot;
  final SetupOptions options;

  Future<void> run() async {
    final fileCleaner = FileCleaner(
      projectRoot: projectRoot,
      options: options,
    );
    final pubspecModifier = PubspecModifier(
      projectRoot: projectRoot,
      choice: options.stateManagement,
    );
    final buildRunnerExecutor = BuildRunnerExecutor(projectRoot: projectRoot);

    // Step 1: Remove unused files
    stdout.write('  [1/4] Removing unused files...              ');
    fileCleaner.clean();
    print('done');

    // Step 2: Strip comment blocks
    stdout.write('  [2/4] Cleaning up code markers...            ');
    fileCleaner.stripCommentBlocks();
    print('done');

    // Step 3: Update pubspec.yaml
    stdout.write('  [3/4] Updating pubspec.yaml...               ');
    pubspecModifier.modify();
    print('done');

    // Step 4: Run flutter pub get + build_runner
    stdout.write('  [4/4] Running flutter pub get...             ');
    await buildRunnerExecutor.runPubGet();
    print('done');

    stdout.write('        Running build_runner...                ');
    await buildRunnerExecutor.runBuildRunner();
    print('done');
  }
}
