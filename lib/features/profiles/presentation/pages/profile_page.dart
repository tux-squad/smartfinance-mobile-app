import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/presentation/providers/core_providers.dart';
import '../../../../core/presentation/widgets/sf_page_header.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../iam/presentation/providers/iam_providers.dart';
import '../../domain/entities/customer_profile.dart';
import '../controllers/profile_controller.dart';
import '../providers/profile_providers.dart';

/// Buyer Profile page inspired by DriveOS's clean card architecture and
/// harmonized with the SmartFinance Drive navy palette.
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(profileControllerProvider.notifier).loadProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileControllerProvider);
    final controller = ref.read(profileControllerProvider.notifier);
    final session = ref.watch(authControllerProvider).session;
    final currentLocale = ref.watch(localeProvider).languageCode;
    final colors = Theme.of(context).extension<SmartFinanceColors>() ??
        SmartFinanceColors.light;

    ref.listen<ProfileState>(profileControllerProvider, (prev, next) {
      if (next.infoMessage != null && next.infoMessage != prev?.infoMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.infoMessage!),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.brandNavy,
          ),
        );
      }
      if (next.errorMessage != null &&
          next.errorMessage != prev?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            behavior: SnackBarBehavior.floating,
            backgroundColor: colors.danger,
          ),
        );
      }
    });

    final profile = state.profile;
    final displayName =
        profile?.fullLegalNames ?? session?.username ?? 'Buyer Account';
    final email = profile?.email ?? '';

    return Scaffold(
      backgroundColor: AppColors.surface50,
      body: SfCollapsibleHeaderBody(
        header: const SfPageHeader(
          title: 'Profile',
          subtitle: 'RENIEC-verified buyer account',
        ),
        body: state.isLoading && profile == null
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: () => controller.loadProfile(),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
                  children: [
                    _IdentityHeroCard(
                      displayName: displayName,
                      email: email,
                      nationalId: profile?.nationalId,
                      colors: colors,
                    ),
                    const SizedBox(height: 14),
                    if (profile != null) ...[
                      _ProfileDetailsCard(
                        profile: profile,
                        onEdit: () => _openEditSheet(context, profile),
                      ),
                      const SizedBox(height: 14),
                    ] else if (state.errorMessage != null) ...[
                      _RetryProfileCard(
                        message: state.errorMessage!,
                        onRetry: () => controller.loadProfile(),
                        colors: colors,
                      ),
                      const SizedBox(height: 14),
                    ],
                    _PreferencesCard(
                      currentLanguageCode: currentLocale,
                      onSelectLanguage: (code) =>
                          ref.read(localeProvider.notifier).setLocale(code),
                    ),
                    const SizedBox(height: 16),
                    _SignOutButton(
                      onTap: () => _confirmAndSignOut(context),
                      colors: colors,
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Future<void> _openEditSheet(
    BuildContext context,
    CustomerProfile profile,
  ) async {
    final codeCtrl = TextEditingController(text: profile.phoneCountryCode);
    final phoneCtrl = TextEditingController(text: profile.mobilePhone);
    final incomeCtrl = TextEditingController(
      text: profile.monthlyIncomeAmount.toStringAsFixed(0),
    );
    var selectedCurrency = profile.monthlyIncomeCurrency.toUpperCase();
    var selectedEmployment = profile.employmentStatus;

    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.surface0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final isSaving = ref.watch(profileControllerProvider).isSaving;
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  14,
                  16,
                  16 + MediaQuery.of(ctx).viewInsets.bottom,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.surface200,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Edit Profile',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandNavy,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          SizedBox(
                            width: 88,
                            child: TextField(
                              controller: codeCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Code',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: phoneCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'Mobile Phone',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: incomeCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Monthly Income',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            width: 104,
                            child: DropdownButtonFormField<String>(
                              initialValue: selectedCurrency,
                              decoration: const InputDecoration(
                                labelText: 'Currency',
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'USD',
                                  child: Text('USD'),
                                ),
                                DropdownMenuItem(
                                  value: 'PEN',
                                  child: Text('PEN'),
                                ),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  setModalState(() => selectedCurrency = val);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedEmployment,
                        decoration: const InputDecoration(
                          labelText: 'Employment Status',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'EMPLOYED',
                            child: Text('Employed'),
                          ),
                          DropdownMenuItem(
                            value: 'SELF_EMPLOYED',
                            child: Text('Self-employed'),
                          ),
                          DropdownMenuItem(
                            value: 'BUSINESS_OWNER',
                            child: Text('Business Owner'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() => selectedEmployment = val);
                          }
                        },
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 50,
                        child: FilledButton(
                          onPressed: isSaving
                              ? null
                              : () async {
                                  final income =
                                      double.tryParse(incomeCtrl.text.trim()) ??
                                          0;
                                  final ok = await ref
                                      .read(profileControllerProvider.notifier)
                                      .updateProfile(
                                        phoneCountryCode: codeCtrl.text.trim(),
                                        mobilePhone: phoneCtrl.text.trim(),
                                        monthlyIncomeAmount: income,
                                        monthlyIncomeCurrency: selectedCurrency,
                                        employmentStatus: selectedEmployment,
                                      );
                                  if (ok && sheetCtx.mounted) {
                                    Navigator.of(sheetCtx).pop();
                                  }
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.brandPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(isSaving ? 'Saving...' : 'Save Changes'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmAndSignOut(BuildContext context) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.surface0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.surface200,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Sign Out',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandNavy,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Are you sure you want to sign out of your SmartFinance Drive account?',
                  style: TextStyle(fontSize: 13.5, color: AppColors.surface700),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(sheetCtx).pop(false),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.of(sheetCtx).pop(true),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          backgroundColor: AppColors.red,
                          foregroundColor: AppColors.surface0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Sign Out'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirmed != true || !context.mounted) return;
    await ref.read(authControllerProvider.notifier).signOut();
    if (context.mounted) {
      context.go('/login');
    }
  }
}

class _IdentityHeroCard extends StatelessWidget {
  const _IdentityHeroCard({
    required this.displayName,
    required this.email,
    required this.nationalId,
    required this.colors,
  });

  final String displayName;
  final String email;
  final String? nationalId;
  final SmartFinanceColors colors;

  @override
  Widget build(BuildContext context) {
    final initial =
        displayName.isNotEmpty ? displayName[0].toUpperCase() : 'B';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.brandNavy, AppColors.primary800],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary700),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.surface0.withValues(alpha: 0.14),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primary200.withValues(alpha: 0.5),
                width: 2,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              initial,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.surface0,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            displayName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.surface0,
            ),
          ),
          if (email.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              email,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.primary200,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: colors.success.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: colors.success.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_rounded,
                      size: 14,
                      color: colors.successSurface,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'RENIEC Verified',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: colors.successSurface,
                      ),
                    ),
                  ],
                ),
              ),
              if (nationalId != null && nationalId!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface0.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'DNI $nationalId',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.surface0,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileDetailsCard extends StatelessWidget {
  const _ProfileDetailsCard({
    required this.profile,
    required this.onEdit,
  });

  final CustomerProfile profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final incomeFormatted = NumberFormat.currency(
      symbol: '${profile.monthlyIncomeCurrency} ',
      decimalDigits: 0,
    ).format(profile.monthlyIncomeAmount);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface0,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.surface200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.badge_outlined,
                size: 18,
                color: AppColors.brandPrimary,
              ),
              const SizedBox(width: 8),
              const Text(
                'Personal & Financial Info',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandNavy,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: onEdit,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.brandPrimary,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                icon: const Icon(Icons.edit_outlined, size: 15),
                label: const Text(
                  'Edit',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _InfoRow('National ID', profile.nationalId),
          _InfoRow(
            'Date of Birth',
            DateFormat('dd MMM yyyy').format(profile.dateOfBirth),
          ),
          _InfoRow(
            'Phone',
            '${profile.phoneCountryCode} ${profile.mobilePhone}',
          ),
          _InfoRow('Monthly Income', incomeFormatted),
          _InfoRow(
            'Employment',
            profile.employmentStatus.replaceAll('_', ' '),
            showDivider: false,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value, {this.showDivider = true});

  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.surface700,
                ),
              ),
              Flexible(
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brandNavy,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          const Divider(height: 1, color: AppColors.surface100),
      ],
    );
  }
}

class _PreferencesCard extends StatelessWidget {
  const _PreferencesCard({
    required this.currentLanguageCode,
    required this.onSelectLanguage,
  });

  final String currentLanguageCode;
  final ValueChanged<String> onSelectLanguage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface0,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.surface200),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.translate_rounded,
            size: 18,
            color: AppColors.brandPrimary,
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Language',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: AppColors.brandNavy,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: AppColors.surface100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: ['en', 'es'].map((code) {
                final active = currentLanguageCode == code;
                return GestureDetector(
                  onTap: () => onSelectLanguage(code),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: active ? AppColors.surface0 : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      code.toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: active
                            ? AppColors.brandPrimary
                            : AppColors.surface700,
                      ),
                    ),
                  ),
                );
              }).toList(growable: false),
            ),
          ),
        ],
      ),
    );
  }
}

class _RetryProfileCard extends StatelessWidget {
  const _RetryProfileCard({
    required this.message,
    required this.onRetry,
    required this.colors,
  });

  final String message;
  final VoidCallback onRetry;
  final SmartFinanceColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface0,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.surface200),
      ),
      child: Column(
        children: [
          Icon(Icons.cloud_off_rounded, size: 32, color: colors.danger),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AppColors.surface700),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _SignOutButton extends StatelessWidget {
  const _SignOutButton({required this.onTap, required this.colors});

  final VoidCallback onTap;
  final SmartFinanceColors colors;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton.icon(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.danger,
          backgroundColor: AppColors.surface0,
          side: BorderSide(color: colors.danger.withValues(alpha: 0.35)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        icon: const Icon(Icons.logout_rounded, size: 19),
        label: const Text('Sign Out'),
      ),
    );
  }
}
