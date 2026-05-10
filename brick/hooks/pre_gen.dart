import 'package:mason/mason.dart';

/// Pre-generation hook:
/// - Derives `use_riverpod` / `use_bloc` booleans from the `state_management` enum,
///   so templates can use simple `{{#use_riverpod}}` instead of awkward enum checks.
/// - Validates `org_name` is a reverse-DNS string (e.g., `com.example`).
/// - Validates `project_name` is snake_case.
void run(HookContext context) {
  final sm = context.vars['state_management'] as String?;
  if (sm == null) {
    context.logger.err('state_management is required');
    throw Exception('Missing state_management');
  }

  final org = context.vars['org_name'] as String? ?? '';
  if (!RegExp(r'^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$').hasMatch(org)) {
    context.logger.err(
      'org_name "$org" must be reverse-DNS (e.g., com.example, com.acme.app).',
    );
    throw Exception('Invalid org_name');
  }

  final name = context.vars['project_name'] as String? ?? '';
  if (!RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(name)) {
    context.logger.err(
      'project_name "$name" must be snake_case (lowercase, digits, underscores; starts with a letter).',
    );
    throw Exception('Invalid project_name');
  }

  // Convert reverse-DNS org_name to a directory path:
  //   com.example -> com/example
  //   com.acme.app -> com/acme/app
  // Used in Android's package directory structure.
  final orgPath = org.replaceAll('.', '/');

  context.vars = {
    ...context.vars,
    'use_riverpod': sm == 'riverpod',
    'use_bloc': sm == 'bloc',
    'org_path': orgPath,
  };
}
