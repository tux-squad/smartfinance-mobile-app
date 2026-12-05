import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/paginated_response.dart';
import '../../domain/entities/scoring_entities.dart';
import '../providers/scoring_providers.dart';

/// Immutable UI state for the Credit Scoring & Pre-Evaluation screen.
class ScoringState extends Equatable {
  const ScoringState({
    this.isLoading = false,
    this.isEvaluating = false,
    this.preEvaluation,
    this.formalScores = const [],
    this.monthlyIncome = 3500,
    this.monthlyDebts = 450,
    this.currency = 'USD',
    this.termMonths = 48,
    this.annualEffectiveRate = 12.5,
    this.errorMessage,
    this.infoMessage,
  });

  final bool isLoading;
  final bool isEvaluating;
  final CreditScorePreEvaluation? preEvaluation;
  final List<CreditScore> formalScores;
  final double monthlyIncome;
  final double monthlyDebts;
  final String currency;
  final int termMonths;
  final double annualEffectiveRate;
  final String? errorMessage;
  final String? infoMessage;

  ScoringState copyWith({
    bool? isLoading,
    bool? isEvaluating,
    CreditScorePreEvaluation? preEvaluation,
    List<CreditScore>? formalScores,
    double? monthlyIncome,
    double? monthlyDebts,
    String? currency,
    int? termMonths,
    double? annualEffectiveRate,
    String? errorMessage,
    bool clearError = false,
    String? infoMessage,
    bool clearInfo = false,
  }) {
    return ScoringState(
      isLoading: isLoading ?? this.isLoading,
      isEvaluating: isEvaluating ?? this.isEvaluating,
      preEvaluation: preEvaluation ?? this.preEvaluation,
      formalScores: formalScores ?? this.formalScores,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      monthlyDebts: monthlyDebts ?? this.monthlyDebts,
      currency: currency ?? this.currency,
      termMonths: termMonths ?? this.termMonths,
      annualEffectiveRate: annualEffectiveRate ?? this.annualEffectiveRate,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfo ? null : (infoMessage ?? this.infoMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isEvaluating,
        preEvaluation,
        formalScores,
        monthlyIncome,
        monthlyDebts,
        currency,
        termMonths,
        annualEffectiveRate,
        errorMessage,
        infoMessage,
      ];
}

/// Controller managing buyer credit pre-evaluation (300 - 950) and formal
/// credit score history.
class ScoringController extends Notifier<ScoringState> {
  @override
  ScoringState build() => const ScoringState();

  Future<void> loadInitial() async {
    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);

    final preEvalFuture =
        ref.read(getPreloadedPreEvaluationUseCaseProvider).call();
    final scoresFuture =
        ref.read(getCreditScoresUseCaseProvider).call(size: 20);

    final results = await Future.wait([preEvalFuture, scoresFuture]);
    final preEvalRes = results[0] as Result<CreditScorePreEvaluation>;
    final scoresRes = results[1] as Result<PaginatedResponse<CreditScore>>;

    final preEval = switch (preEvalRes) {
      Success<CreditScorePreEvaluation>(:final value) => value,
      Err<CreditScorePreEvaluation>() => state.preEvaluation,
    };
    final scores = switch (scoresRes) {
      Success<PaginatedResponse<CreditScore>>(:final value) => value.content,
      Err<PaginatedResponse<CreditScore>>() => <CreditScore>[],
    };

    final errorMsg = switch (preEvalRes) {
      Err<CreditScorePreEvaluation>(:final failure) when preEval == null =>
        failure.message,
      _ => null,
    };

    state = state.copyWith(
      isLoading: false,
      preEvaluation: preEval,
      formalScores: scores,
      monthlyIncome: preEval?.monthlyIncome ?? state.monthlyIncome,
      monthlyDebts: preEval?.monthlyDebts ?? state.monthlyDebts,
      currency: preEval?.currency ?? state.currency,
      errorMessage: errorMsg,
    );
  }

  void updateInputs({
    double? monthlyIncome,
    double? monthlyDebts,
    String? currency,
    int? termMonths,
    double? annualEffectiveRate,
  }) {
    state = state.copyWith(
      monthlyIncome: monthlyIncome,
      monthlyDebts: monthlyDebts,
      currency: currency,
      termMonths: termMonths,
      annualEffectiveRate: annualEffectiveRate,
      clearError: true,
      clearInfo: true,
    );
  }

  Future<void> runCustomPreEvaluation() async {
    state = state.copyWith(
      isEvaluating: true,
      clearError: true,
      clearInfo: true,
    );

    final result = await ref.read(runCustomPreEvaluationUseCaseProvider).call(
          PreEvaluateCommand(
            monthlyIncomeAmount: state.monthlyIncome,
            monthlyDebtsAmount: state.monthlyDebts,
            currency: state.currency,
            termMonths: state.termMonths,
            annualEffectiveRate: state.annualEffectiveRate,
          ),
        );

    switch (result) {
      case Success<CreditScorePreEvaluation>(:final value):
        state = state.copyWith(
          isEvaluating: false,
          preEvaluation: value,
          infoMessage: 'Credit pre-evaluation updated.',
        );
      case Err<CreditScorePreEvaluation>(:final failure):
        state = state.copyWith(
          isEvaluating: false,
          errorMessage: failure.message,
        );
    }
  }

  Future<void> deleteFormalScore(String id) async {
    final result = await ref.read(deleteCreditScoreUseCaseProvider).call(id);
    switch (result) {
      case Success<void>():
        state = state.copyWith(
          formalScores: state.formalScores
              .where((s) => s.id != id)
              .toList(growable: false),
          infoMessage: 'Score record deleted.',
        );
      case Err<void>(:final failure):
        state = state.copyWith(errorMessage: failure.message);
    }
  }
}
