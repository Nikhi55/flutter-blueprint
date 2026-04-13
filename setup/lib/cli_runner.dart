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

class CliRunner {
  CliRunner({
    required this.projectRoot,
    required this.choice,
  });

  final String projectRoot;
  final StateManagement choice;

  Future<void> run() async {
    final fileCleaner = FileCleaner(projectRoot: projectRoot, choice: choice);
    final pubspecModifier = PubspecModifier(projectRoot: projectRoot, choice: choice);
    final buildRunnerExecutor = BuildRunnerExecutor(projectRoot: projectRoot);

    // Step 1: Remove unused state management files
    stdout.write('  [1/4] Removing unused files...              ');
    fileCleaner.clean();
    print('done');

    // Step 2: Strip comment blocks from files
    stdout.write('  [2/4] Cleaning up code markers...            ');
    fileCleaner.stripCommentBlocks();
    print('done');

    // Step 3: Update pubspec.yaml
    stdout.write('  [3/4] Updating pubspec.yaml...               ');
    pubspecModifier.modify();
    print('done');

    // Step 4: Run flutter pub get and build_runner
    stdout.write('  [4/4] Running flutter pub get...             ');
    await buildRunnerExecutor.runPubGet();
    print('done');

    stdout.write('        Running build_runner...                ');
    await buildRunnerExecutor.runBuildRunner();
    print('done');
  }
}
