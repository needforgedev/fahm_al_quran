import 'package:fahm_al_quran/providers/evaluation_provider.dart';
import 'package:fahm_al_quran/providers/flashcard_provider.dart';
import 'package:fahm_al_quran/providers/navigation_provider.dart';
import 'package:fahm_al_quran/providers/progress_provider.dart';
import 'package:fahm_al_quran/providers/quran_data_provider.dart';
import 'package:fahm_al_quran/screens/evaluation_screen.dart';
import 'package:fahm_al_quran/screens/flashcard_front_screen.dart';
import 'package:fahm_al_quran/screens/home_screen.dart';
import 'package:fahm_al_quran/screens/progress_overview_screen.dart';
import 'package:fahm_al_quran/screens/revisit_screen.dart';
import 'package:fahm_al_quran/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (_) => QuranDataProvider()..loadData()),
        ChangeNotifierProvider(
            create: (_) => ProgressProvider()..loadProgress()),
        ChangeNotifierProvider(create: (_) => FlashcardProvider()),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProvider(create: (_) => EvaluationProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Understanding \n the Quran',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.surface,
      ),
      home: const MainLayout(),
    );
  }
}

class MainLayout extends StatelessWidget {
  const MainLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final navProvider = context.watch<NavigationProvider>();
    final evalProvider = context.watch<EvaluationProvider>();
    final currentIndex = navProvider.currentIndex;

    // Show evaluation screen as overlay when active
    if (evalProvider.phase != EvaluationPhase.inactive) {
      return const EvaluationScreen();
    }

    final screens = const [
      HomeScreen(),
      FlashcardFrontScreen(),
      RevisitScreen(),
      ProgressOverviewScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: screens,
      ),
      extendBody: true,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(230),
          boxShadow: [
            BoxShadow(
              color: AppColors.onSurface.withAlpha(12),
              blurRadius: 32,
              offset: const Offset(0, -12),
            ),
          ],
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(40)),
        ),
        child: SafeArea(
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(context, 0, Icons.home, "HOME", currentIndex),
                _buildNavItem(
                    context, 1, Icons.style, "CARDS", currentIndex),
                _buildNavItem(
                    context, 2, Icons.replay, "REVISIT", currentIndex),
                _buildNavItem(
                    context, 3, Icons.analytics, "STATS", currentIndex),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, int index, IconData icon,
      String label, int currentIndex) {
    final isSelected = currentIndex == index;
    final color = isSelected ? AppColors.primaryContainer : Colors.grey;

    return GestureDetector(
      onTap: () {
        context.read<NavigationProvider>().switchTo(index);
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        transform: isSelected
            ? Matrix4.translationValues(0, -8, 0)
            : Matrix4.identity(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding:
                  isSelected ? const EdgeInsets.all(12) : EdgeInsets.zero,
              decoration: isSelected
                  ? BoxDecoration(
                      color: AppColors.primaryContainer,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryContainer.withAlpha(50),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    )
                  : null,
              child: Icon(
                icon,
                color: isSelected ? Colors.white : Colors.grey.shade400,
                size: isSelected ? 24 : 28,
              ),
            ),
            if (!isSelected) const SizedBox(height: 4),
            if (!isSelected)
              Text(
                label,
                style: GoogleFonts.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                  color: color,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
