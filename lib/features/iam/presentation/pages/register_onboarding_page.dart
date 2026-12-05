import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../controllers/auth_controller.dart';
import '../providers/iam_providers.dart';
import '../widgets/auth_animated_widgets.dart';

/// 3-step atomic buyer onboarding flow with email OTP and RENIEC DNI lookup.
class RegisterOnboardingPage extends ConsumerStatefulWidget {
  const RegisterOnboardingPage({super.key});

  @override
  ConsumerState<RegisterOnboardingPage> createState() =>
      _RegisterOnboardingPageState();
}

class _RegisterOnboardingPageState
    extends ConsumerState<RegisterOnboardingPage> {
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _dniController = TextEditingController();
  final _fullNamesController = TextEditingController();
  final _phoneController = TextEditingController();
  final _incomeController = TextEditingController();
  final _passwordController = TextEditingController();

  DateTime _dateOfBirth = DateTime(1996, 1, 15);
  String _currency = 'PEN';
  String _employmentStatus = 'EMPLOYED';
  bool _termsAccepted = true;
  int _shakeCounter = 0;

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _dniController.dispose();
    _fullNamesController.dispose();
    _phoneController.dispose();
    _incomeController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final ok = await ref
        .read(authControllerProvider.notifier)
        .sendEmailVerification(_emailController.text);
    if (!ok && mounted) setState(() => _shakeCounter++);
  }

  Future<void> _verifyOtp() async {
    final ok = await ref
        .read(authControllerProvider.notifier)
        .verifyEmailOtp(_otpController.text);
    if (!ok && mounted) setState(() => _shakeCounter++);
  }

  Future<void> _lookupReniec() async {
    final info = await ref
        .read(authControllerProvider.notifier)
        .lookupReniecDni(_dniController.text);
    if (info != null && mounted) {
      _fullNamesController.text = info.fullLegalName;
      if (info.birthDate != null) {
        setState(() => _dateOfBirth = info.birthDate!);
      }
    } else if (mounted) {
      setState(() => _shakeCounter++);
    }
  }

  Future<void> _completeOnboarding() async {
    final income = double.tryParse(_incomeController.text.trim()) ?? -1;
    final ok =
        await ref.read(authControllerProvider.notifier).completeBuyerOnboarding(
              password: _passwordController.text,
              termsAccepted: _termsAccepted,
              dni: _dniController.text,
              fullLegalNames: _fullNamesController.text,
              dateOfBirth: _dateOfBirth,
              phoneCountryCode: '+51',
              mobilePhone: _phoneController.text,
              monthlyIncomeAmount: income,
              monthlyIncomeCurrency: _currency,
              employmentStatus: _employmentStatus,
            );
    if (!ok && mounted) setState(() => _shakeCounter++);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final step = authState.onboardingStep;

    return Scaffold(
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              AuthBrandHeader(
                title: 'Create Buyer Account',
                subtitle: switch (step) {
                  0 => 'Step 1 of 3 — Verify your email address',
                  1 => 'Step 2 of 3 — Enter your 6-digit OTP code',
                  _ => 'Step 3 of 3 — Identity (RENIEC) & financial profile',
                },
                showBackButton: true,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                child: Column(
                  children: [
                    _AnimatedStepProgress(currentStep: step),
                    const SizedBox(height: 16),
                    ShakeOnError(
                      shakeTrigger: _shakeCounter,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              AuthFeedbackBanner(
                                errorMessage: authState.errorMessage,
                                infoMessage: authState.infoMessage,
                              ),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 300),
                                transitionBuilder: (child, animation) =>
                                    FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(0.06, 0),
                                      end: Offset.zero,
                                    ).animate(animation),
                                    child: child,
                                  ),
                                ),
                                child: switch (step) {
                                  0 => _buildEmailStep(authState),
                                  1 => _buildOtpStep(authState),
                                  _ => _buildIdentityStep(authState),
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmailStep(AuthState authState) {
    return Column(
      key: const ValueKey('onboarding_step_0'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('onboarding_email_field'),
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Email address',
            hintText: 'buyer@example.com',
            prefixIcon: Icon(Icons.mail_outline_rounded),
          ),
        ),
        const SizedBox(height: 20),
        AnimatedSubmitButton(
          key: const ValueKey('send_otp_button'),
          label: 'Send Verification Code',
          isLoading: authState.isBusy,
          onPressed: _sendOtp,
        ),
      ],
    );
  }

  Widget _buildOtpStep(AuthState authState) {
    return Column(
      key: const ValueKey('onboarding_step_1'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('onboarding_otp_field'),
          controller: _otpController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          decoration: const InputDecoration(
            labelText: '6-digit verification code',
            hintText: '123456',
            prefixIcon: Icon(Icons.pin_outlined),
          ),
        ),
        const SizedBox(height: 16),
        AnimatedSubmitButton(
          key: const ValueKey('verify_otp_button'),
          label: 'Verify Code',
          isLoading: authState.isBusy,
          onPressed: _verifyOtp,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () =>
              ref.read(authControllerProvider.notifier).setOnboardingStep(0),
          child: const Text('Change email'),
        ),
      ],
    );
  }

  Widget _buildIdentityStep(AuthState authState) {
    return Column(
      key: const ValueKey('onboarding_step_2'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('onboarding_dni_field'),
                controller: _dniController,
                keyboardType: TextInputType.number,
                maxLength: 8,
                decoration: const InputDecoration(
                  labelText: 'DNI (8 digits)',
                  prefixIcon: Icon(Icons.badge_outlined),
                  counterText: '',
                ),
              ),
            ),
            const SizedBox(width: 10),
            FilledButton.tonal(
              key: const ValueKey('reniec_lookup_button'),
              onPressed: authState.isLookingUpDni ? null : _lookupReniec,
              child: authState.isLookingUpDni
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('RENIEC'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        TextField(
          key: const ValueKey('onboarding_names_field'),
          controller: _fullNamesController,
          decoration: const InputDecoration(
            labelText: 'Full legal names',
            prefixIcon: Icon(Icons.person_outline_rounded),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          key: const ValueKey('onboarding_phone_field'),
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Mobile phone (+51)',
            hintText: '987654321',
            prefixIcon: Icon(Icons.phone_android_rounded),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: TextField(
                key: const ValueKey('onboarding_income_field'),
                controller: _incomeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Monthly income',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _currency,
                decoration: const InputDecoration(labelText: 'Currency'),
                items: const [
                  DropdownMenuItem(value: 'PEN', child: Text('PEN')),
                  DropdownMenuItem(value: 'USD', child: Text('USD')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _currency = v);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          initialValue: _employmentStatus,
          decoration: const InputDecoration(labelText: 'Employment status'),
          items: const [
            DropdownMenuItem(value: 'EMPLOYED', child: Text('Employed')),
            DropdownMenuItem(
              value: 'SELF_EMPLOYED',
              child: Text('Self-employed'),
            ),
            DropdownMenuItem(
              value: 'BUSINESS_OWNER',
              child: Text('Business owner'),
            ),
          ],
          onChanged: (v) {
            if (v != null) setState(() => _employmentStatus = v);
          },
        ),
        const SizedBox(height: 14),
        TextField(
          key: const ValueKey('onboarding_password_field'),
          controller: _passwordController,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Password (min 8 chars)',
            prefixIcon: Icon(Icons.lock_outline_rounded),
          ),
        ),
        const SizedBox(height: 8),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: _termsAccepted,
          onChanged: (v) => setState(() => _termsAccepted = v ?? false),
          title: const Text('I accept the SmartFinance Drive Terms & Privacy'),
        ),
        const SizedBox(height: 12),
        AnimatedSubmitButton(
          key: const ValueKey('complete_onboarding_button'),
          label: 'Complete Registration',
          isLoading: authState.isBusy,
          isSuccess: authState.isSuccessMorph,
          onPressed: _completeOnboarding,
        ),
      ],
    );
  }
}

class _AnimatedStepProgress extends StatelessWidget {
  const _AnimatedStepProgress({required this.currentStep});

  final int currentStep;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(3, (index) {
        final active = index <= currentStep;
        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            height: 6,
            margin: EdgeInsets.only(right: index < 2 ? 8 : 0),
            decoration: BoxDecoration(
              color: active ? AppColors.brandPrimary : AppColors.surface200,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        );
      }),
    );
  }
}
