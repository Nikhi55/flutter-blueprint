import 'package:flutter/material.dart';
// BLOC_START
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/state/bloc/auth_bloc.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/state/bloc/auth_event.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/state/bloc/auth_state.dart'
    as bloc_state;
// BLOC_END
// RIVERPOD_START
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/state/riverpod/auth_notifier.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/state/riverpod/auth_state.dart'
    as riverpod_state;
// RIVERPOD_END
import 'package:{{project_name.snakeCase()}}/core/utils/extensions/context_extensions.dart';
import 'package:{{project_name.snakeCase()}}/core/utils/validators.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/widgets/auth_button.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/widgets/auth_text_field.dart';

// RIVERPOD_START
class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() =>
      _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
// RIVERPOD_END
// BLOC_START
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
// BLOC_END
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    if (!_formKey.currentState!.validate()) return;

    // RIVERPOD_START
    ref.read(authNotifierProvider.notifier).forgotPassword(
          email: _emailController.text.trim(),
        );
    // RIVERPOD_END
    // BLOC_START
    context.read<AuthBloc>().add(
          AuthEvent.forgotPassword(email: _emailController.text.trim()),
        );
    // BLOC_END
  }

  @override
  Widget build(BuildContext context) {
    // RIVERPOD_START
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState is riverpod_state.AuthLoading;

    ref.listen<riverpod_state.AuthState>(authNotifierProvider, (_, state) {
      if (state is riverpod_state.AuthError) {
        context.showSnackBar(state.message, isError: true);
      }
      if (state is riverpod_state.AuthForgotPasswordSuccess) {
        context.showSnackBar('Password reset email sent!');
        Navigator.pop(context);
      }
    });
    // RIVERPOD_END

    return Scaffold(
      appBar: AppBar(title: const Text('Forgot Password')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child:
          // BLOC_START
          BlocConsumer<AuthBloc, bloc_state.AuthState>(
            listener: (context, state) {
              if (state is bloc_state.AuthError) {
                context.showSnackBar(state.message, isError: true);
              }
              if (state is bloc_state.AuthForgotPasswordSuccess) {
                context.showSnackBar('Password reset email sent!');
                Navigator.pop(context);
              }
            },
            builder: (context, state) {
              final isLoading = state is bloc_state.AuthLoading;
              return
          // BLOC_END
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Reset Password',
                      style: context.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Enter your email address and we will send you a link to reset your password.',
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 32),
                    AuthTextField(
                      controller: _emailController,
                      label: 'Email',
                      hint: 'Enter your email',
                      prefixIcon: const Icon(Icons.email_outlined),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.email],
                      validator: Validators.email,
                      onFieldSubmitted: (_) => _onSubmit(),
                      enabled: !isLoading,
                    ),
                    const SizedBox(height: 24),
                    AuthButton(
                      label: 'Send Reset Link',
                      onPressed: _onSubmit,
                      isLoading: isLoading,
                    ),
                  ],
                ),
              )
          // BLOC_START
              ;
            },
          )
          // BLOC_END
          ,
        ),
      ),
    );
  }
}
