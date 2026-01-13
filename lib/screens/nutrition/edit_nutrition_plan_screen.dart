import 'package:flutter/material.dart';
import '../../state/app_state.dart';
import '../../services/openai_service.dart';

class EditNutritionPlanModal extends StatefulWidget {
  final AppState appState;

  const EditNutritionPlanModal({super.key, required this.appState});

  @override
  State<EditNutritionPlanModal> createState() => _EditNutritionPlanModalState();
}

class _EditNutritionPlanModalState extends State<EditNutritionPlanModal> {
  String _selectedNutritionGoal = 'Maintain Weight';
  String _selectedActivityLevel = 'Moderate';
  int _calculatedDailyCalories = 2200;
  int _calculatedDailyHydration = 2500;
  
  bool _isCalculating = false;
  final OpenAIService _openAIService = OpenAIService();

  @override
  void initState() {
    super.initState();
    // Initialize with current values from AppState
    _selectedNutritionGoal = widget.appState.nutritionGoal;
    _selectedActivityLevel = widget.appState.activityLevel;
    _calculatedDailyCalories = widget.appState.dailyCalories;
    _calculatedDailyHydration = widget.appState.dailyHydrationMl;
    // Calculate initial values
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateNutritionTargets(widget.appState);
    });
  }
  
  Future<void> _calculateNutritionTargets(AppState appState) async {
    setState(() {
      _isCalculating = true;
    });
    
    try {
      final profileData = {
        'age': appState.age,
        'gender': appState.gender,
        'height': appState.height,
        'weight': appState.weight,
        'goal': _selectedNutritionGoal,
        'activityLevel': _selectedActivityLevel,
      };
      
      final nutritionPlan = await _openAIService.getNutritionPlan(profileData);
      
      if (nutritionPlan.containsKey('calories') && nutritionPlan.containsKey('water')) {
        setState(() {
          _calculatedDailyCalories = (nutritionPlan['calories'] as num).toInt();
          _calculatedDailyHydration = (nutritionPlan['water'] as num).toInt();
          _isCalculating = false;
        });
      } else {
        // Fallback to AppState calculation
        _calculateFallbackValues(appState);
      }
    } catch (e) {
      print('Error calculating nutrition targets: $e');
      // Fallback to AppState calculation
      _calculateFallbackValues(appState);
    }
  }
  
  void _calculateFallbackValues(AppState appState) {
    // Use AppState's calculation method as fallback
    // Temporarily update AppState to trigger calculation
    final tempGoal = appState.nutritionGoal;
    final tempActivity = appState.activityLevel;
    
    appState.setNutritionGoal(_selectedNutritionGoal);
    appState.setActivityLevel(_selectedActivityLevel);
    
    // Get calculated values
    final calculatedCalories = appState.dailyCalories;
    
    // Calculate hydration based on calories and activity (rough estimate: 1ml per calorie, adjusted for activity)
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
      _isCalculating = false;
    });
    
    // Restore original values (they'll be set when saving)
    appState.setNutritionGoal(tempGoal);
    appState.setActivityLevel(tempActivity);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Edit Nutrition Plan',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.black),
                ),
              ],
            ),
          ),
          
          // Form content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Nutrition Preferences'),
                  const SizedBox(height: 16),
                  
                  // Nutrition Goal
                  _buildDropdownField(
                    label: 'Nutrition Goal',
                    value: _selectedNutritionGoal,
                    items: ['Lose Weight', 'Maintain Weight', 'Gain Weight'],
                    onChanged: (value) {
                      setState(() {
                        _selectedNutritionGoal = value!;
                      });
                      // Recalculate when nutrition goal changes
                      _calculateNutritionTargets(widget.appState);
                    },
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Activity Level
                  _buildDropdownField(
                    label: 'Activity Level',
                    value: _selectedActivityLevel,
                    items: ['Sedentary', 'Light', 'Moderate', 'Active', 'Very Active'],
                    onChanged: (value) {
                      setState(() {
                        _selectedActivityLevel = value!;
                      });
                      // Recalculate when activity level changes
                      _calculateNutritionTargets(widget.appState);
                    },
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // AI Calculated Values Section
                  _buildSectionTitle('AI Calculated Targets'),
                  const SizedBox(height: 16),
                  
                  // Info text
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue[700], size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Daily calories and hydration are automatically calculated based on your goal and activity level.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue[900],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Daily Calories and Hydration Row (Read-only)
                  Row(
                    children: [
                      Expanded(
                        child: _buildCalculatedField(
                          label: 'Daily Calories',
                          value: _calculatedDailyCalories.toString(),
                          unit: 'kcal',
                          icon: Icons.local_fire_department,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildCalculatedField(
                          label: 'Daily Hydration',
                          value: _calculatedDailyHydration.toString(),
                          unit: 'ml',
                          icon: Icons.water_drop,
                        ),
                      ),
                    ],
                  ),
                  
                  if (_isCalculating) ...[
                    const SizedBox(height: 16),
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Calculating optimal targets...',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  
                  const SizedBox(height: 40),
                  
                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _savePlan,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1565C0),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Save Changes',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.black,
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    // Ensure the current value is in the items list
    final List<String> finalItems = List<String>.from(items);
    if (!finalItems.contains(value)) {
      finalItems.add(value);
      finalItems.sort((a, b) {
        // Try to sort numerically if possible, otherwise alphabetically
        final aNum = int.tryParse(a);
        final bNum = int.tryParse(b);
        if (aNum != null && bNum != null) {
          return aNum.compareTo(bNum);
        }
        return a.compareTo(b);
      });
    }
    
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      style: const TextStyle(color: Colors.black, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey[600], fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1565C0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1565C0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1565C0), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        isDense: true,
      ),
      items: finalItems.map((String item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(
            item,
            style: const TextStyle(fontSize: 14),
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCalculatedField({
    required String label,
    required String value,
    required String unit,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey[300]!,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: Colors.grey[700]),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  unit,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _savePlan() {
    // Update AppState with new values
    widget.appState.setNutritionGoal(_selectedNutritionGoal);
    widget.appState.setActivityLevel(_selectedActivityLevel);
    widget.appState.setDailyCalories(_calculatedDailyCalories);
    widget.appState.setDailyHydrationMl(_calculatedDailyHydration);
    
    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Nutrition plan updated successfully!'),
        backgroundColor: const Color(0xFF1565C0),
      ),
    );
    
    // Close modal
    Navigator.pop(context);
  }
}

