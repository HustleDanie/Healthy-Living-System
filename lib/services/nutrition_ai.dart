import 'dart:math';

class NutritionAI {
  static Future<Map<String, dynamic>> analyze(String imagePath) async {
    // Simulate AI processing delay
    await Future.delayed(const Duration(seconds: 2));
    
    // Generate dummy food data based on image path or random
    final random = Random();
    final foodTemplates = [
      {
        'name': 'Rice & Chicken',
        'kcal': 620,
        'protein': 35,
        'carbs': 70,
        'fat': 18,
      },
      {
        'name': 'Pasta with Meatballs',
        'kcal': 750,
        'protein': 28,
        'carbs': 85,
        'fat': 22,
      },
      {
        'name': 'Salad with Dressing',
        'kcal': 320,
        'protein': 15,
        'carbs': 25,
        'fat': 18,
      },
      {
        'name': 'Burger & Fries',
        'kcal': 850,
        'protein': 32,
        'carbs': 75,
        'fat': 35,
      },
      {
        'name': 'Grilled Fish & Vegetables',
        'kcal': 480,
        'protein': 42,
        'carbs': 20,
        'fat': 18,
      },
      {
        'name': 'Pizza Slice',
        'kcal': 680,
        'protein': 25,
        'carbs': 80,
        'fat': 28,
      },
      {
        'name': 'Smoothie Bowl',
        'kcal': 420,
        'protein': 18,
        'carbs': 65,
        'fat': 12,
      },
      {
        'name': 'Sandwich & Chips',
        'kcal': 580,
        'protein': 22,
        'carbs': 55,
        'fat': 25,
      },
    ];
    
    // Pick a random food template
    final selectedFood = foodTemplates[random.nextInt(foodTemplates.length)];
    
    // Add some variation to make it more realistic
    final variation = 0.8 + (random.nextDouble() * 0.4); // 80% to 120% of base values
    
    final kcal = ((selectedFood['kcal'] as int) * variation).round();
    final protein = ((selectedFood['protein'] as int) * variation).round();
    final carbs = ((selectedFood['carbs'] as int) * variation).round();
    final fat = ((selectedFood['fat'] as int) * variation).round();
    
    // Determine verdict based on simple rules
    String verdict;
    String reason;
    List<String> tips;
    
    if (kcal > 700 || fat > 25) {
      verdict = 'AVOID';
      reason = 'High calories or fat content';
      tips = [
        'Consider a smaller portion',
        'Choose leaner protein options',
        'Add more vegetables to balance',
      ];
    } else if (carbs > 65) {
      verdict = 'MODERATE';
      reason = 'High carbohydrate content';
      tips = [
        'Good for energy, but watch portion size',
        'Pair with protein for better balance',
        'Consider timing around workouts',
      ];
    } else {
      verdict = 'EAT';
      reason = 'Well-balanced meal';
      tips = [
        'Great nutritional balance',
        'Good protein and moderate carbs',
        'Keep up the healthy choices!',
      ];
    }
    
    return {
      'name': selectedFood['name'],
      'kcal': kcal,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'verdict': verdict,
      'reason': reason,
      'tips': tips,
    };
  }
}
