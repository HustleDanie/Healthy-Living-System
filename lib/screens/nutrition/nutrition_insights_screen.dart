import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';

class NutritionInsightsScreen extends StatefulWidget {
  const NutritionInsightsScreen({super.key});

  @override
  State<NutritionInsightsScreen> createState() => _NutritionInsightsScreenState();
}

class _NutritionInsightsScreenState extends State<NutritionInsightsScreen> {
  bool _isWeeklyView = true; // true for weekly, false for monthly

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Nutrition Insights',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF1565C0), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<AppState>(
        builder: (context, appState, child) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  
                  // Weekly Summary
                  _buildWeeklySummary(appState),
                  
                  const SizedBox(height: 32),
                  
                  // Macronutrient Balance
                  _buildMacronutrientBalance(appState),
                  
                  const SizedBox(height: 32),
                  
                  // Trends (Weekly/Monthly)
                  _buildTrends(appState),
                  
                  const SizedBox(height: 32),
                  
                  // Meal Frequency & Consistency
                  _buildMealFrequency(appState),
                  
                  const SizedBox(height: 32),
                  
                  // Meal Timing Patterns
                  _buildMealTimingPatterns(appState),
                  
                  const SizedBox(height: 40),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildWeeklySummary(AppState appState) {
    final trends = _isWeeklyView 
        ? appState.weeklyNutritionTrends 
        : _calculateMonthlyTrends(appState);
    final avgCalories = trends['avgDailyCalories'] as int? ?? 0;
    final avgWater = trends['avgWaterIntake'] as int? ?? 0;
    final goalAchievementRate = trends['goalAchievementRate'] as int? ?? 0;
    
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
                  Icons.calendar_today_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Weekly Summary',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          _buildSummaryItem(
            'Avg. Daily Calories',
            '$avgCalories kcal',
            Icons.local_fire_department_outlined,
            Colors.orange,
          ),
          const SizedBox(height: 16),
          _buildSummaryItem(
            'Avg. Water Intake',
            '$avgWater ml',
            Icons.water_drop_outlined,
            Colors.blue,
          ),
          const SizedBox(height: 16),
          _buildSummaryItem(
            'Goal Achievement',
            '$goalAchievementRate%',
            Icons.check_circle_outline,
            Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon, Color iconColor) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: iconColor,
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
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMacronutrientBalance(AppState appState) {
    // Calculate total calories from macros
    final totalCaloriesFromMacros = (appState.carbsToday * 4) + 
                                    (appState.proteinToday * 4) + 
                                    (appState.fatToday * 9);
    
    // Calculate percentages (use actual calories if available, otherwise use macro calories)
    final totalCalories = appState.caloriesToday > 0 
        ? appState.caloriesToday.toDouble() 
        : (totalCaloriesFromMacros > 0 ? totalCaloriesFromMacros.toDouble() : 1);
    
    final carbsPercent = totalCalories > 0 ? ((appState.carbsToday * 4) / totalCalories * 100) : 0.0;
    final proteinPercent = totalCalories > 0 ? ((appState.proteinToday * 4) / totalCalories * 100) : 0.0;
    final fatPercent = totalCalories > 0 ? ((appState.fatToday * 9) / totalCalories * 100) : 0.0;
    
    // Recommended ranges (general guidelines)
    final carbsRecommended = {'min': 45.0, 'max': 65.0};
    final proteinRecommended = {'min': 10.0, 'max': 35.0};
    final fatRecommended = {'min': 20.0, 'max': 35.0};
    
    // Calculate overall balance score
    int balanceScore = 0;
    if (carbsPercent >= carbsRecommended['min']! && carbsPercent <= carbsRecommended['max']!) balanceScore++;
    if (proteinPercent >= proteinRecommended['min']! && proteinPercent <= proteinRecommended['max']!) balanceScore++;
    if (fatPercent >= fatRecommended['min']! && fatPercent <= fatRecommended['max']!) balanceScore++;
    final balancePercentage = (balanceScore / 3 * 100).round();
    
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
                  Icons.analytics_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Macronutrient Balance',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: balancePercentage >= 67 
                      ? Colors.green[50] 
                      : balancePercentage >= 33 
                          ? Colors.orange[50] 
                          : Colors.red[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: balancePercentage >= 67 
                        ? Colors.green[300]! 
                        : balancePercentage >= 33 
                            ? Colors.orange[300]! 
                            : Colors.red[300]!,
                    width: 1,
                  ),
                ),
                child: Text(
                  '$balancePercentage%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: balancePercentage >= 67 
                        ? Colors.green[700] 
                        : balancePercentage >= 33 
                            ? Colors.orange[700] 
                            : Colors.red[700],
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Carbs Balance
          _buildProfessionalBalanceItem(
            label: 'Carbohydrates',
            icon: Icons.grain,
            current: carbsPercent,
            recommended: carbsRecommended,
            color: const Color(0xFFFF9500),
            gradient: [const Color(0xFFFF9500), const Color(0xFFFFB84D)],
          ),
          
          const SizedBox(height: 20),
          
          // Protein Balance
          _buildProfessionalBalanceItem(
            label: 'Protein',
            icon: Icons.fitness_center,
            current: proteinPercent,
            recommended: proteinRecommended,
            color: const Color(0xFF007AFF),
            gradient: [const Color(0xFF007AFF), const Color(0xFF5AC8FA)],
          ),
          
          const SizedBox(height: 20),
          
          // Fat Balance
          _buildProfessionalBalanceItem(
            label: 'Fat',
            icon: Icons.water_drop,
            current: fatPercent,
            recommended: fatRecommended,
            color: const Color(0xFFAF52DE),
            gradient: [const Color(0xFFAF52DE), const Color(0xFFD8B5FF)],
          ),
        ],
      ),
    );
  }

  Widget _buildProfessionalBalanceItem({
    required String label,
    required IconData icon,
    required double current,
    required Map<String, double> recommended,
    required Color color,
    required List<Color> gradient,
  }) {
    final isInRange = current >= recommended['min']! && current <= recommended['max']!;
    final isLow = current < recommended['min']!;
    final statusColor = isInRange 
        ? Colors.green[700]! 
        : (isLow ? Colors.orange[700]! : Colors.red[700]!);
    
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
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: color,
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
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${recommended['min']!.toStringAsFixed(0)}-${recommended['max']!.toStringAsFixed(0)}% recommended',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${current.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
              const SizedBox(height: 2),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }


  Map<String, dynamic> _calculateMonthlyTrends(AppState appState) {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    
    int totalCalories = 0;
    int totalWater = 0;
    int totalMeals = 0;
    int daysWithData = 0;
    
    // Calculate trends for the current month (up to today)
    for (int i = 0; i < now.day; i++) {
      final date = monthStart.add(Duration(days: i));
      
      // Count meals for this day (using same pattern as weekly trends)
      final dayMeals = appState.todayFoods.where((food) => 
        food.date.year == date.year && 
        food.date.month == date.month && 
        food.date.day == date.day
      ).toList();
      
      if (dayMeals.isNotEmpty) {
        totalMeals += dayMeals.length;
        totalCalories += dayMeals.fold(0, (sum, food) => sum + food.kcal);
        daysWithData++;
      }
    }
    
    // For water, we only have today's data, so use it as average
    // In a real app, you'd store daily water data
    totalWater = appState.waterMlToday * daysWithData;
    
    final avgCalories = daysWithData > 0 ? (totalCalories / daysWithData).round() : 0;
    final avgWater = daysWithData > 0 ? (totalWater / daysWithData).round() : 0;
    final goalAchievementRate = appState.dailyCalories > 0 ? 
      ((avgCalories / appState.dailyCalories) * 100).clamp(0.0, 100.0).round() : 0;
    
    return {
      'avgDailyCalories': avgCalories,
      'avgWaterIntake': avgWater,
      'mealsLoggedThisMonth': totalMeals,
      'goalAchievementRate': goalAchievementRate,
      'daysWithData': daysWithData,
    };
  }

  Widget _buildTrends(AppState appState) {
    final trends = _isWeeklyView 
        ? appState.weeklyNutritionTrends 
        : _calculateMonthlyTrends(appState);
    final daysWithData = trends['daysWithData'] as int;
    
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
          // Header with Toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1565C0),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.trending_up,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        _isWeeklyView ? 'Weekly Trends' : 'Monthly Trends',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Toggle Switch
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Weekly Button
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _isWeeklyView = true;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: _isWeeklyView ? const Color(0xFF1565C0) : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Week',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: _isWeeklyView ? Colors.white : Colors.grey[700],
                          ),
                        ),
                      ),
                    ),
                    // Monthly Button
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _isWeeklyView = false;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: !_isWeeklyView ? const Color(0xFF1565C0) : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Month',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: !_isWeeklyView ? Colors.white : Colors.grey[700],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Trend items
          if (daysWithData == 0)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.trending_up_outlined,
                    size: 40,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _isWeeklyView ? 'No weekly data yet' : 'No monthly data yet',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Log meals to see trends',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[500],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else ...[
            _buildTrendItem('Average Daily Calories', '${trends['avgDailyCalories']} kcal', Icons.local_fire_department),
            const SizedBox(height: 16),
            _buildTrendItem('Average Water Intake', '${trends['avgWaterIntake']} ml', Icons.water_drop),
          ],
        ],
      ),
    );
  }

  Widget _buildTrendItem(String label, String value, IconData icon) {
    final iconColor = icon == Icons.local_fire_department 
        ? Colors.orange 
        : Colors.blue;
    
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
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMealFrequency(AppState appState) {
    final trends = _isWeeklyView 
        ? appState.weeklyNutritionTrends 
        : _calculateMonthlyTrends(appState);
    final totalMeals = trends[_isWeeklyView ? 'mealsLoggedThisWeek' : 'mealsLoggedThisMonth'] as int? ?? 0;
    final daysWithData = trends['daysWithData'] as int? ?? 0;
    
    // Calculate average meals per day
    final avgMealsPerDay = daysWithData > 0 
        ? (totalMeals / daysWithData).toStringAsFixed(1) 
        : '0.0';
    
    // Calculate consistency percentage
    final periodDays = _isWeeklyView ? 7 : DateTime.now().day;
    final consistencyPercent = periodDays > 0 
        ? ((daysWithData / periodDays) * 100).round() 
        : 0;
    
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
                  Icons.restaurant_menu_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Meal Frequency & Consistency',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          _buildSummaryItem(
            'Avg. Meals per Day',
            '$avgMealsPerDay meals',
            Icons.fastfood_outlined,
            const Color(0xFF1565C0),
          ),
          const SizedBox(height: 16),
          _buildSummaryItem(
            'Logging Consistency',
            '$consistencyPercent%',
            Icons.track_changes_outlined,
            consistencyPercent >= 70 
                ? Colors.green 
                : consistencyPercent >= 50 
                    ? Colors.orange 
                    : Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildMealTimingPatterns(AppState appState) {
    // Analyze meal timing from food entries
    final now = DateTime.now();
    final periodStart = _isWeeklyView 
        ? now.subtract(Duration(days: now.weekday - 1))
        : DateTime(now.year, now.month, 1);
    final periodDays = _isWeeklyView ? 7 : now.day;
    
    int breakfastCount = 0;
    int lunchCount = 0;
    int dinnerCount = 0;
    int snackCount = 0;
    
    // Count meals by time of day
    for (int i = 0; i < periodDays; i++) {
      final date = periodStart.add(Duration(days: i));
      final dayMeals = appState.todayFoods.where((food) => 
        food.date.year == date.year && 
        food.date.month == date.month && 
        food.date.day == date.day
      ).toList();
      
      for (var meal in dayMeals) {
        final hour = meal.date.hour;
        if (hour >= 6 && hour < 11) {
          breakfastCount++;
        } else if (hour >= 11 && hour < 15) {
          lunchCount++;
        } else if (hour >= 17 && hour < 21) {
          dinnerCount++;
        } else {
          snackCount++;
        }
      }
    }
    
    final totalMeals = breakfastCount + lunchCount + dinnerCount + snackCount;
    final mostLoggedMeal = totalMeals > 0
        ? (breakfastCount >= lunchCount && breakfastCount >= dinnerCount && breakfastCount >= snackCount
            ? 'Breakfast'
            : lunchCount >= dinnerCount && lunchCount >= snackCount
                ? 'Lunch'
                : dinnerCount >= snackCount
                    ? 'Dinner'
                    : 'Snacks')
        : 'None';
    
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
                  Icons.access_time_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Meal Timing Patterns',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          if (totalMeals == 0)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.schedule_outlined,
                    size: 32,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No meal timing data yet',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            )
          else ...[
            _buildMealTimingItem('Breakfast', breakfastCount, totalMeals, Icons.wb_sunny_outlined, Colors.orange),
            const SizedBox(height: 12),
            _buildMealTimingItem('Lunch', lunchCount, totalMeals, Icons.lunch_dining_outlined, Colors.blue),
            const SizedBox(height: 12),
            _buildMealTimingItem('Dinner', dinnerCount, totalMeals, Icons.dinner_dining_outlined, Colors.purple),
            if (snackCount > 0) ...[
              const SizedBox(height: 12),
              _buildMealTimingItem('Snacks', snackCount, totalMeals, Icons.cookie_outlined, Colors.brown),
            ],
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1565C0).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF1565C0).withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.insights_outlined,
                    color: Color(0xFF1565C0),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Most logged: $mostLoggedMeal',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1565C0),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMealTimingItem(String label, int count, int total, IconData icon, Color color) {
    final percentage = total > 0 ? ((count / total) * 100).round() : 0;
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              icon,
              color: color,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ),
          Text(
            '$count meals',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '$percentage%',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

}
