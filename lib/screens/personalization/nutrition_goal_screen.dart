import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../services/openai_service.dart';

class PzNutritionGoalScreen extends StatefulWidget {
  const PzNutritionGoalScreen({super.key});

  @override
  State<PzNutritionGoalScreen> createState() => _PzNutritionGoalScreenState();
}

class _PzNutritionGoalScreenState extends State<PzNutritionGoalScreen> {
  String _selectedGoal = '';
  String _selectedActivityLevel = 'Moderate';
  
  int _calculatedDailyCalories = 2200;
  int _calculatedDailyHydration = 2500;
  final OpenAIService _openAIService = OpenAIService();

  final List<Map<String, dynamic>> _goals = [
    {
      'title': 'Lose Weight',
      'description': 'Create a calorie deficit to lose weight safely',
      'icon': Icons.trending_down,
    },
    {
      'title': 'Maintain Weight',
      'description': 'Keep your current weight with balanced nutrition',
      'icon': Icons.balance,
    },
    {
      'title': 'Gain Weight',
      'description': 'Increase calorie intake to build healthy weight',
      'icon': Icons.trending_up,
    },
  ];

  final List<Map<String, dynamic>> _activityLevels = [
    {
      'title': 'Sedentary',
      'description': 'Little or no exercise',
    },
    {
      'title': 'Light',
      'description': 'Light exercise 1-3 days/week',
    },
    {
      'title': 'Moderate',
      'description': 'Moderate exercise 3-5 days/week',
    },
    {
      'title': 'Active',
      'description': 'Hard exercise 6-7 days/week',
    },
    {
      'title': 'Very Active',
      'description': 'Very hard exercise, physical job',
    },
  ];

  @override
  void initState() {
    super.initState();
    // Initialize with current AppState values if available
    final appState = Provider.of<AppState>(context, listen: false);
    if (appState.nutritionGoal.isNotEmpty) {
      _selectedGoal = appState.nutritionGoal;
    }
    if (appState.activityLevel.isNotEmpty) {
      _selectedActivityLevel = appState.activityLevel;
    }
  }

  Future<void> _calculateNutritionTargets() async {
    if (_selectedGoal.isEmpty) return;
    
    try {
      final appState = Provider.of<AppState>(context, listen: false);
      final profileData = {
        'age': appState.age,
        'gender': appState.gender,
        'height': appState.height,
        'weight': appState.weight,
        'goal': _selectedGoal,
        'activityLevel': _selectedActivityLevel,
      };
      
      final nutritionPlan = await _openAIService.getNutritionPlan(profileData);
      
      if (nutritionPlan.containsKey('calories') && nutritionPlan.containsKey('water')) {
        setState(() {
          _calculatedDailyCalories = (nutritionPlan['calories'] as num).toInt();
          _calculatedDailyHydration = (nutritionPlan['water'] as num).toInt();
        });
      } else {
        _calculateFallbackValues();
      }
    } catch (e) {
      print('Error calculating nutrition targets: $e');
      _calculateFallbackValues();
    }
  }

  void _calculateFallbackValues() {
    final appState = Provider.of<AppState>(context, listen: false);
    // Temporarily update AppState to trigger calculation
    final tempGoal = appState.nutritionGoal;
    final tempActivity = appState.activityLevel;
    
    appState.setNutritionGoal(_selectedGoal);
    appState.setActivityLevel(_selectedActivityLevel);
    
    // Get calculated values
    final calculatedCalories = appState.dailyCalories;
    
    // Calculate hydration based on calories and activity
    double hydrationMultiplier = 1.0;
    switch (_selectedActivityLevel.toLowerCase()) {
      case 'sedentary':
        hydrationMultiplier = 0.9;
        break;
      case 'light':
        hydrationMultiplier = 1.0;
        break;
      case 'moderate':
        hydrationMultiplier = 1.1;
        break;
      case 'active':
        hydrationMultiplier = 1.2;
        break;
      case 'very active':
        hydrationMultiplier = 1.3;
        break;
    }
    final calculatedHydration = (calculatedCalories * hydrationMultiplier).round();
    
    setState(() {
      _calculatedDailyCalories = calculatedCalories;
      _calculatedDailyHydration = calculatedHydration.clamp(2000, 4000);
    });
    
    // Restore original values
    appState.setNutritionGoal(tempGoal);
    appState.setActivityLevel(tempActivity);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF1565C0)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Nutrition Preferences',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w400,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              
              // Header
              Text(
                'Nutrition Preferences',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w300,
                  color: Colors.black,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tell us about your nutrition goals and activity level',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w400,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 40),

              // Nutrition Goal Section
              Text(
                'Nutrition Goal',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 16),

              // Goal Options
              ..._goals.map((goal) => _buildGoalCard(goal)).toList(),
              
              const SizedBox(height: 32),

              // Activity Level Section
              Text(
                'Activity Level',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 16),

              // Activity Level Options
              ..._activityLevels.map((level) => _buildActivityLevelCard(level)).toList(),

              const SizedBox(height: 32),

              // Next Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: (_selectedGoal.isNotEmpty && _selectedActivityLevel.isNotEmpty) ? _continue : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: (_selectedGoal.isNotEmpty && _selectedActivityLevel.isNotEmpty) ? const Color(0xFF1565C0) : Colors.grey[300],
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Next',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGoalCard(Map<String, dynamic> goal) {
    final isSelected = _selectedGoal == goal['title'];
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected ? const Color(0xFF1565C0) : Colors.grey[300]!,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _selectedGoal = goal['title'];
            });
            if (_selectedActivityLevel.isNotEmpty) {
              _calculateNutritionTargets();
            }
          },
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF1565C0) : Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    goal['icon'],
                    color: isSelected ? Colors.white : Colors.grey[600],
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal['title'],
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        goal['description'],
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: Color(0xFF1565C0),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActivityLevelCard(Map<String, dynamic> level) {
    final isSelected = _selectedActivityLevel == level['title'];
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected ? const Color(0xFF1565C0) : Colors.grey[300]!,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _selectedActivityLevel = level['title'];
            });
            if (_selectedGoal.isNotEmpty) {
              _calculateNutritionTargets();
            }
          },
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF1565C0) : Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.directions_run,
                    color: isSelected ? Colors.white : Colors.grey[600],
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        level['title'],
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        level['description'],
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: Color(0xFF1565C0),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _continue() {
    if (_selectedGoal.isNotEmpty && _selectedActivityLevel.isNotEmpty) {
      // Save the selected nutrition goal and activity level to AppState
      final appState = Provider.of<AppState>(context, listen: false);
      appState.setNutritionGoal(_selectedGoal);
      appState.setActivityLevel(_selectedActivityLevel);
      appState.setDailyCalories(_calculatedDailyCalories);
      appState.setDailyHydrationMl(_calculatedDailyHydration);
      
      Navigator.pushNamed(context, '/pz_sleep_duration');
    }
  }
}
