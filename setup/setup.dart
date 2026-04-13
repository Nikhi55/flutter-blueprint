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
  print('  Setting up ${choice.displayName}...');
  print('');

  final runner = CliRunner(projectRoot: projectRoot, choice: choice);
  await runner.run();

  print('');
  print('  Setup complete!');
  print('');
  print('  Next steps:');
  print('    flutter run --dart-define=ENV=dev');
  print('');
}
