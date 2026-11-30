import 'package:flutter/material.dart';
import '../models/step_gate_models.dart';
import '../theme/app_theme.dart';

class AppsGateScreen extends StatelessWidget {
  final int currentSteps;
  final List<GatedApp> apps;
  final void Function(int index, bool enabled) onToggleApp;
  final VoidCallback onSimulateWalk;

  const AppsGateScreen({
    super.key,
    required this.currentSteps,
    required this.apps,
    required this.onToggleApp,
    required this.onSimulateWalk,
  });

  @override
  Widget build(BuildContext context) {
    final unlockedCount = apps
        .where((a) => !a.isGateEnabled || currentSteps >= a.requiredSteps)
        .length;
    final lockedCount = apps.length - unlockedCount;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 112),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Apps',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                  color: StepGateColors.pureBlack,
                ),
              ),
              FilledButton(
                onPressed: onSimulateWalk,
                style: FilledButton.styleFrom(
                  backgroundColor: StepGateColors.bluePrimary,
                  foregroundColor: StepGateColors.pureWhite,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  '+2,000 Steps',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Current progress: ${formatSpaciousNumber(currentSteps)} steps',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              height: 1.45,
              color: StepGateColors.mutedInk,
            ),
          ),
          const SizedBox(height: 22),

          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: StepGateColors.blueSoft,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: StepGateColors.blueBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'UNLOCKED',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: StepGateColors.bluePrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$unlockedCount',
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: StepGateColors.bluePrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: StepGateColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: StepGateColors.hairline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'LOCKED',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: StepGateColors.mutedInk,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$lockedCount',
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: StepGateColors.pureBlack,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          ...List.generate(apps.length, (index) {
            final app = apps[index];
            final unlocked =
                !app.isGateEnabled || currentSteps >= app.requiredSteps;
            final needed =
                (app.requiredSteps - currentSteps).clamp(0, app.requiredSteps);

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: StepGateColors.pureWhite,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: StepGateColors.hairline),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: unlocked
                          ? StepGateColors.blueSoft
                          : StepGateColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      unlocked
                          ? Icons.lock_open_rounded
                          : Icons.lock_rounded,
                      color: unlocked
                          ? StepGateColors.bluePrimary
                          : StepGateColors.pureBlack,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          app.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: StepGateColors.pureBlack,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          unlocked
                              ? 'Unlocked  •  ${formatSpaciousNumber(app.requiredSteps)} step goal'
                              : 'Locked  •  ${formatSpaciousNumber(needed)} steps remaining',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                            color: unlocked
                                ? StepGateColors.bluePrimary
                                : StepGateColors.mutedInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: app.isGateEnabled,
                    activeColor: StepGateColors.bluePrimary,
                    onChanged: (val) => onToggleApp(index, val),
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