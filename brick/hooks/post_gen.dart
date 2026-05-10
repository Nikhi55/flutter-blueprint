import 'dart:io';

import 'package:mason/mason.dart';

/// Post-generation hook:
/// - Runs `flutter pub get` to install dependencies.
/// - Runs `dart run build_runner build --delete-conflicting-outputs` to generate
///   `.freezed.dart` and `.g.dart` files for Freezed/json_serializable/Retrofit.
/// - Runs `dart format .` to ensure consistent formatting.
Future<void> run(HookContext context) async {
  final projectName = context.vars['project_name'] as String;
  final cwd = Directory.current.path;

  final pubGet = context.logger.progress('Running flutter pub get');
  final pubResult = await Process.run(
    'flutter',
    ['pub', 'get'],
    workingDirectory: cwd,
    runInShell: true,
  );
  if (pubResult.exitCode != 0) {
    pubGet.fail('flutter pub get failed');
    context.logger.err((pubResult.stderr as String?) ?? '');
    return;
  }
  pubGet.complete('Dependencies installed');

  final br = context.logger.progress('Running build_runner (this can take a minute)');
  final brResult = await Process.run(
    'dart',
    ['run', 'build_runner', 'build', '--delete-conflicting-outputs'],
    workingDirectory: cwd,
    runInShell: true,
  );
  if (brResult.exitCode != 0) {
    br.fail('build_runner failed');
    context.logger.err((brResult.stderr as String?) ?? '');
    context.logger.warn(
      'You can re-run manually: dart run build_runner build --delete-conflicting-outputs',
    );
  } else {
    br.complete('Generated code built');
  }

  final fmt = context.logger.progress('Formatting code');
  await Process.run(
    'dart',
    ['format', '.'],
    workingDirectory: cwd,
    runInShell: true,
  );
  fmt.complete('Formatted');

  context.logger
    ..info('')
    ..success('flutter_blueprint ready!')
    ..info('')
    ..info('Next steps:')
    ..info('  cd $projectName')
    ..info('  flutter run --dart-define=ENV=dev');
}
