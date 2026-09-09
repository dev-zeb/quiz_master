import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quiz_master/core/constants/route_paths.dart';
import 'package:quiz_master/core/ui/widgets/app_backgrounds.dart';
import 'package:quiz_master/core/theme/app_radius.dart';
import 'package:quiz_master/core/ui/widgets/custom_app_bar.dart';
import 'package:quiz_master/core/utils/validation_utils.dart';
import 'package:quiz_master/features/auth/presentation/sign_in/cubit/sign_in_cubit.dart';
import 'package:quiz_master/features/auth/presentation/sign_in/cubit/sign_in_state.dart';
import 'package:quiz_master/features/auth/presentation/constants/auth_strings.dart';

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

  bool _obscure = true;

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
    final scheme = Theme.of(context).colorScheme;

    return BlocBuilder<SignInCubit, SignInState>(
      builder: (context, state) {
        final isSubmitting = state is SignInSubmitting;
        final error = state is SignInFailure ? state.failure.message : null;
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: customAppBar(
            context: context,
            title: AuthStrings.signIn,
            hasBackButton: true,
          ),
          body: AppHubBackground(
            child: SafeArea(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                children: <Widget>[
                  if (error != null) ...<Widget>[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: scheme.errorContainer,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(
                          color: scheme.error.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.error_outline_rounded,
                            color: scheme.onErrorContainer,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              error,
                              style: TextStyle(color: scheme.onErrorContainer),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Card(
                    elevation: 0,
                    color: scheme.surfaceContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: _formKey,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Text(
                              'Welcome back',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _emailController,
                              focusNode: _emailFocus,
                              textInputAction: TextInputAction.next,
                              keyboardType: TextInputType.emailAddress,
                              autofillHints: const <String>[
                                AutofillHints.email,
                              ],
                              decoration: const InputDecoration(
                                labelText: AuthStrings.email,
                                prefixIcon: Icon(Icons.alternate_email_rounded),
                              ),
                              validator: ValidationUtils.email,
                              onFieldSubmitted: (_) {
                                _passwordFocus.requestFocus();
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _passwordController,
                              focusNode: _passwordFocus,
                              obscureText: _obscure,
                              textInputAction: TextInputAction.done,
                              autofillHints: const <String>[
                                AutofillHints.password,
                              ],
                              decoration: InputDecoration(
                                labelText: AuthStrings.password,
                                prefixIcon: const Icon(
                                  Icons.lock_outline_rounded,
                                ),
                                suffixIcon: IconButton(
                                  tooltip: _obscure
                                      ? 'Show password'
                                      : 'Hide password',
                                  onPressed: () {
                                    setState(() => _obscure = !_obscure);
                                  },
                                  icon: Icon(
                                    _obscure
                                        ? Icons.visibility_rounded
                                        : Icons.visibility_off_rounded,
                                  ),
                                ),
                              ),
                              validator: (value) => ValidationUtils.password(
                                value,
                                minimumLength: 6,
                              ),
                              onFieldSubmitted: (_) {
                                _signInWithEmail();
                              },
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: isSubmitting ? null : _signInWithEmail,
                              child: isSubmitting
                                  ? const SizedBox.square(
                                      dimension: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('Sign in'),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: isSubmitting
                                  ? null
                                  : _signInWithGoogle,
                              icon: const Icon(
                                Icons.g_mobiledata_rounded,
                                size: 28,
                              ),
                              label: const Text('Continue with Google'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: isSubmitting
                        ? null
                        : () =>
                              unawaited(context.push(AppRoutes.forgotPassword)),
                    child: const Text(AuthStrings.forgotPassword),
                  ),
                  TextButton(
                    onPressed: isSubmitting
                        ? null
                        : () => unawaited(context.push(AppRoutes.signUp)),
                    child: const Text.rich(
                      TextSpan(
                        text: "Don't have an account? ",
                        children: <InlineSpan>[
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
            ),
          ),
        );
      },
    );
  }

  void _signInWithEmail() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    unawaited(
      context.read<SignInCubit>().withEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      ),
    );
  }

  void _signInWithGoogle() {
    unawaited(context.read<SignInCubit>().withGoogle());
  }
}
