import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';

class SleepInsightsScreen extends StatefulWidget {
  const SleepInsightsScreen({super.key});

  @override
  State<SleepInsightsScreen> createState() => _SleepInsightsScreenState();
}

class _SleepInsightsScreenState extends State<SleepInsightsScreen> {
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
          'Sleep Insights',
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
                  
                  // Sleep Consistency & Streak
                  _buildSleepConsistency(appState),
                  
                  const SizedBox(height: 32),
                  
                  // Sleep Debt/Surplus
                  _buildSleepDebtSurplus(appState),
                  
                  const SizedBox(height: 32),
                  
                  // Best Sleep Days
                  _buildBestSleepDays(appState),
                  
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
    final avgSleep = trends['avgSleep'] as double;
    final daysMetTarget = trends['daysMetTarget'] as int;
    final sleepScore = appState.calculateSleepScore();
    final goalAchievement = trends['goalAchievement'] as int;
    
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
          
          _buildSummaryItem(
            'Average Sleep',
            '${avgSleep.toStringAsFixed(1)}h',
            Icons.bedtime_outlined,
            Colors.blue,
          ),
          const SizedBox(height: 16),
          _buildSummaryItem(
            'Target Met',
            '$daysMetTarget of ${_isWeeklyView ? 7 : DateTime.now().day} days',
            Icons.check_circle_outline,
            Colors.green,
          ),
          const SizedBox(height: 16),
          _buildSummaryItem(
            'Goal Achievement',
            '$goalAchievement%',
            Icons.track_changes_outlined,
            goalAchievement >= 80 
                ? Colors.green 
                : goalAchievement >= 60 
                    ? Colors.orange 
                    : Colors.red,
          ),
          const SizedBox(height: 16),
          _buildSummaryItem(
            'Sleep Score',
            '${sleepScore.toStringAsFixed(0)}%',
            Icons.star_outline,
            Colors.orange,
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

  Widget _buildSleepConsistency(AppState appState) {
    final trends = _calculateTrends(appState);
    final consistency = trends['consistency'] as int;
    final currentStreak = _calculateSleepStreak(appState);
    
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
                  Icons.track_changes_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Sleep Consistency & Streak',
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
          
          Row(
            children: [
              Expanded(
                child: _buildConsistencyCard(
                  'Consistency',
                  '$consistency%',
                  Icons.calendar_view_week_outlined,
                  consistency >= 70 
                      ? Colors.green 
                      : consistency >= 50 
                          ? Colors.orange 
                          : Colors.red,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildConsistencyCard(
                  'Current Streak',
                  '$currentStreak days',
                  Icons.local_fire_department,
                  currentStreak >= 7 
                      ? Colors.orange 
                      : currentStreak >= 3 
                          ? Colors.blue 
                          : Colors.grey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildConsistencyCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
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

  Widget _buildSleepDebtSurplus(AppState appState) {
    final trends = _calculateTrends(appState);
    final sleepDebt = trends['sleepDebt'] as double;
    final sleepSurplus = trends['sleepSurplus'] as double;
    final hasDebt = sleepDebt > 0;
    final hasSurplus = sleepSurplus > 0;
    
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
                  Icons.balance_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Sleep Debt & Surplus',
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
          
          if (!hasDebt && !hasSurplus)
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
                    Icons.check_circle_outline,
                    size: 32,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sleep is balanced',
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
            if (hasDebt)
              _buildDebtSurplusItem(
                'Sleep Debt',
                '${sleepDebt.toStringAsFixed(1)}h',
                Icons.remove_circle_outline,
                Colors.red,
                'Hours below target',
              ),
            if (hasDebt && hasSurplus) const SizedBox(height: 16),
            if (hasSurplus)
              _buildDebtSurplusItem(
                'Sleep Surplus',
                '+${sleepSurplus.toStringAsFixed(1)}h',
                Icons.add_circle_outline,
                Colors.green,
                'Hours above target',
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildDebtSurplusItem(String label, String value, IconData icon, Color color, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBestSleepDays(AppState appState) {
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
                  'Best Sleep Days',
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
                    Icons.bedtime_outlined,
                    size: 32,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No sleep data yet',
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
              final avgHours = entry.value;
              final isBest = dayName == bestDay;
              
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildDayItem(dayName, avgHours, isBest),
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
                      'Best sleep day: $bestDay',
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

  Widget _buildDayItem(String dayName, double avgHours, bool isBest) {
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
                if (avgHours > 0) ...[
                  const SizedBox(height: 2),
                  Text(
                    '${avgHours.toStringAsFixed(1)}h average',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (avgHours > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isBest 
                    ? const Color(0xFF1565C0).withOpacity(0.1) 
                    : Colors.grey[200],
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '${avgHours.toStringAsFixed(1)}h',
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
          
          _buildTrendItem('Average Sleep', '${trends['avgSleep'].toStringAsFixed(1)}h', Icons.bedtime_outlined),
          const SizedBox(height: 16),
          _buildTrendItem('Days with Data', '${trends['daysWithData']} days', Icons.calendar_today_outlined),
          const SizedBox(height: 16),
          _buildTrendItem('Consistency', '${trends['consistency']}%', Icons.track_changes_outlined),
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
    final targetHours = appState.dailySleepRequirement;
    
    double totalSleep = 0.0;
    int daysWithData = 0;
    int daysMetTarget = 0;
    
    for (int i = 0; i < periodDays; i++) {
      final date = periodStart.add(Duration(days: i));
      final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final hours = appState.sleepByDate[dateKey] ?? 0.0;
      
      if (hours > 0) {
        daysWithData++;
        totalSleep += hours;
        if (hours >= targetHours) {
          daysMetTarget++;
        }
      }
    }
    
    final avgSleep = daysWithData > 0 ? totalSleep / daysWithData : 0.0;
    final consistency = periodDays > 0 ? ((daysWithData / periodDays) * 100).round() : 0;
    final goalAchievement = periodDays > 0 ? ((daysMetTarget / periodDays) * 100).round() : 0;
    
    // Calculate sleep debt and surplus
    double sleepDebt = 0.0;
    double sleepSurplus = 0.0;
    for (int i = 0; i < periodDays; i++) {
      final date = periodStart.add(Duration(days: i));
      final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final hours = appState.sleepByDate[dateKey] ?? 0.0;
      
      if (hours > 0) {
        if (hours < targetHours) {
          sleepDebt += (targetHours - hours);
        } else if (hours > targetHours) {
          sleepSurplus += (hours - targetHours);
        }
      }
    }
    
    return {
      'avgSleep': avgSleep,
      'daysWithData': daysWithData,
      'daysMetTarget': daysMetTarget,
      'consistency': consistency,
      'goalAchievement': goalAchievement,
      'sleepDebt': sleepDebt,
      'sleepSurplus': sleepSurplus,
    };
  }

  Map<String, double> _calculateDayStats(AppState appState) {
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final dayStats = <String, List<double>>{};
    
    // Initialize all days
    for (final day in weekdays) {
      dayStats[day] = [];
    }
    
    // Collect sleep data by day of week for the last 30 days
    final now = DateTime.now();
    final startDate = now.subtract(const Duration(days: 30));
    
    for (int i = 0; i < 30; i++) {
      final date = startDate.add(Duration(days: i));
      final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final weekday = weekdays[date.weekday - 1];
      final hours = appState.sleepByDate[dateKey] ?? 0.0;
      
      if (hours > 0) {
        dayStats[weekday]!.add(hours);
      }
    }
    
    // Calculate average for each day
    final avgStats = <String, double>{};
    for (final entry in dayStats.entries) {
      if (entry.value.isNotEmpty) {
        avgStats[entry.key] = entry.value.reduce((a, b) => a + b) / entry.value.length;
      } else {
        avgStats[entry.key] = 0.0;
      }
    }
    
    return avgStats;
  }

  int _calculateSleepStreak(AppState appState) {
    final now = DateTime.now();
    final targetHours = appState.dailySleepRequirement;
    int streak = 0;
    
    // Check backwards from today
    for (int i = 0; i < 30; i++) {
      final date = now.subtract(Duration(days: i));
      final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final hours = appState.sleepByDate[dateKey] ?? 0.0;
      
      if (hours >= targetHours) {
        streak++;
      } else if (i > 0) {
        // If it's not today and target not met, break the streak
        break;
      }
    }
    
    return streak;
  }
}
