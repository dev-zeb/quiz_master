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
  final _emailFieldKey = GlobalKey<FormFieldState<String>>();
  final _passwordFieldKey = GlobalKey<FormFieldState<String>>();
  final _confirmFieldKey = GlobalKey<FormFieldState<String>>();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();
  bool _obscure = true;
  bool _obscureConfirm = true;
  bool _emailShouldValidate = false;
  bool _passwordShouldValidate = false;
  bool _confirmShouldValidate = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _emailFocus.addListener(_handleEmailBlurValidation);
    _passwordFocus.addListener(_handlePasswordBlurValidation);
    _confirmFocus.addListener(_handleConfirmBlurValidation);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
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
          final msg = mapAuthErrorToMessage(state.error, isSignIn: false);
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AuthInputField(
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        label: 'Display name',
                        hintText: 'Optional',
                        onChanged: (_) {
                          if (_error != null) setState(() => _error = null);
                        },
                        onFieldSubmitted: (_) =>
                            FocusScope.of(context).requestFocus(_emailFocus),
                      ),
                      const SizedBox(height: 12),
                      AuthInputField(
                        fieldKey: _emailFieldKey,
                        controller: _emailController,
                        focusNode: _emailFocus,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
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
                        textInputAction: TextInputAction.next,
                        autovalidateMode: _passwordShouldValidate
                            ? AutovalidateMode.onUserInteraction
                            : AutovalidateMode.disabled,
                        label: 'Password',
                        hintText: 'At least 6 characters',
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
                            return 'Please enter a password';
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
                          if (_confirmShouldValidate) {
                            _confirmFieldKey.currentState?.validate();
                          }
                        },
                        onFieldSubmitted: (_) =>
                            FocusScope.of(context).requestFocus(_confirmFocus),
                      ),
                      const SizedBox(height: 12),
                      AuthInputField(
                        fieldKey: _confirmFieldKey,
                        controller: _confirmController,
                        focusNode: _confirmFocus,
                        obscureText: _obscureConfirm,
                        textInputAction: TextInputAction.done,
                        autovalidateMode: _confirmShouldValidate
                            ? AutovalidateMode.onUserInteraction
                            : AutovalidateMode.disabled,
                        label: 'Confirm password',
                        hintText: 'Repeat your password',
                        suffixIcon: IconButton(
                          splashRadius: 18,
                          onPressed: () => setState(
                            () => _obscureConfirm = !_obscureConfirm,
                          ),
                          icon: Icon(
                            _obscureConfirm
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                        ),
                        validator: (v) {
                          final value = v ?? '';
                          if (value.isEmpty) {
                            return 'Please confirm your password';
                          }
                          if (value != _passwordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                        onChanged: (_) {
                          if (_error != null) setState(() => _error = null);
                          if (_confirmShouldValidate) {
                            _confirmFieldKey.currentState?.validate();
                          }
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
    setState(() {
      _emailShouldValidate = true;
      _passwordShouldValidate = true;
      _confirmShouldValidate = true;
    });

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

  void _handleConfirmBlurValidation() {
    if (_confirmFocus.hasFocus || _confirmController.text.isEmpty) return;
    if (!_confirmShouldValidate && mounted) {
      setState(() => _confirmShouldValidate = true);
    }
    _confirmFieldKey.currentState?.validate();
  }
}
