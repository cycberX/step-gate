class GatedApp {
  final String name;
  final String packageName;
  final int requiredSteps;
  bool isGateEnabled;

  GatedApp({
    required this.name,
    required this.packageName,
    required this.requiredSteps,
    this.isGateEnabled = true,
  });
}

String formatSpaciousNumber(int value) {
  final digits = value.toString();
  final out = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      out.write(',');
    }
    out.write(digits[i]);
  }
  return out.toString();
}