import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';

class HealthScoreScreen extends StatefulWidget {
  const HealthScoreScreen({super.key});

  @override
  State<HealthScoreScreen> createState() => _HealthScoreScreenState();
}

class _HealthScoreScreenState extends State<HealthScoreScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Health Score'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined, color: Colors.black, size: 22),
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context, 
              '/home', 
              (route) => false,
            ),
          ),
        ],
      ),
      body: Consumer<AppState>(
        builder: (context, appState, child) {
          // Calculate real scores from AppState
          final healthScore = appState.calculateHealthScore();
          final nutritionScore = appState.calculateNutritionScore();
          final fitnessScore = appState.calculateFitnessScore();
          final sleepScore = appState.calculateSleepScore();
          final overallScore = healthScore.round();
          
          // Get status
          final status = appState.getHealthScoreStatus(healthScore);
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Health icon
                const Icon(
                  Icons.health_and_safety,
                  size: 80,
                  color: Colors.blue,
                ),
                
                const SizedBox(height: 24),
                
                // Big Score Ring
                _buildScoreRing(overallScore, status),
                
                const SizedBox(height: 24),
                
                // Pillar Breakdown
                _buildPillarBreakdown(appState, nutritionScore, fitnessScore, sleepScore),
                
                const SizedBox(height: 24),
                
                // What to Improve section
                _buildImprovementSection(appState, nutritionScore, fitnessScore, sleepScore),
                
                const SizedBox(height: 24),
                
                // Buttons
                _buildActionButtons(nutritionScore, fitnessScore, sleepScore),
                
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildScoreRing(int overallScore, String status) {
    return Column(
      children: [
        // Circular Progress Ring
        SizedBox(
          width: 200,
          height: 200,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Background circle
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.grey.shade300,
                    width: 12,
                  ),
                ),
              ),
              // Progress circle
              SizedBox(
                width: 200,
                height: 200,
                child: CircularProgressIndicator(
                  value: (overallScore / 100).clamp(0.0, 1.0),
                  strokeWidth: 12,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _getHealthScoreColor(overallScore.toDouble()),
                  ),
                ),
              ),
              // Score text
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    overallScore.toString(),
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const Text(
                    'Health Score',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Trend status
        Text(
          'Status: $status',
          style: const TextStyle(
            fontSize: 16,
            color: Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildPillarBreakdown(
    AppState appState,
    double nutritionScore,
    double fitnessScore,
    double sleepScore,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pillar Breakdown',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Grid of 3 Cards
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.2,
          children: [
            _buildPillarCard(
              title: 'Nutrition',
              subtitle: _getNutritionSubtitle(appState),
              score: nutritionScore.round(),
              color: Colors.orange,
            ),
            _buildPillarCard(
              title: 'Fitness',
              subtitle: _getFitnessSubtitle(appState),
              score: fitnessScore.round(),
              color: Colors.red,
            ),
            _buildPillarCard(
              title: 'Sleep',
              subtitle: _getSleepSubtitle(appState),
              score: sleepScore.round(),
              color: Colors.purple,
            ),
          ],
        ),
      ],
    );
  }
  
  String _getNutritionSubtitle(AppState appState) {
    final currentCalories = appState.caloriesToday;
    final targetCalories = appState.dailyCalories;
    if (targetCalories == 0) return 'No goal set';
    final percentage = targetCalories > 0 ? ((currentCalories / targetCalories) * 100).round() : 0;
    return 'Calories ${percentage}% of goal';
  }
  
  String _getFitnessSubtitle(AppState appState) {
    final workoutsDone = appState.workoutsDoneThisWeek;
    final targetWorkouts = appState.daysPerWeek;
    if (targetWorkouts == 0) return 'No plan set';
    return '$workoutsDone/$targetWorkouts workouts this week';
  }
  
  String _getSleepSubtitle(AppState appState) {
    final today = DateTime.now();
    final todayKey = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final todaySleep = appState.sleepByDate[todayKey] ?? 0.0;
    final targetSleep = appState.dailySleepRequirement;
    if (targetSleep == 0) return 'No goal set';
    return '${todaySleep.toStringAsFixed(1)}h / ${targetSleep.toStringAsFixed(1)}h goal';
  }

  Widget _buildPillarCard({
    required String title,
    required String subtitle,
    required int score,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 4,
              height: 20,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            const Spacer(),
            Text(
              score.toString(),
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImprovementSection(
    AppState appState,
    double nutritionScore,
    double fitnessScore,
    double sleepScore,
  ) {
    final improvements = _getImprovementSuggestions(appState, nutritionScore, fitnessScore, sleepScore);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'What to Improve',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...improvements.map((improvement) => _buildImprovementBullet(improvement)),
          ],
        ),
      ),
    );
  }
  
  List<String> _getImprovementSuggestions(
    AppState appState,
    double nutritionScore,
    double fitnessScore,
    double sleepScore,
  ) {
    final suggestions = <String>[];
    
    // Fitness suggestions
    if (fitnessScore < 70) {
      final workoutsDone = appState.workoutsDoneThisWeek;
      final targetWorkouts = appState.daysPerWeek;
      if (targetWorkouts > 0) {
        suggestions.add('Complete ${targetWorkouts - workoutsDone} more workout${targetWorkouts - workoutsDone > 1 ? 's' : ''} this week');
      } else {
        suggestions.add('Set up your fitness plan to start tracking workouts');
      }
    }
    
    // Sleep suggestions
    if (sleepScore < 70) {
      final today = DateTime.now();
      final todayKey = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      final todaySleep = appState.sleepByDate[todayKey] ?? 0.0;
      final targetSleep = appState.dailySleepRequirement;
      if (targetSleep > 0 && todaySleep < targetSleep) {
        final needed = targetSleep - todaySleep;
        suggestions.add('Aim for ${needed.toStringAsFixed(1)} more hours of sleep today');
      } else {
        suggestions.add('Log your sleep hours consistently to track progress');
      }
    }
    
    // Nutrition suggestions
    if (nutritionScore < 70) {
      final currentCalories = appState.caloriesToday;
      final targetCalories = appState.dailyCalories;
      if (targetCalories > 0) {
        if (currentCalories < targetCalories * 0.8) {
          final needed = (targetCalories - currentCalories).round();
          suggestions.add('Log ${needed} more calories to reach your daily goal');
        } else if (currentCalories > targetCalories * 1.2) {
          suggestions.add('Consider reducing calorie intake to meet your goal');
        }
      }
      final currentWater = appState.waterMlToday;
      final targetWater = appState.dailyHydrationMl;
      if (targetWater > 0 && currentWater < targetWater * 0.8) {
        final needed = ((targetWater - currentWater) / 1000).toStringAsFixed(1);
        suggestions.add('Drink ${needed}L more water today');
      }
    }
    
    // Default suggestions if all scores are good
    if (suggestions.isEmpty) {
      suggestions.add('Great job! Keep maintaining your healthy habits');
      suggestions.add('Continue logging your activities daily');
    }
    
    return suggestions.take(3).toList();
  }
  
  Color _getHealthScoreColor(double score) {
    if (score >= 90) return Colors.green;
    if (score >= 80) return Colors.lightGreen;
    if (score >= 70) return Colors.orange;
    if (score >= 60) return Colors.deepOrange;
    return Colors.red;
  }

  Widget _buildImprovementBullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 4,
            margin: const EdgeInsets.only(top: 8, right: 12),
            decoration: const BoxDecoration(
              color: Colors.black,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.black,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
    double nutritionScore,
    double fitnessScore,
    double sleepScore,
  ) {
    return Column(
      children: [
        // Back to Dashboard Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(context, '/dashboard_overview');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey,
              foregroundColor: Colors.white,
            ),
            child: const Text('Back to Dashboard'),
          ),
        ),
        
        const SizedBox(height: 12),
        
        // See Details Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              // Navigate to the lowest scoring pillar
              String route = _getLowestScoreRoute(nutritionScore, fitnessScore, sleepScore);
              Navigator.pushNamed(context, route);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: const Text('See Details'),
          ),
        ),
      ],
    );
  }

  String _getLowestScoreRoute(
    double nutritionScore,
    double fitnessScore,
    double sleepScore,
  ) {
    // Find the pillar with the lowest score and navigate to its details
    Map<String, double> scores = {
      'nutrition': nutritionScore,
      'fitness': fitnessScore,
      'sleep': sleepScore,
    };
    
    String lowestPillar = scores.entries
        .reduce((a, b) => a.value < b.value ? a : b)
        .key;
    
    switch (lowestPillar) {
      case 'nutrition':
        return '/nutrition_progress';
      case 'fitness':
        return '/fitness_progress';
      case 'sleep':
        return '/tab_sleep';
      default:
        return '/dashboard_overview';
    }
  }
}