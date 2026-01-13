import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';

class FitnessInsightsScreen extends StatefulWidget {
  const FitnessInsightsScreen({super.key});

  @override
  State<FitnessInsightsScreen> createState() => _FitnessInsightsScreenState();
}

class _FitnessInsightsScreenState extends State<FitnessInsightsScreen> {
  bool _isWeeklyView = true; // true for weekly, false for monthly

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF1565C0), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Fitness Insights',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: Consumer<AppState>(
        builder: (context, appState, child) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Weekly Summary
                  _buildWeeklySummary(appState),
                  
                  const SizedBox(height: 32),
                  
                  // Workout Frequency & Consistency
                  _buildWorkoutFrequency(appState),
                  
                  const SizedBox(height: 32),
                  
                  // Best Workout Days
                  _buildBestWorkoutDays(appState),
                  
                  const SizedBox(height: 32),
                  
                  // Workout Plan Adherence
                  _buildPlanAdherence(appState),
                  
                  const SizedBox(height: 32),
                  
                  // Trends (Weekly/Monthly)
                  _buildTrends(appState),
                  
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
    final trends = _calculateTrends(appState);
    final workoutsThisWeek = trends['workoutsThisPeriod'] as int;
    final weeklyGoal = appState.daysPerWeek;
    final currentStreak = _calculateCurrentStreak(appState);
    final goalAchievement = weeklyGoal > 0 
        ? ((workoutsThisWeek / weeklyGoal) * 100).round().clamp(0, 100)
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
                  Icons.analytics_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _isWeeklyView ? 'Weekly Summary' : 'Monthly Summary',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Workouts',
                  '$workoutsThisWeek',
                  'of $weeklyGoal',
                  Icons.fitness_center,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildSummaryCard(
                  'Streak',
                  '$currentStreak',
                  'days',
                  Icons.local_fire_department,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Goal Achievement
          Container(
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
                Icon(
                  goalAchievement >= 100 
                      ? Icons.check_circle 
                      : goalAchievement >= 80 
                          ? Icons.trending_up 
                          : Icons.trending_down,
                  color: goalAchievement >= 100 
                      ? Colors.green 
                      : goalAchievement >= 80 
                          ? Colors.orange 
                          : Colors.red,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Goal Achievement',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$goalAchievement%',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: goalAchievement >= 100 
                              ? Colors.green 
                              : goalAchievement >= 80 
                                  ? Colors.orange 
                                  : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, String subtitle, IconData icon) {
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
        children: [
          Icon(icon, color: const Color(0xFF1565C0), size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildWorkoutFrequency(AppState appState) {
    final trends = _calculateTrends(appState);
    final totalWorkouts = trends['totalWorkouts'] as int;
    final workoutDays = trends['workoutDays'] as int;
    final periodDays = _isWeeklyView ? 7 : DateTime.now().day;
    
    // Calculate average workouts per day
    final avgWorkoutsPerDay = workoutDays > 0 
        ? (totalWorkouts / workoutDays).toStringAsFixed(1) 
        : '0.0';
    
    // Calculate consistency percentage
    final consistencyPercent = periodDays > 0 
        ? ((workoutDays / periodDays) * 100).round() 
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
                  Icons.calendar_today_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Workout Frequency & Consistency',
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
            'Total Workouts',
            '$totalWorkouts sessions',
            Icons.fitness_center_outlined,
            const Color(0xFF1565C0),
          ),
          const SizedBox(height: 16),
          _buildSummaryItem(
            'Avg. Workouts/Day',
            '$avgWorkoutsPerDay',
            Icons.trending_up_outlined,
            Colors.orange,
          ),
          const SizedBox(height: 16),
          _buildSummaryItem(
            'Consistency',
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

  Widget _buildBestWorkoutDays(AppState appState) {
    final dayStats = _calculateDayStats(appState);
    final sortedDays = dayStats.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final bestDay = sortedDays.isNotEmpty && sortedDays[0].value > 0
        ? sortedDays[0].key
        : null;
    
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
                  Icons.calendar_view_week_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Best Workout Days',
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
          
          if (bestDay == null || dayStats.values.every((v) => v == 0))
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
                    Icons.fitness_center_outlined,
                    size: 32,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No workout data yet',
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
            ...dayStats.entries.map((entry) {
              final dayName = entry.key;
              final count = entry.value;
              final totalWorkouts = dayStats.values.fold(0, (sum, val) => sum + val);
              final percentage = totalWorkouts > 0 ? ((count / totalWorkouts) * 100).round() : 0;
              
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildDayItem(dayName, count, percentage, dayName == bestDay),
              );
            }),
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
                    Icons.star_outline,
                    color: Color(0xFF1565C0),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Most active: $bestDay',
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

  Widget _buildDayItem(String dayName, int count, int percentage, bool isBest) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isBest ? const Color(0xFF1565C0).withOpacity(0.05) : Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isBest ? const Color(0xFF1565C0).withOpacity(0.3) : Colors.grey[300]!,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isBest 
                  ? const Color(0xFF1565C0).withOpacity(0.1) 
                  : Colors.grey[200],
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              isBest ? Icons.star : Icons.circle_outlined,
              color: isBest ? const Color(0xFF1565C0) : Colors.grey[600],
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dayName,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: isBest ? FontWeight.bold : FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$count workouts',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isBest 
                  ? const Color(0xFF1565C0).withOpacity(0.1) 
                  : Colors.grey[200],
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '$percentage%',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isBest ? const Color(0xFF1565C0) : Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanAdherence(AppState appState) {
    final adherence = _calculatePlanAdherence(appState);
    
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
                  Icons.checklist_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Plan Adherence',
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
          
          if (appState.weeklyWorkoutPlan.isEmpty)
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
                    Icons.event_busy_outlined,
                    size: 32,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No workout plan set',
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
            Container(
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
                  Icon(
                    adherence >= 80 
                        ? Icons.check_circle 
                        : adherence >= 60 
                            ? Icons.info_outline 
                            : Icons.warning_amber,
                    color: adherence >= 80 
                        ? Colors.green 
                        : adherence >= 60 
                            ? Colors.orange 
                            : Colors.red,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Following Plan',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$adherence%',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: adherence >= 80 
                                ? Colors.green 
                                : adherence >= 60 
                                    ? Colors.orange 
                                    : Colors.red,
                          ),
                        ),
                      ],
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

  Widget _buildTrends(AppState appState) {
    final trends = _calculateTrends(appState);
    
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
          
          _buildTrendItem('Total Workouts', '${trends['totalWorkouts']} sessions', Icons.fitness_center),
          const SizedBox(height: 16),
          _buildTrendItem('Workout Days', '${trends['workoutDays']} days', Icons.calendar_today),
          const SizedBox(height: 16),
          _buildTrendItem('Consistency', '${trends['consistency']}%', Icons.track_changes),
        ],
      ),
    );
  }

  Widget _buildTrendItem(String label, String value, IconData icon) {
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
          Icon(icon, color: const Color(0xFF1565C0), size: 20),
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

  // Helper methods for calculations
  Map<String, dynamic> _calculateTrends(AppState appState) {
    final now = DateTime.now();
    final periodStart = _isWeeklyView 
        ? now.subtract(Duration(days: now.weekday - 1))
        : DateTime(now.year, now.month, 1);
    final periodDays = _isWeeklyView ? 7 : now.day;
    
    int totalWorkouts = 0;
    int workoutDays = 0;
    
    // Analyze the period
    for (int i = 0; i < periodDays; i++) {
      final date = periodStart.add(Duration(days: i));
      final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      
      // Check if workout was done on this day
      if (appState.workoutDoneByDate[dateKey] == true) {
        totalWorkouts++;
        workoutDays++;
      }
    }
    
    // Calculate metrics
    final consistency = periodDays > 0 ? (workoutDays / periodDays * 100).round() : 0;
    
    return {
      'totalWorkouts': totalWorkouts,
      'workoutDays': workoutDays,
      'consistency': consistency,
      'workoutsThisPeriod': totalWorkouts,
    };
  }

  Map<String, int> _calculateDayStats(AppState appState) {
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final dayStats = <String, int>{};
    
    // Initialize all days to 0
    for (final day in weekdays) {
      dayStats[day] = 0;
    }
    
    // Count workouts by day of week
    final now = DateTime.now();
    final startDate = now.subtract(const Duration(days: 30)); // Last 30 days
    
    for (int i = 0; i < 30; i++) {
      final date = startDate.add(Duration(days: i));
      final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final weekday = weekdays[date.weekday - 1];
      
      if (appState.workoutDoneByDate[dateKey] == true) {
        dayStats[weekday] = (dayStats[weekday] ?? 0) + 1;
      }
    }
    
    return dayStats;
  }

  int _calculatePlanAdherence(AppState appState) {
    if (appState.weeklyWorkoutPlan.isEmpty) return 0;
    
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    
    int plannedDays = 0;
    int completedDays = 0;
    
    // Check last 4 weeks for better accuracy
    for (int week = 0; week < 4; week++) {
      final weekStart = startOfWeek.subtract(Duration(days: week * 7));
      
      for (int day = 0; day < 7; day++) {
        final date = weekStart.add(Duration(days: day));
        final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
        final weekday = weekdays[day];
        
        // Check if this day has a planned workout
        final hasPlan = appState.weeklyWorkoutPlan[weekday] != null && 
                       appState.weeklyWorkoutPlan[weekday]!.isNotEmpty &&
                       appState.weeklyWorkoutPlan[weekday]![0] != 'Rest Day';
        
      if (hasPlan) {
        plannedDays++;
        if (appState.workoutDoneByDate[dateKey] ?? false) {
          completedDays++;
        }
      }
      }
    }
    
    if (plannedDays == 0) return 0;
    return ((completedDays / plannedDays) * 100).round();
  }

  int _calculateCurrentStreak(AppState appState) {
    final now = DateTime.now();
    int streak = 0;
    
    // Check backwards from today
    for (int i = 0; i < 30; i++) {
      final date = now.subtract(Duration(days: i));
      final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      
      if (appState.workoutDoneByDate[dateKey] == true) {
        streak++;
      } else if (i > 0) {
        // If it's not today and no workout, break the streak
        break;
      }
    }
    
    return streak;
  }
}
