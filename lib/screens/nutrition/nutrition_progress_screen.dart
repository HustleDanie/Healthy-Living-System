import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../../state/app_state.dart';
import '../../services/openai_service.dart';
import 'edit_nutrition_plan_screen.dart';
import 'hydration_tracker_screen.dart';
import '../shell/main_shell.dart';

class NutritionProgressScreen extends StatefulWidget {
  const NutritionProgressScreen({super.key});

  @override
  State<NutritionProgressScreen> createState() => _NutritionProgressScreenState();
}

class _NutritionProgressScreenState extends State<NutritionProgressScreen> {
  final OpenAIService _openaiService = OpenAIService();
  
  bool _isLoading = false;
  String? _aiInsights;
  int _lastFoodCount = -1;
  int _lastWaterAmount = -1;

  @override
  void initState() {
    super.initState();
    // Generate insights automatically when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appState = Provider.of<AppState>(context, listen: false);
      _lastFoodCount = appState.todayFoods.length;
      _lastWaterAmount = appState.waterMlToday;
      _generateInsights();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Listen to AppState changes and regenerate insights when nutrition data changes
    final appState = Provider.of<AppState>(context);
    
    // Check if nutrition data has changed
    final currentFoodCount = appState.todayFoods.length;
    final currentWaterAmount = appState.waterMlToday;
    
    // If this is the first time or data has changed, refresh insights
    if (_lastFoodCount == -1 || _lastWaterAmount == -1) {
      // First time - update tracking values
      _lastFoodCount = currentFoodCount;
      _lastWaterAmount = currentWaterAmount;
      // Generate insights if not already generated
      if (_aiInsights == null && !_isLoading) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _generateInsights();
        });
      }
    } else if (currentFoodCount != _lastFoodCount || currentWaterAmount != _lastWaterAmount) {
      // Data has changed - refresh insights
      _lastFoodCount = currentFoodCount;
      _lastWaterAmount = currentWaterAmount;
      
      // Use a post-frame callback to avoid calling setState during build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _generateInsights();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Nutrition Progress',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF1565C0), size: 20),
          onPressed: () => Navigator.pushNamedAndRemoveUntil(
            context,
            '/home',
            (route) => false,
            arguments: const MainShellArguments(initialIndex: 0),
          ),
        ),
      ),
      body: Consumer<AppState>(
        builder: (context, appState, child) {
          // Check for changes in nutrition data and auto-refresh insights
          final currentFoodCount = appState.todayFoods.length;
          final currentWaterAmount = appState.waterMlToday;
          
          // Use post-frame callback to avoid setState during build
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_lastFoodCount != -1 && _lastWaterAmount != -1) {
              if (currentFoodCount != _lastFoodCount || currentWaterAmount != _lastWaterAmount) {
                _lastFoodCount = currentFoodCount;
                _lastWaterAmount = currentWaterAmount;
                // Auto-refresh insights when data changes
                _generateInsights();
              }
            } else {
              // Initialize tracking values
              _lastFoodCount = currentFoodCount;
              _lastWaterAmount = currentWaterAmount;
            }
          });
          
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  
                  // KPI cards
                  _buildKPICards(appState),
                  
                  const SizedBox(height: 32),
                  
                  // Nutrition Plan
                  _buildNutritionPlan(appState),
                  
                  const SizedBox(height: 32),
                  
                  // Recent meals
                  _buildRecentMeals(appState),
                  
                  const SizedBox(height: 32),
                  
                  // AI Insights Section
                  _buildAIInsightsSection(),
                  
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildKPICards(AppState appState) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF1565C0),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF1565C0),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.trending_up_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Today\'s Progress',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
              // See insights icon
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, '/nutrition_insights');
                },
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.bar_chart_outlined,
                    color: Color(0xFF1565C0),
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Main metrics
          Row(
            children: [
              Expanded(
                child: _buildMinimalMetric(
                  value: appState.caloriesToday.toString(),
                  label: 'Calories',
                  subtitle: 'of ${appState.dailyCalories} kcal',
                ),
              ),
              Container(
                width: 1,
                height: 60,
                color: Colors.grey[300],
              ),
              Expanded(
                child: _buildMinimalMetric(
                  value: appState.waterMlToday.toString(),
                  label: 'Hydration',
                  subtitle: 'of ${appState.dailyHydrationMl} ml',
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Macronutrients
          Row(
            children: [
              Expanded(
                child: _buildMinimalMetric(
                  value: appState.proteinToday.toString(),
                  label: 'Protein',
                  subtitle: 'grams',
                ),
              ),
              Container(
                width: 1,
                height: 60,
                color: Colors.grey[300],
              ),
              Expanded(
                child: _buildMinimalMetric(
                  value: appState.carbsToday.toString(),
                  label: 'Carbs',
                  subtitle: 'grams',
                ),
              ),
              Container(
                width: 1,
                height: 60,
                color: Colors.grey[300],
              ),
              Expanded(
                child: _buildMinimalMetric(
                  value: appState.fatToday.toString(),
                  label: 'Fat',
                  subtitle: 'grams',
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Action buttons inside Today's Progress section
          Row(
            children: [
              // Log Food button
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/food_logging');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1565C0),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Log Food',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(width: 16),
              
              // Add Water button
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      _showHydrationTrackerModal(context, appState);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1565C0),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Add Water',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMinimalMetric({
    required String value,
    required String label,
    required String subtitle,
  }) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.black,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[500],
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildNutritionPlan(AppState appState) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF1565C0),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1565C0),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.schedule,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  "Nutrition Plan",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              // Edit Button
              GestureDetector(
                onTap: () {
                  _showEditNutritionPlanModal(context, appState);
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.grey[300]!,
                      width: 1,
                    ),
                  ),
                  child: const Icon(
                    Icons.edit,
                    color: Color(0xFF1565C0),
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Plan Summary
          _buildPlanSummary(appState),
        ],
      ),
    );
  }

  Widget _buildPlanSummary(AppState appState) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          _buildPlanDetail('Nutrition Goal', appState.nutritionGoal, Icons.flag),
          const SizedBox(height: 12),
          _buildPlanDetail('Daily Calories', '${appState.dailyCalories} kcal', Icons.local_fire_department),
          const SizedBox(height: 12),
          _buildPlanDetail('Daily Hydration', '${appState.dailyHydrationMl} ml', Icons.water_drop),
          const SizedBox(height: 12),
          _buildPlanDetail('Activity Level', appState.activityLevel, Icons.directions_run),
          const SizedBox(height: 12),
          _buildPlanDetail('Profile', '${appState.age}y • ${appState.gender}', Icons.person),
          const SizedBox(height: 12),
          _buildPlanDetail('Body Metrics', '${appState.height.toStringAsFixed(0)}cm • ${appState.weight.toStringAsFixed(0)}kg', Icons.straighten),
        ],
      ),
    );
  }

  Widget _buildPlanDetail(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: Colors.grey[600],
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildRecentMeals(AppState appState) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF1565C0),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF1565C0),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.restaurant_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Recent Meals',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
        
          if (appState.todayFoods.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.restaurant_outlined,
                    color: Colors.grey[400],
                    size: 48,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No meals logged today',
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Start by logging your first meal',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 300),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    ...appState.todayFoods.asMap().entries.map((entry) {
                      int index = entry.key;
                      FoodEntry food = entry.value;
                      bool isLast = index == appState.todayFoods.length - 1;
                      
                      return _buildMealItem(food, isLast);
                    }).toList(),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMealItem(FoodEntry food, bool isLast) {
    return GestureDetector(
      onTap: () => _showMealDetailsModal(food),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: isLast 
              ? null 
              : Border(
                  bottom: BorderSide(
                    color: Colors.grey[300]!,
                    width: 1,
                  ),
                ),
        ),
        child: Row(
          children: [
            // Thumbnail
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey[100],
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: food.imagePath.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(food.imagePath),
                        fit: BoxFit.cover,
                      ),
                    )
                  : Icon(
                      Icons.restaurant,
                      color: Colors.grey[400],
                      size: 24,
                    ),
            ),
            
            const SizedBox(width: 16),
            
            // Food info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${food.kcal} kcal • ${food.protein}g protein • ${food.carbs}g carbs • ${food.fat}g fat',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            
            // Time and tap indicator
            Row(
              children: [
                Text(
                  '${food.date.hour.toString().padLeft(2, '0')}:${food.date.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right,
                  color: Colors.grey[400],
                  size: 20,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAIInsightsSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF1565C0),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF1565C0),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.psychology_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'AI Insights',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // AI Content
          if (_isLoading) ...[
            _buildLoadingIndicator(),
          ] else if (_aiInsights != null) ...[
            _buildInsightsContent(),
          ] else ...[
            _buildInsightsPlaceholder(),
          ],
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF1565C0)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Analyzing your nutrition data and generating personalized insights...',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightsContent() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Text(
        _aiInsights!,
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey[700],
          height: 1.5,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }

  Widget _buildInsightsPlaceholder() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Text(
        'AI will analyze your nutrition progress and provide personalized recommendations',
        style: TextStyle(
          fontSize: 16,
          color: Colors.grey[600],
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }

  Future<void> _generateInsights() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Get actual nutrition data from AppState
      final appState = Provider.of<AppState>(context, listen: false);
      final nutritionData = appState.todayNutritionSummary;

      // Call OpenAI service with real data
      final insights = await _openaiService.analyzeProgress(nutritionData);
      
      setState(() {
        _aiInsights = insights;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackBar('Failed to generate insights. Please try again.');
    }
  }

  void _showMealDetailsModal(FoodEntry food) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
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
                      'Meal Details',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Color(0xFF1565C0)),
                    ),
                  ],
                ),
              ),
              
              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 80),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Meal Header Section
                      _buildMealHeaderSection(food),
                      
                      const SizedBox(height: 32),
                      
                      // Nutrition Information Section
                      _buildSectionTitle('Nutrition Information'),
                      const SizedBox(height: 16),
                      _buildNutritionDetailsGrid(food),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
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

  Widget _buildMealHeaderSection(FoodEntry food) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1565C0).withOpacity(0.2)),
      ),
      child: Row(
        children: [
          // Meal Image
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey[100],
              border: Border.all(color: const Color(0xFF1565C0).withOpacity(0.3)),
            ),
            child: food.imagePath.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Image.file(
                      File(food.imagePath),
                      fit: BoxFit.cover,
                    ),
                  )
                : Icon(
                    Icons.restaurant,
                    color: Colors.grey[400],
                    size: 28,
                  ),
          ),
          
          const SizedBox(width: 16),
          
          // Meal Name and Time
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 16,
                      color: const Color(0xFF1565C0),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${food.date.hour.toString().padLeft(2, '0')}:${food.date.minute.toString().padLeft(2, '0')}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Icon(
                      Icons.calendar_today,
                      size: 16,
                      color: const Color(0xFF1565C0),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${food.date.day}/${food.date.month}/${food.date.year}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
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

  Widget _buildNutritionDetailsGrid(FoodEntry food) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1565C0).withOpacity(0.2)),
      ),
      child: Column(
        children: [
          // Calories - Full width
          _buildNutritionDetailRow(
            label: 'Calories',
            value: '${food.kcal}',
            unit: 'kcal',
            icon: Icons.local_fire_department,
            isHighlighted: true,
          ),
          
          Divider(
            height: 24,
            color: const Color(0xFF1565C0).withOpacity(0.2),
            thickness: 1,
          ),
          
          // Macronutrients
          _buildNutritionDetailRow(
            label: 'Protein',
            value: '${food.protein}',
            unit: 'g',
            icon: Icons.fitness_center,
          ),
          
          const SizedBox(height: 12),
          
          _buildNutritionDetailRow(
            label: 'Carbohydrates',
            value: '${food.carbs}',
            unit: 'g',
            icon: Icons.energy_savings_leaf,
          ),
          
          const SizedBox(height: 12),
          
          _buildNutritionDetailRow(
            label: 'Fat',
            value: '${food.fat}',
            unit: 'g',
            icon: Icons.opacity,
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionDetailRow({
    required String label,
    required String value,
    required String unit,
    required IconData icon,
    bool isHighlighted = false,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isHighlighted 
                ? const Color(0xFF1565C0).withOpacity(0.1)
                : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isHighlighted 
                  ? const Color(0xFF1565C0)
                  : const Color(0xFF1565C0).withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Icon(
            icon,
            color: const Color(0xFF1565C0),
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isHighlighted 
                      ? const Color(0xFF1565C0)
                      : Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1565C0),
              ),
            ),
            Text(
              unit,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ],
    );
  }


  void _showEditNutritionPlanModal(BuildContext context, AppState appState) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditNutritionPlanModal(appState: appState),
    );
  }

  void _showHydrationTrackerModal(BuildContext context, AppState appState) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => HydrationTrackerModal(appState: appState),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
        ),
        backgroundColor: const Color(0xFF1565C0),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}