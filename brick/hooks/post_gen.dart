import 'dart:io';

import 'package:mason/mason.dart';

/// Post-generation hook:
///
/// 1. Deletes files belonging to the unselected state management variant
///    (Bloc files when Riverpod is chosen, and vice versa) and any opt-out
///    feature folders (cache/responsive/debug).
/// 2. Runs `flutter pub get` to install dependencies.
/// 3. Runs `dart run build_runner build --delete-conflicting-outputs` to
///    generate `.freezed.dart` and `.g.dart` files for Freezed /
///    json_serializable / Retrofit.
/// 4. Runs `dart format .` for consistent formatting.
Future<void> run(HookContext context) async {
  final projectName = context.vars['project_name'] as String;
  final useRiverpod = context.vars['use_riverpod'] as bool;
  final useBloc = context.vars['use_bloc'] as bool;
  final includeCache = context.vars['include_cache'] as bool;
  final includeResponsive = context.vars['include_responsive'] as bool;
  final includeDebug = context.vars['include_debug'] as bool;

  // Mason sets `Directory.current` to the output directory (where files
  // were generated). `--output-dir` of `mason make` controls this path.
  final cwd = Directory.current.path;

  // ─────────────────────────────────────────────────────────────────────────
  // 1. Delete files that don't match the selected variants.
  // ─────────────────────────────────────────────────────────────────────────
  final cleanup = context.logger.progress('Cleaning up unused files');

  // Build the deletion list for files/dirs that don't match selected variants.
  final smPaths = <String>[
    if (useRiverpod) ...[
      // Riverpod chosen → remove Bloc-specific files.
      'lib/core/di/injection.dart',
      'lib/core/theme/theme_cubit.dart',
      'lib/core/router/router_notifier.bloc.dart',
      'lib/features/auth/presentation/state/bloc',
    ],
    if (useBloc) ...[
      // Bloc chosen → remove Riverpod-specific files.
      // NOTE: router_notifier.dart is the Riverpod file. The Bloc file
      //       (router_notifier.bloc.dart) is renamed to router_notifier.dart
      //       AFTER this deletion completes.
      'lib/core/di/providers.dart',
      'lib/core/theme/theme_provider.dart',
      'lib/core/router/router_notifier.dart',
      'lib/features/auth/presentation/state/riverpod',
    ],
    if (!includeCache) 'lib/core/cache',
    if (!includeResponsive) 'lib/core/responsive',
    if (!includeDebug) 'lib/core/debug',
  ];

  // Step 1: delete unused files first.
  for (final relPath in smPaths) {
    final fullPath = '$cwd/$relPath';
    final dir = Directory(fullPath);
    final file = File(fullPath);
    if (dir.existsSync()) {
      dir.deleteSync(recursive: true);
    } else if (file.existsSync()) {
      file.deleteSync();
    }
  }

  // Step 2: rename the Bloc router notifier to drop the `.bloc` infix.
  // Must happen AFTER the deletion above to avoid collision with the
  // (now-deleted) Riverpod-named file.
  if (useBloc) {
    final blocNotifier = File('$cwd/lib/core/router/router_notifier.bloc.dart');
    if (blocNotifier.existsSync()) {
      blocNotifier.renameSync('$cwd/lib/core/router/router_notifier.dart');
    }
  }

  cleanup.complete('Unused files removed');

  // ─────────────────────────────────────────────────────────────────────────
  // 2. flutter pub get
  // ─────────────────────────────────────────────────────────────────────────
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

  // ─────────────────────────────────────────────────────────────────────────
  // 3. build_runner
  // ─────────────────────────────────────────────────────────────────────────
  final br = context.logger.progress(
    'Running build_runner (this can take a minute)',
  );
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

  // ─────────────────────────────────────────────────────────────────────────
  // 4. dart format
  // ─────────────────────────────────────────────────────────────────────────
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
