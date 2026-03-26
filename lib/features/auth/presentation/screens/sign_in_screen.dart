import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:quiz_master/core/ui/widgets/custom_app_bar.dart';
import 'package:quiz_master/core/utils/auth_error_mapper.dart';

import 'package:quiz_master/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:quiz_master/features/auth/presentation/bloc/auth_event.dart';
import 'package:quiz_master/features/auth/presentation/bloc/auth_state.dart';
import 'package:quiz_master/features/auth/presentation/widgets/auth_form_card.dart';
import 'package:quiz_master/features/auth/presentation/widgets/auth_input_field.dart';
import 'package:quiz_master/features/auth/presentation/widgets/auth_inline_error_banner.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _formKey = GlobalKey<FormState>();
  final _emailFieldKey = GlobalKey<FormFieldState<String>>();
  final _passwordFieldKey = GlobalKey<FormFieldState<String>>();
  bool _obscure = true;
  bool _emailShouldValidate = false;
  bool _passwordShouldValidate = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _emailFocus.addListener(_handleEmailBlurValidation);
    _passwordFocus.addListener(_handlePasswordBlurValidation);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) => previous != current,
      listener: (context, state) {
        if (!mounted) return;
        if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;

        if (state is AuthFailure) {
          final msg = mapAuthErrorToMessage(state.error, isSignIn: true);
          setState(() => _error = msg);
        }

        if (state is AuthAuthenticated) {
          setState(() => _error = null);
          context.go('/');
        }
      },
      builder: (context, state) {
        final cs = Theme.of(context).colorScheme;
        final isSubmitting = state is AuthLoading;

        return Scaffold(
          appBar: customAppBar(
            context: context,
            title: 'Sign in',
            hasBackButton: true,
          ),
          body: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            children: [
              if (_error != null) ...[
                AuthInlineErrorBanner(
                  message: _error!,
                  onDismiss: () => setState(() => _error = null),
                ),
                const SizedBox(height: 12),
              ],
              AuthFormCard(
                icon: Icons.lock_open_rounded,
                title: 'Welcome back',
                subtitle:
                    'Sign in to sync quizzes, track progress, and continue where you left off.',
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AuthInputField(
                        fieldKey: _emailFieldKey,
                        controller: _emailController,
                        focusNode: _emailFocus,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        autovalidateMode: _emailShouldValidate
                            ? AutovalidateMode.onUserInteraction
                            : AutovalidateMode.disabled,
                        label: 'Email',
                        hintText: 'Enter your email',
                        validator: (v) {
                          final value = v?.trim() ?? '';
                          if (value.isEmpty) return 'Please enter your email';
                          if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                            return 'Enter a valid email';
                          }
                          return null;
                        },
                        onChanged: (_) {
                          if (_error != null) setState(() => _error = null);
                          if (_emailShouldValidate) {
                            _emailFieldKey.currentState?.validate();
                          }
                        },
                        onFieldSubmitted: (_) =>
                            FocusScope.of(context).requestFocus(_passwordFocus),
                      ),
                      const SizedBox(height: 12),
                      AuthInputField(
                        fieldKey: _passwordFieldKey,
                        controller: _passwordController,
                        focusNode: _passwordFocus,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.done,
                        autovalidateMode: _passwordShouldValidate
                            ? AutovalidateMode.onUserInteraction
                            : AutovalidateMode.disabled,
                        label: 'Password',
                        hintText: 'Enter your password',
                        suffixIcon: IconButton(
                          splashRadius: 18,
                          onPressed: () => setState(() => _obscure = !_obscure),
                          icon: Icon(
                            _obscure ? Icons.visibility : Icons.visibility_off,
                          ),
                        ),
                        validator: (v) {
                          final value = v ?? '';
                          if (value.isEmpty) {
                            return 'Please enter your password';
                          }
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                        onChanged: (_) {
                          if (_error != null) setState(() => _error = null);
                          if (_passwordShouldValidate) {
                            _passwordFieldKey.currentState?.validate();
                          }
                        },
                        onFieldSubmitted: (_) => _signInWithEmail(),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: isSubmitting ? null : _signInWithEmail,
                        icon: isSubmitting
                            ? SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: cs.onPrimary,
                                ),
                              )
                            : const Icon(Icons.login_rounded),
                        label: Text(isSubmitting ? 'Signing in...' : 'Sign in'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: isSubmitting ? null : _signInWithGoogle,
                        icon: const Icon(Icons.g_translate_rounded),
                        label: const Text('Continue with Google'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: isSubmitting ? null : () => context.push('/sign-up'),
                child: const Text.rich(
                  TextSpan(
                    text: "Don't have an account? ",
                    children: [
                      TextSpan(
                        text: 'Create one',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _signInWithEmail() {
    setState(() {
      _emailShouldValidate = true;
      _passwordShouldValidate = true;
    });

    if (!_formKey.currentState!.validate()) return;

    setState(() => _error = null);
    context.read<AuthBloc>().add(
          AuthSignInWithEmailRequested(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          ),
        );
  }

  void _signInWithGoogle() {
    setState(() => _error = null);
    context.read<AuthBloc>().add(AuthSignInWithGoogleRequested());
  }

  void _handleEmailBlurValidation() {
    if (_emailFocus.hasFocus || _emailController.text.trim().isEmpty) return;
    if (!_emailShouldValidate && mounted) {
      setState(() => _emailShouldValidate = true);
    }
    _emailFieldKey.currentState?.validate();
  }

  void _handlePasswordBlurValidation() {
    if (_passwordFocus.hasFocus || _passwordController.text.isEmpty) return;
    if (!_passwordShouldValidate && mounted) {
      setState(() => _passwordShouldValidate = true);
    }
    _passwordFieldKey.currentState?.validate();
  }
}
