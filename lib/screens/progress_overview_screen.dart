import 'package:fahm_al_quran/providers/progress_provider.dart';
import 'package:fahm_al_quran/providers/quran_data_provider.dart';
import 'package:fahm_al_quran/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class ProgressOverviewScreen extends StatelessWidget {
  const ProgressOverviewScreen({super.key});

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

    final totalWords = dataProvider.totalWords;
    final wordsLearned = progressProvider.wordsLearned;
    final wordsRemaining = totalWords - wordsLearned;
    final streak = progressProvider.dailyStreak;
    final accuracy = progressProvider.avgAccuracy;
    final accuracyStr = accuracy > 0 ? '${(accuracy * 100).toInt()}%' : '--';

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
            Text(
              "Your Learning Journey",
              style: GoogleFonts.manrope(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: AppColors.onSurface,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Consistent effort leads to deep understanding.",
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.onSurfaceVariant.withAlpha(180),
              ),
            ),
            const SizedBox(height: 48),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.3,
              children: [
                _buildStatCard(
                  icon: Icons.auto_stories,
                  iconColor: AppColors.primary,
                  value: "$wordsLearned",
                  label: "Words Learned",
                ),
                _buildStatCard(
                  icon: Icons.hourglass_empty,
                  iconColor: AppColors.secondary,
                  value: "$wordsRemaining",
                  label: "Words Remaining",
                ),
                _buildStatCard(
                  icon: Icons.local_fire_department,
                  iconColor: AppColors.error,
                  value: "$streak Days",
                  label: "Daily Streak",
                ),
                _buildStatCard(
                  icon: Icons.verified,
                  iconColor: AppColors.tertiary,
                  value: accuracyStr,
                  label: "Avg Accuracy",
                ),
              ],
            ),
            const SizedBox(height: 24),

            _buildMilestonesSection(wordsLearned),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.surfaceVariant.withAlpha(25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 28),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.manrope(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              color: AppColors.onSurfaceVariant.withAlpha(150),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildMilestonesSection(int wordsLearned) {
    // Level 1: 0-100, Level 2: 100-500, Level 3: 500-1100
    final l1Completed = wordsLearned >= 100;
    final l2Active = wordsLearned >= 100 && wordsLearned < 500;
    final l2Completed = wordsLearned >= 500;
    final l3Active = wordsLearned >= 500 && wordsLearned < 1100;
    final l3Locked = wordsLearned < 500;

    double? l1Progress;
    if (!l1Completed) {
      l1Progress = wordsLearned / 100;
    }
    double? l2Progress;
    if (l2Active) {
      l2Progress = (wordsLearned - 100) / 400;
    }
    double? l3Progress;
    if (l3Active) {
      l3Progress = (wordsLearned - 500) / 600;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.military_tech, color: AppColors.onSurface),
            const SizedBox(width: 8),
            Text(
              "Milestones",
              style: GoogleFonts.manrope(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _buildMilestoneRow(
          isActive: !l1Completed,
          isCompleted: l1Completed,
          level: "1",
          title: "Level 1: Foundation",
          subtitle: "Top 100 most frequent words",
          progress: l1Progress,
        ),
        _buildMilestoneRow(
          isActive: l2Active,
          isCompleted: l2Completed,
          level: "2",
          title: "Level 2: The Core",
          subtitle: "Mastering the top 500 words",
          progress: l2Progress,
          isLocked: !l1Completed,
        ),
        _buildMilestoneRow(
          isActive: l3Active,
          isCompleted: wordsLearned >= 1100,
          level: "3",
          title: "Level 3: Deep Mastery",
          subtitle: "Top 1100 academic words",
          isLocked: l3Locked,
          progress: l3Progress,
        ),
      ],
    );
  }

  Widget _buildMilestoneRow({
    required bool isActive,
    required bool isCompleted,
    required String level,
    required String title,
    required String subtitle,
    bool isLocked = false,
    double? progress,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted
                    ? AppColors.primary
                    : isActive
                        ? null
                        : AppColors.surfaceContainerHigh,
                gradient: isActive && !isCompleted ? AppColors.luminousGradient : null,
                border: isActive && !isCompleted
                    ? Border.all(color: AppColors.primaryContainer.withAlpha(50), width: 4)
                    : null,
                boxShadow: (isCompleted || isActive)
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withAlpha(50),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ]
                    : null,
              ),
              child: Center(
                child: isCompleted
                    ? const Icon(Icons.check, color: Colors.white, size: 20)
                    : isLocked
                        ? Icon(Icons.lock, color: AppColors.onSurfaceVariant.withAlpha(150), size: 20)
                        : Text(
                            level,
                            style: GoogleFonts.manrope(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
              ),
            ),
            if (!isLocked)
              Container(
                width: 2,
                height: 60,
                color: isCompleted ? AppColors.primaryContainer.withAlpha(75) : AppColors.surfaceContainerHigh,
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLocked ? 0 : 32.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isLocked ? AppColors.onSurface.withAlpha(100) : AppColors.onSurface,
                      ),
                    ),
                    if (progress != null)
                      Text(
                        "${(progress * 100).toInt()}%",
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: isLocked ? AppColors.onSurfaceVariant.withAlpha(100) : AppColors.onSurfaceVariant,
                  ),
                ),
                if (isCompleted) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      "COMPLETED",
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                        color: AppColors.onPrimaryContainer,
                      ),
                    ),
                  )
                ],
                if (progress != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    height: 12,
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
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            width: 8,
                            decoration: BoxDecoration(
                              color: AppColors.secondary,
                              borderRadius: BorderRadius.circular(100),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.secondary.withAlpha(128),
                                  blurRadius: 8,
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

}
