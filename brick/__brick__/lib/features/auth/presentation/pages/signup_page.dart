import 'package:flutter/material.dart';
{{#use_bloc}}
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/state/bloc/auth_bloc.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/state/bloc/auth_event.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/state/bloc/auth_state.dart'
    as bloc_state;
{{/use_bloc}}
{{#use_riverpod}}
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/state/riverpod/auth_notifier.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/state/riverpod/auth_state.dart'
    as riverpod_state;
{{/use_riverpod}}
import 'package:{{project_name.snakeCase()}}/core/utils/extensions/context_extensions.dart';
import 'package:{{project_name.snakeCase()}}/core/utils/validators.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/widgets/auth_button.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/widgets/auth_text_field.dart';

{{#use_riverpod}}
class SignupPage extends ConsumerStatefulWidget {
  const SignupPage({super.key});

  @override
  ConsumerState<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends ConsumerState<SignupPage> {
{{/use_riverpod}}
{{#use_bloc}}
class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
{{/use_bloc}}
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onSignup() {
    if (!_formKey.currentState!.validate()) return;

{{#use_riverpod}}
    ref.read(authNotifierProvider.notifier).signup(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
{{/use_riverpod}}
{{#use_bloc}}
    context.read<AuthBloc>().add(
          AuthEvent.signup(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
          ),
        );
{{/use_bloc}}
  }

  @override
  Widget build(BuildContext context) {
{{#use_riverpod}}
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState is riverpod_state.AuthLoading;

    ref.listen<riverpod_state.AuthState>(authNotifierProvider, (_, state) {
      if (state is riverpod_state.AuthError) {
        context.showSnackBar(state.message, isError: true);
      }
    });
{{/use_riverpod}}

    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child:
{{#use_bloc}}
          BlocConsumer<AuthBloc, bloc_state.AuthState>(
            listener: (context, state) {
              if (state is bloc_state.AuthError) {
                context.showSnackBar(state.message, isError: true);
              }
            },
            builder: (context, state) {
              final isLoading = state is bloc_state.AuthLoading;
              return
{{/use_bloc}}
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthTextField(
                      controller: _nameController,
                      label: 'Full Name',
                      hint: 'Enter your full name',
                      prefixIcon: const Icon(Icons.person_outlined),
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.name],
                      validator: Validators.name,
                      enabled: !isLoading,
                    ),
                    const SizedBox(height: 16),
                    AuthTextField(
                      controller: _emailController,
                      label: 'Email',
                      hint: 'Enter your email',
                      prefixIcon: const Icon(Icons.email_outlined),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      validator: Validators.email,
                      enabled: !isLoading,
                    ),
                    const SizedBox(height: 16),
                    AuthTextField(
                      controller: _passwordController,
                      label: 'Password',
                      hint: 'Create a password',
                      prefixIcon: const Icon(Icons.lock_outlined),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        onPressed: () {
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                      ),
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.newPassword],
                      validator: Validators.password,
                      enabled: !isLoading,
                    ),
                    const SizedBox(height: 16),
                    AuthTextField(
                      controller: _confirmPasswordController,
                      label: 'Confirm Password',
                      hint: 'Re-enter your password',
                      prefixIcon: const Icon(Icons.lock_outlined),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirmPassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        onPressed: () {
                          setState(
                            () => _obscureConfirmPassword =
                                !_obscureConfirmPassword,
                          );
                        },
                      ),
                      obscureText: _obscureConfirmPassword,
                      textInputAction: TextInputAction.done,
                      validator: (value) => Validators.confirmPassword(
                        value,
                        _passwordController.text,
                      ),
                      onFieldSubmitted: (_) => _onSignup(),
                      enabled: !isLoading,
                    ),
                    const SizedBox(height: 24),
                    AuthButton(
                      label: 'Create Account',
                      onPressed: _onSignup,
                      isLoading: isLoading,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Already have an account?'),
                        TextButton(
                          onPressed:
                              isLoading ? null : () => Navigator.pop(context),
                          child: const Text('Sign In'),
                        ),
                      ],
                    ),
                  ],
                ),
              )
{{#use_bloc}}
              ;
            },
          )
{{/use_bloc}}
          ,
        ),
      ),
    );
  }
}
