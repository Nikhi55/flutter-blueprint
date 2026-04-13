import 'dart:io';

class BuildRunnerExecutor {
  BuildRunnerExecutor({required this.projectRoot});

  final String projectRoot;

  Future<void> runPubGet() async {
    final result = await Process.run(
      'flutter',
      ['pub', 'get'],
      workingDirectory: projectRoot,
    );

    if (result.exitCode != 0) {
      print('');
      print('  Warning: flutter pub get failed:');
      print('  ${result.stderr}');
    }
  }

  Future<void> runBuildRunner() async {
    final result = await Process.run(
      'dart',
      ['run', 'build_runner', 'build', '--delete-conflicting-outputs'],
      workingDirectory: projectRoot,
    );

    if (result.exitCode != 0) {
      print('');
      print('  Warning: build_runner failed:');
      print('  ${result.stderr}');
      print('  You may need to run it manually:');
      print('  dart run build_runner build --delete-conflicting-outputs');
    }
  }
}
