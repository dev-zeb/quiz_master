import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_master/core/ui/widgets/app_backgrounds.dart';
import 'package:quiz_master/core/ui/widgets/custom_app_bar.dart';
import 'package:quiz_master/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:quiz_master/features/auth/presentation/bloc/auth_state.dart';
import 'package:quiz_master/features/auth/presentation/verify_email/cubit/email_verification_cubit.dart';
import 'package:quiz_master/features/auth/presentation/verify_email/cubit/email_verification_state.dart';
import 'package:quiz_master/features/auth/presentation/constants/auth_strings.dart';

final class VerifyEmailScreen extends StatelessWidget {
  const VerifyEmailScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EmailVerificationCubit, EmailVerificationState>(
      listener: (context, state) {
        final message = switch (state) {
          EmailVerificationSent() => 'Verification email sent.',
          EmailVerificationReloaded() => 'Verification status refreshed.',
          EmailVerificationFailure(:final failure) => failure.message,
          _ => null,
        };
        if (message != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(message)));
        }
      },
      builder: (context, state) {
        final authState = context.watch<AuthBloc>().state;
        final user = authState is AuthAuthenticated ? authState.user : null;
        final submitting = state is EmailVerificationSubmitting;
        return Scaffold(
          appBar: customAppBar(
            context: context,
            title: AuthStrings.verifyEmail,
            hasBackButton: true,
          ),
          body: AppHubBackground(
            child: Center(
              child: Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        user?.isEmailVerified == true
                            ? Icons.verified_rounded
                            : Icons.mark_email_unread_outlined,
                        size: 48,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        user?.isEmailVerified == true
                            ? 'Your email is verified.'
                            : 'Verify ${user?.email ?? 'your email'}',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      if (user != null && !user.isEmailVerified) ...<Widget>[
                        FilledButton(
                          onPressed: submitting
                              ? null
                              : context.read<EmailVerificationCubit>().send,
                          child: const Text('Send verification email'),
                        ),
                        TextButton(
                          onPressed: submitting
                              ? null
                              : context.read<EmailVerificationCubit>().reload,
                          child: const Text("I've verified — refresh"),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
