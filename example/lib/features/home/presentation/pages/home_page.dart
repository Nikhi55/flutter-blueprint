import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_blueprint_example/core/theme/theme_provider.dart';
import 'package:flutter_blueprint_example/features/auth/presentation/state/riverpod/auth_notifier.dart';
import 'package:flutter_blueprint_example/features/auth/presentation/state/riverpod/auth_state.dart'
    as riverpod_state;

import 'package:flutter_blueprint_example/core/utils/extensions/context_extensions.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final userName = authState is riverpod_state.AuthAuthenticated
        ? authState.user.name
        : 'User';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            icon: Icon(
              context.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
            onPressed: () => ref.read(themeModeProvider.notifier).toggleTheme(),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authNotifierProvider.notifier).logout(),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Welcome, $userName!',
              style: context.textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Text(
              'Start building your app here.',
              style: context.textTheme.bodyLarge?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
