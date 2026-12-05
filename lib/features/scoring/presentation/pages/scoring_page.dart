import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/presentation/widgets/sf_page_header.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/scoring_entities.dart';
import '../controllers/scoring_controller.dart';
import '../providers/scoring_providers.dart';

/// Credit Scoring & Pre-Evaluation page featuring an animated 300-950
/// score gauge, DTI breakdown, and custom pre-evaluation simulator.
class ScoringPage extends ConsumerStatefulWidget {
  const ScoringPage({super.key});

  @override
  ConsumerState<ScoringPage> createState() => _ScoringPageState();
}

class _ScoringPageState extends ConsumerState<ScoringPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(scoringControllerProvider.notifier).loadInitial();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(scoringControllerProvider);
    final controller = ref.read(scoringControllerProvider.notifier);
    final colors = Theme.of(context).extension<SmartFinanceColors>() ??
        SmartFinanceColors.light;

    ref.listen<ScoringState>(scoringControllerProvider, (prev, next) {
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

    return Scaffold(
      backgroundColor: AppColors.surface50,
      body: SfCollapsibleHeaderBody(
        header: SfPageHeader(
          title: 'Credit Scoring',
          subtitle: 'Pre-evaluation score (300 - 950) & DTI',
          actions: [
            _HistoryHeaderButton(
              count: state.formalScores.length,
              onTap: () => _openScoreHistorySheet(context, state, colors),
            ),
          ],
        ),
        body: state.isLoading && state.preEvaluation == null
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: () => controller.loadInitial(),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
                  children: [
                    _ScoreGaugeHeroCard(
                      preEvaluation: state.preEvaluation,
                      isEvaluating: state.isEvaluating,
                      colors: colors,
                    ),
                    if (state.preEvaluation != null) ...[
                      const SizedBox(height: 14),
                      _DtiBreakdownCard(
                        evaluation: state.preEvaluation!,
                        colors: colors,
                      ),
                    ],
                    const SizedBox(height: 14),
                    _CustomPreEvaluationCard(state: state),
                  ],
                ),
              ),
      ),
    );
  }

  Future<void> _openScoreHistorySheet(
    BuildContext context,
    ScoringState state,
    SmartFinanceColors colors,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.surface0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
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
                  'Formal Score Evaluations',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandNavy,
                  ),
                ),
                const SizedBox(height: 10),
                if (state.formalScores.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'No formal credit score records yet.',
                        style: TextStyle(color: AppColors.surface700),
                      ),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: state.formalScores.length,
                      separatorBuilder: (context, index) => const Divider(
                        height: 1,
                        color: AppColors.surface100,
                      ),
                      itemBuilder: (context, index) {
                        final score = state.formalScores[index];
                        final tierColor = _riskColor(score.riskTier, colors);
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 4,
                          ),
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: tierColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.verified_user_outlined,
                              color: tierColor,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            '${score.riskTier.apiValue.replaceAll('_', ' ')} · ${score.status}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                              color: AppColors.brandNavy,
                            ),
                          ),
                          subtitle: Text(
                            'DTI ${(score.dtiRatio * 100).toStringAsFixed(1)}% · '
                            'Installment ${score.currency} '
                            '${score.projectedMonthlyInstallmentAmount.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.surface700,
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppColors.red,
                              size: 20,
                            ),
                            onPressed: () {
                              ref
                                  .read(scoringControllerProvider.notifier)
                                  .deleteFormalScore(score.id);
                              Navigator.of(sheetCtx).pop();
                            },
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

Color _riskColor(RiskTier tier, SmartFinanceColors colors) {
  return switch (tier) {
    RiskTier.lowRisk => colors.success,
    RiskTier.moderateRisk => colors.warning,
    RiskTier.highRisk => colors.danger,
  };
}

String _riskLabel(RiskTier tier) {
  return switch (tier) {
    RiskTier.lowRisk => 'Low Risk',
    RiskTier.moderateRisk => 'Moderate Risk',
    RiskTier.highRisk => 'High Risk',
  };
}

class _HistoryHeaderButton extends StatelessWidget {
  const _HistoryHeaderButton({
    required this.count,
    required this.onTap,
  });

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        backgroundColor: AppColors.primary800,
        foregroundColor: AppColors.surface0,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.primary700),
        ),
      ),
      icon: const Icon(Icons.fact_check_outlined, size: 17),
      label: Text(
        'Scores ($count)',
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _ScoreGaugeHeroCard extends StatelessWidget {
  const _ScoreGaugeHeroCard({
    required this.preEvaluation,
    required this.isEvaluating,
    required this.colors,
  });

  final CreditScorePreEvaluation? preEvaluation;
  final bool isEvaluating;
  final SmartFinanceColors colors;

  @override
  Widget build(BuildContext context) {
    final score = preEvaluation?.numericScore ?? 650;
    final tier = preEvaluation?.riskTier ?? RiskTier.moderateRisk;
    final tierColor = _riskColor(tier, colors);
    final currency = preEvaluation?.currency ?? 'USD';
    final dtiPct = ((preEvaluation?.dtiRatio ?? 0) * 100);
    final maxBorrow = preEvaluation?.maxBorrowingCapacity ?? 0;
    final recInstallment = preEvaluation?.recommendedInstallment ?? 0;

    return Container(
      padding: const EdgeInsets.all(18),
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
          Row(
            children: [
              const Text(
                'Credit Pre-Evaluation',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary200,
                ),
              ),
              const Spacer(),
              if (preEvaluation?.overIndebted == true)
                Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: colors.danger.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'High DTI',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.roseSurface,
                    ),
                  ),
                ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: isEvaluating
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary200,
                        ),
                      )
                    : Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: tierColor.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          _riskLabel(tier),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: tierColor,
                          ),
                        ),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: score.toDouble()),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, animatedScore, _) {
              final progress = ((animatedScore - 300) / (950 - 300))
                  .clamp(0.0, 1.0);
              return SizedBox(
                width: 196,
                height: 112,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    CustomPaint(
                      size: const Size(196, 108),
                      painter: _ScoreArcPainter(
                        progress: progress,
                        activeColor: tierColor,
                        trackColor: AppColors.primary700,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            animatedScore.round().toString(),
                            style: const TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w800,
                              color: AppColors.surface0,
                              letterSpacing: -0.8,
                            ),
                          ),
                          const Text(
                            'Range 300 – 950',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.primary200,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.primary700),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _HeroMetric(
                  label: 'DTI Ratio',
                  value: '${dtiPct.toStringAsFixed(1)}%',
                ),
              ),
              Expanded(
                child: _HeroMetric(
                  label: 'Max Borrowing',
                  value: NumberFormat.currency(
                    symbol: '$currency ',
                    decimalDigits: 0,
                  ).format(maxBorrow),
                ),
              ),
              Expanded(
                child: _HeroMetric(
                  label: 'Rec. Quota',
                  value: NumberFormat.currency(
                    symbol: '$currency ',
                    decimalDigits: 0,
                  ).format(recInstallment),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.primary200),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: AppColors.surface0,
          ),
        ),
      ],
    );
  }
}

class _ScoreArcPainter extends CustomPainter {
  const _ScoreArcPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
  });

  final double progress;
  final Color activeColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 12.0;
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      (size.height - strokeWidth / 2) * 2,
    );

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, math.pi, math.pi, false, trackPaint);
    canvas.drawArc(rect, math.pi, math.pi * progress, false, activePaint);
  }

  @override
  bool shouldRepaint(covariant _ScoreArcPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor;
  }
}

class _DtiBreakdownCard extends StatelessWidget {
  const _DtiBreakdownCard({
    required this.evaluation,
    required this.colors,
  });

  final CreditScorePreEvaluation evaluation;
  final SmartFinanceColors colors;

  @override
  Widget build(BuildContext context) {
    final dtiFraction = evaluation.dtiRatio.clamp(0.0, 1.0);
    final barColor = dtiFraction <= 0.35
        ? colors.success
        : (dtiFraction <= 0.45 ? colors.warning : colors.danger);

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
              Icon(Icons.speed_rounded, size: 18, color: colors.scoringIndigo),
              const SizedBox(width: 8),
              const Text(
                'Debt-to-Income & Capacity',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 10,
              color: AppColors.surface100,
              alignment: Alignment.centerLeft,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: dtiFraction),
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return FractionallySizedBox(
                    widthFactor: value,
                    child: Container(
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Current DTI: ${(dtiFraction * 100).toStringAsFixed(1)}% '
            '(recommended <= 35%)',
            style: const TextStyle(fontSize: 11.5, color: AppColors.surface700),
          ),
          const SizedBox(height: 12),
          _BreakdownRow(
            'Monthly Income',
            '${evaluation.currency} ${evaluation.monthlyIncome.toStringAsFixed(0)}',
          ),
          _BreakdownRow(
            'Monthly Debts',
            '${evaluation.currency} ${evaluation.monthlyDebts.toStringAsFixed(0)}',
          ),
          _BreakdownRow(
            'Recommended Installment',
            '${evaluation.currency} ${evaluation.recommendedInstallment.toStringAsFixed(0)}',
          ),
          _BreakdownRow(
            'Max Borrowing Capacity',
            '${evaluation.currency} ${evaluation.maxBorrowingCapacity.toStringAsFixed(0)}',
            showDivider: false,
          ),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow(this.label, this.value, {this.showDivider = true});

  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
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
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandNavy,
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

class _CustomPreEvaluationCard extends ConsumerWidget {
  const _CustomPreEvaluationCard({required this.state});

  final ScoringState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(scoringControllerProvider.notifier);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface0,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.surface200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Text(
                'Custom Pre-Evaluation',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandNavy,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: AppColors.surface100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: ['USD', 'PEN'].map((curr) {
                    final active = state.currency.toUpperCase() == curr;
                    return GestureDetector(
                      onTap: () => controller.updateInputs(currency: curr),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? AppColors.surface0
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          curr,
                          style: TextStyle(
                            fontSize: 11,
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
          const SizedBox(height: 14),
          _EditableSliderRow(
            label: 'Monthly Income',
            prefix: '${state.currency} ',
            value: state.monthlyIncome.clamp(500, 30000),
            rawValue: state.monthlyIncome,
            min: 500,
            max: 30000,
            divisions: 59,
            onChanged: (v) => controller.updateInputs(monthlyIncome: v),
            onManualSubmit: (v) => controller.updateInputs(monthlyIncome: v),
          ),
          const SizedBox(height: 8),
          _EditableSliderRow(
            label: 'Monthly Debts',
            prefix: '${state.currency} ',
            value: state.monthlyDebts.clamp(0, 15000),
            rawValue: state.monthlyDebts,
            min: 0,
            max: 15000,
            divisions: 60,
            onChanged: (v) => controller.updateInputs(monthlyDebts: v),
            onManualSubmit: (v) => controller.updateInputs(monthlyDebts: v),
          ),
          const SizedBox(height: 8),
          const Text(
            'Target Term',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.brandNavy,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 44,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.surface100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.surface200),
            ),
            child: Row(
              children: [24, 36, 48, 60].map((months) {
                final selected = state.termMonths == months;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => controller.updateInputs(termMonths: months),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.surface0
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                        boxShadow: selected
                            ? [
                                BoxShadow(
                                  color: AppColors.brandNavy.withValues(
                                    alpha: 0.08,
                                  ),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: Text(
                        '${months}m',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? AppColors.brandPrimary
                              : AppColors.surface700,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(growable: false),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: state.isEvaluating
                  ? null
                  : () => controller.runCustomPreEvaluation(),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.brandPrimary,
                foregroundColor: AppColors.surface0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              icon: state.isEvaluating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.surface0,
                      ),
                    )
                  : const Icon(Icons.analytics_outlined, size: 20),
              label: Text(
                state.isEvaluating
                    ? 'Evaluating Profile...'
                    : 'Calculate Pre-Evaluation',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditableSliderRow extends StatefulWidget {
  const _EditableSliderRow({
    required this.label,
    required this.value,
    required this.rawValue,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
    required this.onManualSubmit,
    this.prefix = '',
  });

  final String label;
  final double value;
  final double rawValue;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onManualSubmit;
  final String prefix;

  @override
  State<_EditableSliderRow> createState() => _EditableSliderRowState();
}

class _EditableSliderRowState extends State<_EditableSliderRow> {
  bool _editing = false;
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode()..addListener(_handleFocus);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocus);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleFocus() {
    if (!_focusNode.hasFocus && _editing) {
      _commit();
    }
  }

  void _startEditing() {
    _controller.text = widget.rawValue.toStringAsFixed(0);
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _controller.text.length,
    );
    setState(() => _editing = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  void _commit() {
    final parsed = double.tryParse(_controller.text.replaceAll(',', '.').trim());
    setState(() => _editing = false);
    if (parsed != null) {
      widget.onManualSubmit(parsed.clamp(0, 500000).toDouble());
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatted = NumberFormat.decimalPattern().format(
      widget.rawValue.round(),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              widget.label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.brandNavy,
              ),
            ),
            const Spacer(),
            if (_editing)
              SizedBox(
                width: 112,
                height: 30,
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandPrimary,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    filled: true,
                    fillColor: AppColors.primary50,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: AppColors.brandPrimary,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: AppColors.brandPrimary,
                      ),
                    ),
                  ),
                  onSubmitted: (_) => _commit(),
                ),
              )
            else
              GestureDetector(
                onTap: _startEditing,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.primary100),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${widget.prefix}$formatted',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandPrimary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.edit_rounded,
                        size: 11,
                        color: AppColors.brandPrimary,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.brandPrimary,
            inactiveTrackColor: AppColors.surface200,
            thumbColor: AppColors.brandPrimary,
            overlayColor: AppColors.brandPrimary.withValues(alpha: 0.14),
            trackHeight: 4,
          ),
          child: Slider(
            value: widget.value,
            min: widget.min,
            max: widget.max,
            divisions: widget.divisions,
            onChanged: widget.onChanged,
          ),
        ),
      ],
    );
  }
}
