import 'package:flutter/material.dart';
import '../models/step_gate_models.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  final int stepGoal;
  final int weightKg;
  final int waterGlasses;
  final ValueChanged<int> onStepGoalChanged;
  final ValueChanged<int> onWeightChanged;
  final ValueChanged<int> onWaterChanged;

  const SettingsScreen({
    super.key,
    required this.stepGoal,
    required this.weightKg,
    required this.waterGlasses,
    required this.onStepGoalChanged,
    required this.onWeightChanged,
    required this.onWaterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 112),
        children: [
          const Text(
            'Settings',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
              color: StepGateColors.pureBlack,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Configure your daily unlock target and body baseline.',
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: StepGateColors.mutedInk,
            ),
          ),
          const SizedBox(height: 24),

          _ControlCard(
            title: 'Daily Step Unlock Target',
            badge: '${formatSpaciousNumber(stepGoal)} steps',
            value: stepGoal.toDouble(),
            min: 2000,
            max: 20000,
            divisions: 36,
            onChanged: (v) => onStepGoalChanged(v.round()),
          ),
          const SizedBox(height: 16),

          _ControlCard(
            title: 'Body Weight',
            badge: '$weightKg kg',
            value: weightKg.toDouble(),
            min: 40,
            max: 140,
            divisions: 100,
            onChanged: (v) => onWeightChanged(v.round()),
          ),
          const SizedBox(height: 16),

          _ControlCard(
            title: 'Hydration Count',
            badge: '$waterGlasses glasses',
            value: waterGlasses.toDouble(),
            min: 1,
            max: 16,
            divisions: 15,
            onChanged: (v) => onWaterChanged(v.round()),
          ),
        ],
      ),
    );
  }
}

class _ControlCard extends StatelessWidget {
  final String title;
  final String badge;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  const _ControlCard({
    required this.title,
    required this.badge,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: StepGateColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: StepGateColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: StepGateColors.pureBlack,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: StepGateColors.blueSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: StepGateColors.bluePrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            activeColor: StepGateColors.bluePrimary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}