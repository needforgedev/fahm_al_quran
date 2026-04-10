import 'dart:math';
import 'package:fahm_al_quran/models/quran_word.dart';
import 'package:fahm_al_quran/providers/evaluation_provider.dart';
import 'package:fahm_al_quran/providers/flashcard_provider.dart';
import 'package:fahm_al_quran/providers/navigation_provider.dart';
import 'package:fahm_al_quran/providers/progress_provider.dart';
import 'package:fahm_al_quran/providers/quran_data_provider.dart';
import 'package:fahm_al_quran/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class FlashcardFrontScreen extends StatefulWidget {
  const FlashcardFrontScreen({super.key});

  @override
  State<FlashcardFrontScreen> createState() => _FlashcardFrontScreenState();
}

class _FlashcardFrontScreenState extends State<FlashcardFrontScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isFront = true;
  bool _verse1Expanded = false;
  bool _verse2Expanded = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _flipCard() {
    if (_isFront) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
    _isFront = !_isFront;
  }

  void _resetToFront() {
    if (!_isFront) {
      _controller.reverse();
      _isFront = true;
    }
    _verse1Expanded = false;
    _verse2Expanded = false;
  }

  void _handleReview(BuildContext context, int quality) {
    final fp = context.read<FlashcardProvider>();
    final word = fp.currentWord;
    if (word == null) return;

    // Don't mark as learned yet — evaluation quiz will determine that
    if (fp.currentIndex < fp.deckSize - 1) {
      _resetToFront();
      fp.nextCard();
    } else {
      // Session complete — start evaluation quiz
      final sessionWords = List.from(fp.deck);
      final allWords = context.read<QuranDataProvider>().words;
      _resetToFront();
      fp.reset();
      context.read<EvaluationProvider>().startEndOfSessionEval(
          sessionWords.cast(), allWords);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fp = context.watch<FlashcardProvider>();
    final word = fp.currentWord;

    if (word == null || fp.isSessionComplete) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(48.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.style, size: 64, color: AppColors.primaryContainer),
                const SizedBox(height: 24),
                Text(
                  "No cards to review",
                  style: GoogleFonts.manrope(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Start a session from the Home tab to begin learning.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 32),
                GestureDetector(
                  onTap: () {
                    final dataProvider = context.read<QuranDataProvider>();
                    final progressProvider = context.read<ProgressProvider>();

                    // Check for pre-session review words
                    final dueRanks = progressProvider.getDueWordRanks();
                    if (dueRanks.isNotEmpty) {
                      final dueWords = dataProvider.words
                          .where((w) => dueRanks.contains(w.rank))
                          .take(5)
                          .toList();
                      if (dueWords.isNotEmpty) {
                        context.read<EvaluationProvider>().startPreSessionReview(
                            dueWords, dataProvider.words);
                        // After pre-session finishes, the session will start
                        // (handled by EvaluationScreen's continue button)
                        fp.startSession(dataProvider.words, progressProvider.wordProgress);
                        return;
                      }
                    }

                    fp.startSession(dataProvider.words, progressProvider.wordProgress);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    decoration: BoxDecoration(
                      gradient: AppColors.luminousGradient,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      "Start Session",
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 16,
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

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.primaryContainer),
          onPressed: () {
            _resetToFront();
            fp.reset();
            context.read<NavigationProvider>().switchTo(0);
          },
        ),
        title: Text(
          "CARD ${fp.currentIndex + 1} OF ${fp.deckSize}",
          style: GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 2.0,
            color: Colors.grey,
          ),
        ),
        centerTitle: true,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: Icon(Icons.settings, color: AppColors.primaryContainer),
          ),
        ],
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            final angle = _animation.value * pi;
            final isUnder = angle > pi / 2;

            if (isUnder) {
              // Back face — full screen scrollable page with anchored button
              return Transform(
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(angle),
                alignment: Alignment.center,
                child: Transform(
                  transform: Matrix4.identity()..rotateY(pi),
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      // Progress Bar
                      _buildProgressBar(fp),
                      // Scrollable content
                      Expanded(child: _buildBackFace()),
                      // Anchored Next Word button just above navbar
                      Opacity(
                        opacity: ((_animation.value - 0.5) * 2).clamp(0.0, 1.0),
                        child: _buildBackActions(),
                      ),
                    ],
                  ),
                ),
              );
            }

            // Front face — card layout
            return Transform(
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(angle),
              alignment: Alignment.center,
              child: Column(
                children: [
                  _buildProgressBar(fp),
                  Expanded(child: _buildFrontFace()),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildProgressBar(FlashcardProvider fp) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Container(
        height: 6,
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(100),
        ),
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: fp.sessionProgress.clamp(0.0, 1.0),
          child: Container(
            decoration: BoxDecoration(
              gradient: AppColors.luminousGradient,
              borderRadius: BorderRadius.circular(100),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withAlpha(76),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============== FRONT FACE ==============
  Widget _buildFrontFace() {
    final word = context.read<FlashcardProvider>().currentWord!;
    return GestureDetector(
      onTap: _flipCard,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(12),
              blurRadius: 32,
              offset: const Offset(0, 12),
            ),
          ],
          border: Border.all(color: Colors.grey.withAlpha(20)),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 32,
              right: 32,
              child: Text(
                word.grammaticalCategory.toUpperCase(),
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2.0,
                  color: AppColors.tertiary.withAlpha(100),
                ),
              ),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    word.arabic,
                    style: TextStyle(fontFamily: 'AlQuranIndoPak',
                      fontSize: 128,
                      color: AppColors.onSurface,
                      height: 1,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    word.transliteration,
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.0,
                    ),
                  ),
                  Text(
                    word.meaning,
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      color: AppColors.onSurface,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 48,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  const Icon(Icons.touch_app, color: AppColors.primaryContainer),
                  const SizedBox(height: 12),
                  Text(
                    "TAP TO FLIP",
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2.0,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  // ============== BACK FACE ==============
  Widget _buildBackFace() {
    final word = context.read<FlashcardProvider>().currentWord!;
    final rootLetters = word.rootLettersList;
    return GestureDetector(
      onTap: _flipCard,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Word Header
            Text(
              word.arabic,
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'AlQuranIndoPak',
                fontSize: 72,
                color: AppColors.primary,
                height: 1.1,
              ),
            ),
            Text(
              word.transliteration.toUpperCase(),
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 32),

            // Primary Meaning
            Text(
              word.meaning,
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.secondaryContainer.withAlpha(50),
                  border: Border.all(color: AppColors.secondary.withAlpha(50)),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.analytics, size: 16, color: AppColors.secondary),
                    const SizedBox(width: 8),
                    Text(
                      "Appears ${word.frequency} times in Quran",
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Grammar Details
            _buildSectionHeader("GRAMMAR & MORPHOLOGY", Icons.school),
            const SizedBox(height: 16),
            _buildGrammarGrid(word),
            const SizedBox(height: 16),

            // Grammatical Notes
            if (word.grammaticalNotes.isNotEmpty &&
                word.grammaticalNotes != 'n/a')
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "GRAMMATICAL NOTES",
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                        color: AppColors.onSurfaceVariant.withAlpha(150),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      word.grammaticalNotes,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: AppColors.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            if (word.grammaticalNotes.isNotEmpty &&
                word.grammaticalNotes != 'n/a')
              const SizedBox(height: 16),

            // Common Arabic Usage
            if (word.commonArabicUsage.isNotEmpty &&
                word.commonArabicUsage != 'n/a')
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer.withAlpha(15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: AppColors.primary.withAlpha(30)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.translate,
                            size: 18, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Text(
                          "Common Usage",
                          style: GoogleFonts.manrope(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      word.commonArabicUsage,
                      style: TextStyle(fontFamily: 'AlQuranIndoPak',
                        fontSize: 18,
                        color: AppColors.onSurface,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            if (word.commonArabicUsage.isNotEmpty &&
                word.commonArabicUsage != 'n/a')
              const SizedBox(height: 32),

            // Verse 1 — Collapsible
            if (word.verse1.arabic.isNotEmpty)
              _buildCollapsibleVerse(
                verse: word.verse1,
                label: "VERSE 1",
                isExpanded: _verse1Expanded,
                onToggle: () =>
                    setState(() => _verse1Expanded = !_verse1Expanded),
              ),
            if (word.verse1.arabic.isNotEmpty) const SizedBox(height: 16),

            // Verse 2 — Collapsible
            if (word.verse2.arabic.isNotEmpty)
              _buildCollapsibleVerse(
                verse: word.verse2,
                label: "VERSE 2",
                isExpanded: _verse2Expanded,
                onToggle: () =>
                    setState(() => _verse2Expanded = !_verse2Expanded),
              ),
            if (word.verse2.arabic.isNotEmpty) const SizedBox(height: 32),

            // Root Tree
            if (rootLetters.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.tertiaryContainer.withAlpha(20),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      "ETYMOLOGY: ROOT LETTERS",
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        color: AppColors.tertiary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: rootLetters
                          .map((letter) => Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                child: _buildRootLetter(letter),
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.tertiary),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            color: AppColors.tertiary,
          ),
        ),
      ],
    );
  }

  Widget _buildGrammarGrid(QuranWord word) {
    final items = <MapEntry<String, String>>[
      MapEntry("Part of Speech", word.partOfSpeechDetail),
      if (word.gender != 'n/a') MapEntry("Gender", word.gender),
      if (word.number != 'n/a') MapEntry("Number", word.number),
      if (word.person != 'n/a') MapEntry("Person", word.person),
      MapEntry("Form", word.morphologicalForm),
      if (word.rhetoricalDevice != 'none' &&
          word.rhetoricalDevice != 'n/a')
        MapEntry("Rhetorical Device", word.rhetoricalDevice),
      if (word.thematicTags.isNotEmpty &&
          word.thematicTags != 'general')
        MapEntry("Themes", word.thematicTags),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((e) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(12),
            border:
                Border.all(color: AppColors.surfaceVariant.withAlpha(50)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                e.key.toUpperCase(),
                style: GoogleFonts.inter(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                  color: AppColors.onSurfaceVariant.withAlpha(150),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                e.value,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCollapsibleVerse({
    required VerseExample verse,
    required String label,
    required bool isExpanded,
    required VoidCallback onToggle,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Header — always visible, tappable
          GestureDetector(
            onTap: onToggle,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const Icon(Icons.auto_stories,
                      size: 18, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "$label · ${verse.ref}",
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Icons.expand_more,
                        color: AppColors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
          // Collapsible content
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Column(
                children: [
                  Text(
                    verse.arabic,
                    textAlign: TextAlign.right,
                    style: TextStyle(fontFamily: 'AlQuranIndoPak',
                      fontSize: 26,
                      color: AppColors.onSurface,
                      height: 1.8,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '"${verse.english}"',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontStyle: FontStyle.italic,
                      color: AppColors.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                  if (verse.tafsir.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.tertiaryContainer.withAlpha(20),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.menu_book,
                                  color: AppColors.tertiaryContainer,
                                  size: 18),
                              const SizedBox(width: 8),
                              Text(
                                "Scholar Insights",
                                style: GoogleFonts.manrope(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.tertiary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            verse.tafsir,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: AppColors.onSurfaceVariant,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }

  Widget _buildRootLetter(String letter) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.tertiaryContainer.withAlpha(100)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 4,
          )
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: TextStyle(fontFamily: 'AlQuranIndoPak',
          fontSize: 24,
          color: AppColors.tertiary,
        ),
      ),
    );
  }

  Widget _buildBackActions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 8.0),
      child: GestureDetector(
        onTap: () => _handleReview(context, 3),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 20),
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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Next Word",
                style: GoogleFonts.manrope(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.arrow_forward, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
