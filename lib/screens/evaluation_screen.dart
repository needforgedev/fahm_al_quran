import 'package:fahm_al_quran/providers/evaluation_provider.dart';
import 'package:fahm_al_quran/providers/flashcard_provider.dart';
import 'package:fahm_al_quran/providers/navigation_provider.dart';
import 'package:fahm_al_quran/providers/progress_provider.dart';
import 'package:fahm_al_quran/providers/quran_data_provider.dart';
import 'package:fahm_al_quran/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class EvaluationScreen extends StatelessWidget {
  const EvaluationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final eval = context.watch<EvaluationProvider>();

    if (eval.phase == EvaluationPhase.inactive) {
      return const SizedBox.shrink();
    }

    if (eval.isComplete) {
      return _buildResultsView(context, eval);
    }

    return _buildQuizView(context, eval);
  }

  Widget _buildQuizView(BuildContext context, EvaluationProvider eval) {
    final question = eval.currentQuestion!;
    final answered = question.userAnswer != null;
    final progress = (eval.currentIndex + 1) / eval.totalQuestions;

    final phaseTitle = switch (eval.phase) {
      EvaluationPhase.preSession => "QUICK REVIEW",
      EvaluationPhase.endOfSession =>
        eval.isRetryRound ? "RETRY ROUND" : "SESSION QUIZ",
      EvaluationPhase.milestone => "MILESTONE CHECK",
      EvaluationPhase.inactive => "",
    };

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          "$phaseTitle · ${eval.currentIndex + 1} OF ${eval.totalQuestions}",
          style: GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 2.0,
            color: Colors.grey,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.primaryContainer),
          onPressed: () {
            eval.finish();
            context.read<NavigationProvider>().switchTo(0);
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              // Progress bar
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: progress.clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: AppColors.luminousGradient,
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                  ),
                ),
              ),

              const Spacer(flex: 1),

              // Arabic word
              Text(
                question.word.arabic,
                style: TextStyle(fontFamily: 'AlQuranIndoPak',
                  fontSize: 96,
                  color: AppColors.onSurface,
                  height: 1,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                question.word.transliteration,
                style: GoogleFonts.inter(
                  fontSize: 18,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "What does this word mean?",
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppColors.onSurfaceVariant,
                ),
              ),

              const Spacer(flex: 2),

              // Multiple choice options
              ...List.generate(question.options.length, (i) {
                final isCorrect = i == question.correctIndex;
                final isWrongPick = answered &&
                    question.userAnswer == false &&
                    i == question.selectedIndex;

                Color bgColor = AppColors.surfaceContainerLowest;
                Color borderColor = AppColors.surfaceVariant.withAlpha(50);
                Color textColor = AppColors.onSurface;

                if (answered) {
                  if (isCorrect) {
                    bgColor = AppColors.primary.withAlpha(20);
                    borderColor = AppColors.primary;
                    textColor = AppColors.primary;
                  } else if (isWrongPick) {
                    bgColor = AppColors.error.withAlpha(20);
                    borderColor = AppColors.error;
                    textColor = AppColors.error;
                  }
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                    onTap: answered
                        ? null
                        : () => eval.answerQuestion(i),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          vertical: 18, horizontal: 24),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: borderColor, width: 1.5),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              question.options[i],
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: textColor,
                              ),
                            ),
                          ),
                          if (answered && isCorrect)
                            const Icon(Icons.check_circle,
                                color: AppColors.primary, size: 22),
                          if (isWrongPick)
                            const Icon(Icons.cancel,
                                color: AppColors.error, size: 22),
                        ],
                      ),
                    ),
                  ),
                );
              }),

              // Next button (shown after answering)
              if (answered)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: GestureDetector(
                    onTap: () => eval.nextQuestion(),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      decoration: BoxDecoration(
                        gradient: question.userAnswer == true
                            ? AppColors.luminousGradient
                            : null,
                        color: question.userAnswer == true
                            ? null
                            : AppColors.error,
                        borderRadius: BorderRadius.circular(100),
                        boxShadow: [
                          BoxShadow(
                            color: question.userAnswer == true
                                ? AppColors.primary.withAlpha(76)
                                : AppColors.error.withAlpha(76),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          question.userAnswer == true
                              ? "Correct! Next →"
                              : "That's not right. Next →",
                          style: GoogleFonts.manrope(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultsView(BuildContext context, EvaluationProvider eval) {
    final allCorrect = eval.retryWords.isEmpty;
    final scorePercent = (eval.score * 100).toInt();

    final phaseLabel = switch (eval.phase) {
      EvaluationPhase.preSession => "Review",
      EvaluationPhase.endOfSession => "Quiz",
      EvaluationPhase.milestone => "Checkpoint",
      EvaluationPhase.inactive => "",
    };

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Icon(
                allCorrect ? Icons.emoji_events : Icons.trending_up,
                size: 72,
                color: allCorrect
                    ? AppColors.secondary
                    : AppColors.primaryContainer,
              ),
              const SizedBox(height: 24),
              Text(
                allCorrect ? "Perfect!" : "$phaseLabel Complete",
                style: GoogleFonts.manrope(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "You got ${eval.correctCount} out of ${eval.totalAnswered} correct",
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 32),

              // Score circle
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: allCorrect
                      ? AppColors.primary.withAlpha(20)
                      : AppColors.surfaceContainerLow,
                  border: Border.all(
                    color: allCorrect
                        ? AppColors.primary
                        : AppColors.surfaceContainerHigh,
                    width: 4,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  "$scorePercent%",
                  style: GoogleFonts.manrope(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    color: allCorrect
                        ? AppColors.primary
                        : AppColors.onSurface,
                  ),
                ),
              ),

              const Spacer(),

              // Retry button if there are wrong answers
              if (!allCorrect) ...[
                GestureDetector(
                  onTap: () {
                    final allWords =
                        context.read<QuranDataProvider>().words;
                    eval.startRetryRound(allWords);
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      gradient: AppColors.luminousGradient,
                      borderRadius: BorderRadius.circular(100),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withAlpha(76),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        "Retry ${eval.retryWords.length} Missed Words",
                        style: GoogleFonts.manrope(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Done / Continue button
              GestureDetector(
                onTap: () {
                  final phase = eval.phase;
                  final progressProvider =
                      context.read<ProgressProvider>();

                  if (phase == EvaluationPhase.endOfSession) {
                    // Mark ALL correctly answered words across all rounds as learned
                    for (final word in eval.allCorrectWords) {
                      progressProvider.reviewWord(word.rank, 3);
                    }

                    // Check for milestone checkpoint (every 25 words)
                    final wordsLearned = progressProvider.wordsLearned;
                    if (wordsLearned > 0 && wordsLearned % 25 == 0) {
                      final dataProvider =
                          context.read<QuranDataProvider>();
                      final allWords = dataProvider.words;
                      final learnedWords = allWords
                          .where((w) => progressProvider.wordProgress
                              .containsKey(w.rank))
                          .toList()
                        ..shuffle();
                      final sample = learnedWords.take(15).toList();
                      eval.startMilestoneEval(sample, allWords);
                      return;
                    }
                  }

                  // For milestone: downgrade failed words
                  if (phase == EvaluationPhase.milestone) {
                    for (final word in eval.retryWords) {
                      progressProvider.reviewWord(word.rank, 0);
                    }
                  }

                  // Queue any remaining failed words for the next session
                  if (eval.retryWords.isNotEmpty) {
                    context
                        .read<FlashcardProvider>()
                        .addFailedWords(eval.retryWords);
                  }

                  eval.finish();
                  context.read<NavigationProvider>().switchTo(
                      phase == EvaluationPhase.preSession ? 1 : 0);
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    color: allCorrect
                        ? null
                        : AppColors.surfaceContainerHigh,
                    gradient: allCorrect ? AppColors.luminousGradient : null,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Center(
                    child: Text(
                      allCorrect ? "Continue" : "Skip & Continue",
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: allCorrect
                            ? Colors.white
                            : AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }
}
