import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/iam_providers.dart';
import '../widgets/auth_animated_widgets.dart';

/// Password recovery and token-based reset screen.
class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _emailController = TextEditingController();
  final _tokenController = TextEditingController();
  final _newPasswordController = TextEditingController();
  bool _hasRequestedReset = false;
  int _shakeCounter = 0;

  @override
  void dispose() {
    _emailController.dispose();
    _tokenController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  Future<void> _requestRecovery() async {
    final ok = await ref
        .read(authControllerProvider.notifier)
        .requestPasswordRecovery(_emailController.text);
    if (ok && mounted) {
      setState(() => _hasRequestedReset = true);
    } else if (mounted) {
      setState(() => _shakeCounter++);
    }
  }

  Future<void> _resetPassword() async {
    final ok = await ref.read(authControllerProvider.notifier).resetPassword(
          resetToken: _tokenController.text,
          newPassword: _newPasswordController.text,
        );
    if (ok && mounted) {
      Navigator.of(context).pop();
    } else if (mounted) {
      setState(() => _shakeCounter++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              const AuthBrandHeader(
                title: 'Recover Password',
                subtitle:
                    'Request a reset token via email and set a new password.',
                showBackButton: true,
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: ShakeOnError(
                  shakeTrigger: _shakeCounter,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AuthFeedbackBanner(
                            errorMessage: authState.errorMessage,
                            infoMessage: authState.infoMessage,
                          ),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 280),
                            child: !_hasRequestedReset
                                ? Column(
                                    key: const ValueKey('request_recovery'),
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      TextField(
                                        controller: _emailController,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        decoration: const InputDecoration(
                                          labelText: 'Account email',
                                          prefixIcon:
                                              Icon(Icons.mail_outline_rounded),
                                        ),
                                      ),
                                      const SizedBox(height: 18),
                                      AnimatedSubmitButton(
                                        label: 'Send Recovery Email',
                                        isLoading: authState.isBusy,
                                        onPressed: _requestRecovery,
                                      ),
                                    ],
                                  )
                                : Column(
                                    key: const ValueKey('confirm_reset'),
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      TextField(
                                        controller: _tokenController,
                                        decoration: const InputDecoration(
                                          labelText: 'Reset token',
                                          prefixIcon: Icon(Icons.key_outlined),
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      TextField(
                                        controller: _newPasswordController,
                                        obscureText: true,
                                        decoration: const InputDecoration(
                                          labelText: 'New password',
                                          prefixIcon:
                                              Icon(Icons.lock_reset_rounded),
                                        ),
                                      ),
                                      const SizedBox(height: 18),
                                      AnimatedSubmitButton(
                                        label: 'Reset Password',
                                        isLoading: authState.isBusy,
                                        onPressed: _resetPassword,
                                      ),
                                    ],
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
