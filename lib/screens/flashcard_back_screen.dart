import 'package:fahm_al_quran/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FlashcardBackScreen extends StatelessWidget {
  const FlashcardBackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text(
          "Flashcard Back",
          style: GoogleFonts.manrope(fontWeight: FontWeight.bold, color: AppColors.onSurface),
        ),
        backgroundColor: AppColors.surface,
      ),
      body: Center(
        child: Text(
          "Flashcard Back Content",
          style: GoogleFonts.inter(color: AppColors.onSurface),
        ),
      ),
    );
  }
}
