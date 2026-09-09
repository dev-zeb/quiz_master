import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_master/core/ui/widgets/app_backgrounds.dart';
import 'package:quiz_master/core/ui/widgets/custom_app_bar.dart';
import 'package:quiz_master/core/utils/validation_utils.dart';
import 'package:quiz_master/features/auth/presentation/forgot_password/cubit/password_reset_cubit.dart';
import 'package:quiz_master/features/auth/presentation/forgot_password/cubit/password_reset_state.dart';
import 'package:quiz_master/features/auth/presentation/constants/auth_strings.dart';

final class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

final class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PasswordResetCubit, PasswordResetState>(
      listener: (context, state) {
        if (state is PasswordResetSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Password reset email sent.')),
          );
        }
      },
      builder: (context, state) {
        final submitting = state is PasswordResetSubmitting;
        final error = state is PasswordResetFailure
            ? state.failure.message
            : null;
        return Scaffold(
          appBar: customAppBar(
            context: context,
            title: 'Reset password',
            hasBackButton: true,
          ),
          body: AppHubBackground(
            child: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: <Widget>[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Text(
                              'Enter your account email.',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (error != null) ...<Widget>[
                              const SizedBox(height: 12),
                              Text(
                                error,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              autofillHints: const <String>[
                                AutofillHints.email,
                              ],
                              validator: ValidationUtils.email,
                              decoration: const InputDecoration(
                                labelText: AuthStrings.email,
                                prefixIcon: Icon(Icons.alternate_email_rounded),
                              ),
                              onFieldSubmitted: (_) => _submit(),
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: submitting ? null : _submit,
                              child: submitting
                                  ? const SizedBox.square(
                                      dimension: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('Send reset email'),
                            ),
                          ],
                        ),
                      ),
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

  void _submit() {
    if (_formKey.currentState?.validate() != true) return;
    unawaited(
      context.read<PasswordResetCubit>().submit(_emailController.text.trim()),
    );
  }
}
