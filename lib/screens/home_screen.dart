import 'package:fahm_al_quran/models/quran_word.dart';
import 'package:fahm_al_quran/providers/progress_provider.dart';
import 'package:fahm_al_quran/providers/quran_data_provider.dart';
import 'package:fahm_al_quran/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dataProvider = context.watch<QuranDataProvider>();
    final progressProvider = context.watch<ProgressProvider>();

    if (dataProvider.isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.surface,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final wordsLearned = progressProvider.wordsLearned;
    final totalWords = dataProvider.totalWords;
    final mastery = progressProvider.masteryPercentage(totalWords);
    final wotd = dataProvider.wordOfTheDay;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: true,
        title: Text(
          "Understanding \n the Quran",
          style: GoogleFonts.manrope(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            fontStyle: FontStyle.italic,
            letterSpacing: -0.5,
            color: AppColors.primaryContainer,
          ),
          textAlign: TextAlign.center,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (wotd != null) _buildWordOfTheDayCard(wotd),
            const SizedBox(height: 48),
            _buildHeroProgressSection(wordsLearned, totalWords, mastery),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroProgressSection(int wordsLearned, int totalWords, double mastery) {
    final masteryPercent = (mastery * 100).toStringAsFixed(2);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.all(32),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "YOUR JOURNEY",
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                  color: AppColors.secondary,
                ),
              ),
              const SizedBox(height: 8),
              RichText(
                text: TextSpan(
                  style: GoogleFonts.manrope(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                  ),
                  children: [
                    const TextSpan(text: "You understand "),
                    TextSpan(
                      text: "$wordsLearned",
                      style: const TextStyle(color: AppColors.primary),
                    ),
                    TextSpan(text: " / $totalWords words"),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Mastery Progress",
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    "$masteryPercent%",
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: mastery.clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: AppColors.luminousGradient,
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                '"Consistency is the key to mastery. You\'re building a deeper connection with the divine text every day."',
                style: GoogleFonts.inter(
                  color: AppColors.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWordOfTheDayCard(QuranWord wotd) {
    final hasRoot = wotd.rootLettersList.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
           children: [
             const Icon(Icons.psychology, color: AppColors.secondary),
             const SizedBox(width: 8),
             Text(
               "Word of the Day",
               style: GoogleFonts.manrope(
                 fontSize: 20,
                 fontWeight: FontWeight.bold,
                 color: AppColors.onSurface,
               ),
             ),
           ],
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.surfaceVariant.withAlpha(30)),
          ),
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.tertiaryContainer.withAlpha(50),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  wotd.grammaticalCategory.toUpperCase(),
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: AppColors.tertiary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                wotd.arabic,
                style: TextStyle(fontFamily: 'AlQuranIndoPak',
                  fontSize: 64,
                  color: AppColors.onSurface,
                  height: 1.2,
                ),
              ),
              Text(
                "${wotd.transliteration} — ${wotd.meaning}",
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      "Used ${wotd.frequency} times",
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (hasRoot)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        "Root: ${wotd.rootLettersList.join('-')}",
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
