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
import 'package:{{project_name.snakeCase()}}/core/router/route_names.dart';
import 'package:{{project_name.snakeCase()}}/core/utils/extensions/context_extensions.dart';
import 'package:{{project_name.snakeCase()}}/core/utils/validators.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/widgets/auth_button.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:go_router/go_router.dart';

// RIVERPOD_START
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
// RIVERPOD_END
// BLOC_START
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
// BLOC_END
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLogin() {
    if (!_formKey.currentState!.validate()) return;

    // RIVERPOD_START
    ref.read(authNotifierProvider.notifier).login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
    // RIVERPOD_END
    // BLOC_START
    context.read<AuthBloc>().add(
          AuthEvent.login(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          ),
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
    });
    // RIVERPOD_END

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child:
            // BLOC_START
            BlocConsumer<AuthBloc, bloc_state.AuthState>(
              listener: (context, state) {
                if (state is bloc_state.AuthError) {
                  context.showSnackBar(state.message, isError: true);
                }
              },
              builder: (context, state) {
                final isLoading = state is bloc_state.AuthLoading;
                return
            // BLOC_END
                Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Welcome Back',
                        style: context.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Sign in to your account',
                        style: context.textTheme.bodyLarge?.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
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
                        hint: 'Enter your password',
                        prefixIcon: const Icon(Icons.lock_outlined),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        validator: Validators.password,
                        onFieldSubmitted: (_) => _onLogin(),
                        enabled: !isLoading,
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: isLoading
                              ? null
                              : () => context.pushNamed(RouteNames.forgotPassword),
                          child: const Text('Forgot Password?'),
                        ),
                      ),
                      const SizedBox(height: 16),
                      AuthButton(
                        label: 'Sign In',
                        onPressed: _onLogin,
                        isLoading: isLoading,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Don't have an account?"),
                          TextButton(
                            onPressed: isLoading
                                ? null
                                : () => context.pushNamed(RouteNames.signup),
                            child: const Text('Sign Up'),
                          ),
                        ],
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
      ),
    );
  }
}
