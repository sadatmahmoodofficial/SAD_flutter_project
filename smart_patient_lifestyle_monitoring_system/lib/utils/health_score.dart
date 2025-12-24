class HealthScore {
  static String getInsight({
    required double sleep,
    required double water,
    required int stress,
  }) {
    // High Risk Logic
    if (sleep < 6 && water < 2) return "High Risk: Dehydration and Sleep Deprivation.";
    if (stress >= 4) return "Warning: High Stress Levels detected.";
    
    // THE CHANGE: Ensure 3L of water triggers this status
    if (sleep >= 7 && water >= 2.5 && stress <= 2) {
      return "Excellent: Your lifestyle is well-balanced!";
    }
    
    // Fallback status
    return "Stable: Maintain consistency in your daily habits.";
  }
}