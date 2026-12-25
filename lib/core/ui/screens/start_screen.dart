import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quiz_master/features/auth/presentation/controllers/auth_controller.dart';
import 'package:quiz_master/features/auth/presentation/screens/profile_screen.dart';
import 'package:quiz_master/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:quiz_master/features/auth/presentation/widgets/sync_status_card.dart';
import 'package:quiz_master/features/quiz/presentation/screens/quiz_history_screen.dart';
import 'package:quiz_master/features/quiz/presentation/screens/quiz_list_screen.dart';
import 'package:quiz_master/features/quiz/presentation/widgets/quiz_outlined_button.dart';
import 'package:quiz_master/features/settings/presentation/pages/settings_page.dart';

class StartScreen extends ConsumerWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final user = ref.watch(currentUserProvider);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              Align(
                child: Image.asset(
                  'assets/images/quiz_master_icon.png',
                  color: colorScheme.primary,
                  width: 150,
                ),
              ),
              const SizedBox(height: 40),
              SyncStatusCard(
                colorScheme: colorScheme,
                userName: user?.displayName,
                isSignedIn: user != null,
                onTap: user == null
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignInScreen(),
                          ),
                        );
                      }
                    : null,
              ),
              const SizedBox(height: 32),
              Column(
                children: [
                  CircularBorderedButton(
                    text: 'Play Quiz',
                    icon: Icons.play_arrow,
                    isRightAligned: false,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const QuizListScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  CircularBorderedButton(
                    text: 'History ',
                    icon: Icons.history,
                    isRightAligned: false,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const QuizHistoryScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  CircularBorderedButton(
                    text: 'Settings ',
                    icon: Icons.settings,
                    isRightAligned: false,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SettingsScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  CircularBorderedButton(
                    text: 'Profile',
                    icon: Icons.person,
                    isRightAligned: false,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ProfileScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
