import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/step_gate_models.dart';
import '../theme/app_theme.dart';

class HomeDashboardScreen extends StatelessWidget {
  final int steps;
  final int stepGoal;
  final int calories;
  final double distanceKm;
  final int waterGlasses;
  final int activeMinutes;
  final int weightKg;
  final int selectedDayIndex;
  final List<GatedApp> apps;
  final ValueChanged<int> onSelectDay;
  final ValueChanged<int> onAddSteps;
  final VoidCallback onAddWater;
  final VoidCallback onJumpToApps;

  const HomeDashboardScreen({
    super.key,
    required this.steps,
    required this.stepGoal,
    required this.calories,
    required this.distanceKm,
    required this.waterGlasses,
    required this.activeMinutes,
    required this.weightKg,
    required this.selectedDayIndex,
    required this.apps,
    required this.onSelectDay,
    required this.onAddSteps,
    required this.onAddWater,
    required this.onJumpToApps,
  });

  static const _dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const _dayNumbers = ['24', '25', '26', '27', '28', '29', '30'];

  TextStyle _playfair({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w700,
    double letterSpacing = 0.2,
    double height = 1.2,
    Color color = StepGateColors.pureWhite,
  }) {
    return GoogleFonts.playfairDisplay(
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      height: height,
      color: color,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isUnlocked = steps >= stepGoal;
    final remaining = (stepGoal - steps).clamp(0, stepGoal);
    final progress = (steps / stepGoal).clamp(0.0, 1.0);
    final unlockedAppCount = apps
        .where((app) => !app.isGateEnabled || steps >= app.requiredSteps)
        .length;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 116),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Half-screen Blue Top Section
          Container(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 34),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  StepGateColors.bluePrimary,
                  StepGateColors.blueDeep,
                  StepGateColors.pureBlack,
                ],
                stops: [0.0, 0.78, 1.0],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: StepGateColors.pureWhite.withOpacity(0.16),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.directions_walk_rounded,
                          color: StepGateColors.pureWhite,
                          size: 20,
                        ),
                      ),
                      Text(
                        'Home',
                        style: _playfair(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      GestureDetector(
                        onTap: onJumpToApps,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: StepGateColors.pureWhite.withOpacity(0.16),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isUnlocked
                                ? Icons.lock_open_rounded
                                : Icons.lock_rounded,
                            color: StepGateColors.pureWhite,
                            size: 19,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Week strip
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(7, (i) {
                      final active = i == selectedDayIndex;
                      return GestureDetector(
                        onTap: () => onSelectDay(i),
                        child: Container(
                          width: 42,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: active
                                ? StepGateColors.pureWhite
                                : StepGateColors.pureWhite.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            children: [
                              Text(
                                _dayLetters[i],
                                style: _playfair(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: active
                                      ? StepGateColors.bluePrimary
                                      : StepGateColors.pureWhite
                                          .withOpacity(0.8),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _dayNumbers[i],
                                style: _playfair(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: active
                                      ? StepGateColors.pureBlack
                                      : StepGateColors.pureWhite,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 18),

                  // Step count with generous outer margin and inner padding
                  Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 28,
                    ),
                    decoration: BoxDecoration(
                      color: StepGateColors.pureBlack.withOpacity(0.32),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: StepGateColors.pureWhite.withOpacity(0.22),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => onAddSteps(-1000),
                          icon: const Icon(
                            Icons.chevron_left_rounded,
                            color: StepGateColors.pureWhite,
                            size: 28,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                'STEPS COUNT',
                                style: _playfair(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.4,
                                  color: StepGateColors.pureWhite
                                      .withOpacity(0.82),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                formatSpaciousNumber(steps),
                                textAlign: TextAlign.center,
                                style: _playfair(
                                  fontSize: 52,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                remaining == 0
                                    ? 'Goal reached  •  ${formatSpaciousNumber(stepGoal)} steps'
                                    : '${formatSpaciousNumber(remaining)} steps left to ${formatSpaciousNumber(stepGoal)} goal',
                                textAlign: TextAlign.center,
                                style: _playfair(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  height: 1.4,
                                  color: StepGateColors.pureWhite
                                      .withOpacity(0.9),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => onAddSteps(1000),
                          icon: const Icon(
                            Icons.chevron_right_rounded,
                            color: StepGateColors.pureWhite,
                            size: 28,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // App Lock / Unlock Status Pill
                  GestureDetector(
                    onTap: onJumpToApps,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: StepGateColors.pureBlack,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: isUnlocked
                              ? StepGateColors.blueBorder
                              : StepGateColors.hairline,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isUnlocked
                                ? Icons.lock_open_rounded
                                : Icons.lock_rounded,
                            size: 16,
                            color: isUnlocked
                                ? StepGateColors.blueBorder
                                : StepGateColors.pureWhite,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            isUnlocked
                                ? 'APPS UNLOCKED  •  $unlockedAppCount/${apps.length} OPEN'
                                : 'APPS LOCKED  •  $unlockedAppCount/${apps.length} UNLOCKED',
                            style: _playfair(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: StepGateColors.hairline,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        StepGateColors.blueBorder,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Lower Dark Section: Calories & Body Counts
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Calories & Body Counts',
                  style: _playfair(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 18),

                Row(
                  children: [
                    Expanded(
                      child: _DarkMetricCard(
                        label: 'CALORIES',
                        value: formatSpaciousNumber(calories),
                        unit: 'kcal burned',
                        accentBlue: true,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _DarkMetricCard(
                        label: 'DISTANCE',
                        value: distanceKm.toStringAsFixed(1),
                        unit: 'km walked',
                        accentBlue: false,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: StepGateColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: StepGateColors.hairline),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'BODY & HYDRATION',
                            style: _playfair(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.9,
                              color: StepGateColors.blueBorder,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$waterGlasses glasses (${waterGlasses * 250} ml)  •  $weightKg kg',
                            style: _playfair(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$activeMinutes active minutes today',
                            style: _playfair(
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                              color: StepGateColors.mutedInk,
                            ),
                          ),
                        ],
                      ),
                      OutlinedButton(
                        onPressed: onAddWater,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: StepGateColors.pureWhite,
                          side: const BorderSide(
                            color: StepGateColors.blueBorder,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          '+1 Glass',
                          style: _playfair(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () => onAddSteps(2500),
                        style: FilledButton.styleFrom(
                          backgroundColor: StepGateColors.bluePrimary,
                          foregroundColor: StepGateColors.pureWhite,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          '+2,500 Steps',
                          style: _playfair(fontSize: 14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => onAddSteps(-2000),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: StepGateColors.pureWhite,
                          side: const BorderSide(color: StepGateColors.hairline),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          '-2,000 Steps',
                          style: _playfair(fontSize: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DarkMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final bool accentBlue;

  const _DarkMetricCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.accentBlue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: accentBlue
            ? StepGateColors.blueSoft
            : StepGateColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: accentBlue
              ? StepGateColors.blueBorder.withOpacity(0.55)
              : StepGateColors.hairline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.playfairDisplay(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.9,
              color: accentBlue
                  ? StepGateColors.blueBorder
                  : StepGateColors.mutedInk,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.playfairDisplay(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              height: 1.15,
              color: StepGateColors.pureWhite,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            unit,
            style: GoogleFonts.playfairDisplay(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: StepGateColors.mutedInk,
            ),
          ),
        ],
      ),
    );
  }
}