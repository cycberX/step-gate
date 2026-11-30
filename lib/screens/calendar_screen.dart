import 'package:flutter/material.dart';
import '../models/step_gate_models.dart';
import '../theme/app_theme.dart';

class CalendarScreen extends StatelessWidget {
  final int todaySteps;
  final int stepGoal;
  final int selectedDayIndex;
  final ValueChanged<int> onSelectDay;

  const CalendarScreen({
    super.key,
    required this.todaySteps,
    required this.stepGoal,
    required this.selectedDayIndex,
    required this.onSelectDay,
  });

  @override
  Widget build(BuildContext context) {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final dates = ['24', '25', '26', '27', '28', '29', '30'];
    final counts = [11400, todaySteps, 10200, 7400, 12850, 9600, 11100];

    final activeSteps = counts[selectedDayIndex];
    final activeKcal = (activeSteps * 0.045).round();
    final activeUnlocked = activeSteps >= stepGoal;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 112),
        children: [
          const Text(
            'Calendar',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
              height: 1.2,
              color: StepGateColors.pureBlack,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Select any day to inspect step volume, calories, and unlock status.',
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: StepGateColors.mutedInk,
            ),
          ),
          const SizedBox(height: 24),

          // Horizontal Day Picker
          SizedBox(
            height: 82,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 7,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final selected = i == selectedDayIndex;
                return GestureDetector(
                  onTap: () => onSelectDay(i),
                  child: Container(
                    width: 64,
                    decoration: BoxDecoration(
                      color: selected
                          ? StepGateColors.pureBlack
                          : StepGateColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: selected
                            ? StepGateColors.pureBlack
                            : StepGateColors.hairline,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          days[i],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? StepGateColors.pureWhite.withOpacity(0.75)
                                : StepGateColors.mutedInk,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          dates[i],
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: selected
                                ? StepGateColors.pureWhite
                                : StepGateColors.pureBlack,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // Selected Day Feature Card
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: StepGateColors.blueSoft,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: StepGateColors.blueBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${days[selectedDayIndex].toUpperCase()}  •  ${dates[selectedDayIndex]} NOV',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: StepGateColors.bluePrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${formatSpaciousNumber(activeSteps)} steps',
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    height: 1.2,
                    color: StepGateColors.pureBlack,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$activeKcal kcal  •  ${activeUnlocked ? "Apps Unlocked" : "Apps Locked"}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                    color: StepGateColors.mutedInk,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Weekly Log Rows
          ...List.generate(7, (i) {
            final c = counts[i];
            final unlocked = c >= stepGoal;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                color: StepGateColors.pureWhite,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: StepGateColors.hairline),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${days[i]} (${dates[i]})',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: StepGateColors.pureBlack,
                    ),
                  ),
                  Text(
                    '${formatSpaciousNumber(c)} steps',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: StepGateColors.mutedInk,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: unlocked
                          ? StepGateColors.blueSoft
                          : StepGateColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      unlocked ? 'Unlocked' : 'Locked',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: unlocked
                            ? StepGateColors.bluePrimary
                            : StepGateColors.mutedInk,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}