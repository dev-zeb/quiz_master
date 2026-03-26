import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:quiz_master/core/ui/widgets/custom_app_bar.dart';
import 'package:quiz_master/core/utils/auth_error_mapper.dart';
import 'package:quiz_master/core/utils/dialog_utils.dart';

import 'package:quiz_master/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:quiz_master/features/auth/presentation/bloc/auth_event.dart';
import 'package:quiz_master/features/auth/presentation/bloc/auth_state.dart';
import 'package:quiz_master/features/auth/presentation/widgets/auth_form_card.dart';
import 'package:quiz_master/features/auth/presentation/widgets/auth_inline_error_banner.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscure = true;
  bool _obscureConfirm = true;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) => previous != current,
      listener: (context, state) {
        if (!mounted) return;

        if (state is AuthFailure) {
          final msg = mapAuthErrorToMessage(state.error, isSignIn: false);
          setState(() => _error = msg);
          showErrorSnackBar(
            context: context,
            error: state.error,
            fallbackMessage:
                'We could not create your account. Please try again.',
          );
        }

        if (state is AuthAuthenticated) {
          setState(() => _error = null);
          if (Navigator.of(context).canPop()) {
            context.pop();
          } else {
            context.go('/');
          }
        }
      },
      builder: (context, state) {
        final cs = Theme.of(context).colorScheme;
        final isSubmitting = state is AuthLoading;

        return Scaffold(
          appBar: customAppBar(
            context: context,
            title: 'Sign up',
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
                icon: Icons.person_add_alt_1_rounded,
                title: 'Create your account',
                subtitle:
                    'Save your quizzes locally, then sync them across devices whenever you sign in.',
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Display name (optional)',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        onChanged: (_) {
                          if (_error != null) setState(() => _error = null);
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.alternate_email),
                        ),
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
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscure,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                          ),
                        ),
                        validator: (v) => (v ?? '').length < 6
                            ? 'Password must be at least 6 characters'
                            : null,
                        onChanged: (_) {
                          if (_error != null) setState(() => _error = null);
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _confirmController,
                        obscureText: _obscureConfirm,
                        decoration: InputDecoration(
                          labelText: 'Confirm password',
                          prefixIcon: const Icon(Icons.lock_person_outlined),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _obscureConfirm = !_obscureConfirm,
                            ),
                            icon: Icon(
                              _obscureConfirm
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                          ),
                        ),
                        validator: (v) => (v ?? '') != _passwordController.text
                            ? 'Passwords do not match'
                            : null,
                        onChanged: (_) {
                          if (_error != null) setState(() => _error = null);
                        },
                        onFieldSubmitted: (_) => _signUp(),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: isSubmitting ? null : _signUp,
                        icon: isSubmitting
                            ? SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: cs.onPrimary,
                                ),
                              )
                            : const Icon(Icons.person_add_alt_1_rounded),
                        label: Text(
                          isSubmitting
                              ? 'Creating account...'
                              : 'Create account',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _signUp() {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _error = null);
    context.read<AuthBloc>().add(
      AuthSignUpWithEmailRequested(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        displayName: _nameController.text.trim().isEmpty
            ? null
            : _nameController.text.trim(),
      ),
    );
  }
}
