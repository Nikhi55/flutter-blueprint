import 'dart:io';

import 'lib/cli_runner.dart';

Future<void> main(List<String> args) async {
  final projectRoot = Directory.current.path;

  print('');
  print('  ╔══════════════════════════════════════╗');
  print('  ║     Flutter Blueprint Setup           ║');
  print('  ╚══════════════════════════════════════╝');
  print('');

  // Check if we're in the right directory
  final pubspec = File('$projectRoot/pubspec.yaml');
  if (!pubspec.existsSync()) {
    print('  Error: pubspec.yaml not found.');
    print('  Please run this script from the project root.');
    exit(1);
  }

  print('  ? Which state management solution would you like to use?');
  print('');
  print('    1) Riverpod (Recommended)');
  print('    2) Bloc');
  print('');
  stdout.write('  Enter your choice (1 or 2): ');

  final input = stdin.readLineSync()?.trim();

  StateManagement? choice;
  if (input == '1') {
    choice = StateManagement.riverpod;
  } else if (input == '2') {
    choice = StateManagement.bloc;
  } else {
    print('  Invalid choice. Please enter 1 or 2.');
    exit(1);
  }

  print('');
  final includeCache = _promptYesNo(
    '  ? Include offline caching + sync queue?',
    defaultYes: true,
  );
  final includeResponsive = _promptYesNo(
    '  ? Include responsive layout toolkit?',
    defaultYes: true,
  );
  final includeDebug = _promptYesNo(
    '  ? Include debug overlay (debug mode only)?',
    defaultYes: true,
  );

  final options = SetupOptions(
    stateManagement: choice,
    includeCache: includeCache,
    includeResponsive: includeResponsive,
    includeDebug: includeDebug,
  );

  print('');
  print('  Setting up ${choice.displayName}'
      '${includeCache ? ' + Cache' : ''}'
      '${includeResponsive ? ' + Responsive' : ''}'
      '${includeDebug ? ' + Debug' : ''}...');
  print('');

  final runner = CliRunner(projectRoot: projectRoot, options: options);
  await runner.run();

  print('');
  print('  Setup complete!');
  print('');
  print('  Next steps:');
  print('    flutter run --dart-define=ENV=dev');
  print('');
}

bool _promptYesNo(String prompt, {required bool defaultYes}) {
  final suffix = defaultYes ? ' (Y/n): ' : ' (y/N): ';
  stdout.write('$prompt$suffix');
  final input = stdin.readLineSync()?.trim().toLowerCase() ?? '';
  if (input.isEmpty) return defaultYes;
  return input == 'y' || input == 'yes';
}
