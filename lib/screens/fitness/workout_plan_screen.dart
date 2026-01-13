import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../services/openai_service.dart';

class WorkoutPlanScreen extends StatefulWidget {
  const WorkoutPlanScreen({super.key});

  @override
  State<WorkoutPlanScreen> createState() => _WorkoutPlanScreenState();
}

class _WorkoutPlanScreenState extends State<WorkoutPlanScreen> {
  bool _isLoading = false;
  Map<String, dynamic>? _workoutPlan;
  String _today = _getCurrentWeekday();
  final OpenAIService _openAIService = OpenAIService();

  static String _getCurrentWeekday() {
    final weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return weekdays[DateTime.now().weekday - 1];
  }

  @override
  void initState() {
    super.initState();
    // Load existing plan from AppState or generate new one if empty
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appState = Provider.of<AppState>(context, listen: false);
      _loadExistingPlan(appState);
    });
  }

  void _loadExistingPlan(AppState appState) {
    // Check if there's an existing workout plan in AppState
    if (appState.weeklyWorkoutPlan.isNotEmpty) {
      // Convert AppState format back to display format
      final Map<String, dynamic> plan = {};
      final weekdayMap = {
        'Mon': 'Monday',
        'Tue': 'Tuesday',
        'Wed': 'Wednesday',
        'Thu': 'Thursday',
        'Fri': 'Friday',
        'Sat': 'Saturday',
        'Sun': 'Sunday',
      };
      
      appState.weeklyWorkoutPlan.forEach((shortDay, exercises) {
        final fullDay = weekdayMap[shortDay] ?? shortDay;
        if (exercises.isNotEmpty && exercises[0] == 'Rest Day') {
          plan[fullDay] = {'rest': true, 'exercises': []};
        } else {
          // Convert exercise names back to exercise objects with default values
          final exerciseList = exercises.map((name) => {
            'name': name,
            'sets': 3, // Default sets
            'reps': 10, // Default reps
            'equipment': appState.equipment,
            'type': 'General',
          }).toList();
          plan[fullDay] = {'rest': false, 'exercises': exerciseList};
        }
      });
      
      setState(() {
        _workoutPlan = plan;
      });
    } else if (_workoutPlan == null) {
      // Only generate new plan if there's no existing plan
      _generateAIPlan(appState);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF1565C0)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Workout Plan',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined, color: Color(0xFF1565C0)),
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
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey[100]!),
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
                                color: const Color(0xFF1565C0).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.fitness_center_outlined,
                                color: Color(0xFF1565C0),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Weekly Workout Plan',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Your AI-powered fitness routine',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Loading state
                  if (_isLoading) ...[
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey[100]!),
                      ),
                      child: Column(
                        children: [
                          const CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1565C0)),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Generating your workout plan...',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ]
                  // No plan state
                  else if (_workoutPlan == null) ...[
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey[100]!),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1565C0).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.fitness_center_outlined,
                              size: 32,
                              color: Color(0xFF1565C0),
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'No plan yet',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Generate your personalized workout plan',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: () => _generateAIPlan(appState),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1565C0),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Generate Workout Plan',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ]
                  // Plan display state
                  else ...[
                    // Weekly Plan View
                    _buildWeeklyPlanView(appState),
                    
                    const SizedBox(height: 32),
                    
                    // Regenerate button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () => _generateAIPlan(appState),
                        icon: const Icon(Icons.refresh_outlined),
                        label: const Text('Regenerate Plan'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[600],
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                  
                  const SizedBox(height: 16), // Bottom padding
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildWeeklyPlanView(AppState appState) {
    final weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Weekly Plan",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ...weekdays.map((day) => _buildDayCard(day)).toList(),
      ],
    );
  }

  Widget _buildDayCard(String day) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        final dayData = _workoutPlan?[day];
        final isToday = day == _today;
        final isRestDay = dayData?['rest'] == true;
        final exercises = dayData?['exercises'] as List<dynamic>? ?? [];
        
        // Check if this day's workout is completed
        final now = DateTime.now();
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        final weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
        final dayIndex = weekdays.indexOf(day);
        final dayDate = startOfWeek.add(Duration(days: dayIndex));
        final dateKey = '${dayDate.year}-${dayDate.month.toString().padLeft(2, '0')}-${dayDate.day.toString().padLeft(2, '0')}';
        final isCompleted = appState.workoutDoneByDate[dateKey] == true;
        
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isToday ? const Color(0xFF1565C0) : (isCompleted ? Colors.green : Colors.grey[200]!),
              width: isToday ? 2 : (isCompleted ? 2 : 1),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      day,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isToday ? const Color(0xFF1565C0) : Colors.black,
                      ),
                    ),
                    if (isToday) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1565C0),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Today',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    if (isCompleted) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle, color: Colors.white, size: 14),
                            SizedBox(width: 4),
                            Text(
                              'Completed',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                if (isRestDay)
                  _buildRestDayCard()
                else
                  _buildExercisesList(exercises),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRestDayCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey[200]!,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.hotel_outlined,
              color: Colors.grey[600],
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'Rest Day - Recovery is important!',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExercisesList(List<dynamic> exercises) {
    return Column(
      children: exercises.map((exercise) => _buildExerciseCard(exercise)).toList(),
    );
  }

  Widget _buildExerciseCard(Map<String, dynamic> exercise) {
    final name = exercise['name'] ?? 'Unknown Exercise';
    final sets = exercise['sets'] ?? 0;
    final reps = exercise['reps'] ?? 0;
    final equipment = exercise['equipment'] ?? '';
    final type = exercise['type'] ?? 'General';
    
    IconData icon;
    Color color;
    
    switch (type.toLowerCase()) {
      case 'strength':
        icon = Icons.fitness_center;
        color = const Color(0xFF1565C0);
        break;
      case 'cardio':
        icon = Icons.directions_run;
        color = Colors.orange;
        break;
      case 'flexibility':
        icon = Icons.self_improvement;
        color = Colors.green;
        break;
      default:
        icon = Icons.favorite;
        color = Colors.purple;
    }
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey[200]!,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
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
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$sets sets × $reps reps',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                if (equipment.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Equipment: $equipment',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _generateAIPlan(AppState appState) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final preferences = {
        'trainingType': appState.trainingType,
        'level': appState.level,
        'timePerDayMins': appState.timePerDayMins,
        'daysPerWeek': appState.daysPerWeek,
        'equipment': appState.equipment,
        'fitnessFocus': appState.fitnessFocus,
      };

      final plan = await _openAIService.generateWorkoutPlan(preferences);
      
      setState(() {
        _workoutPlan = plan;
        _isLoading = false;
      });

      // Save the workout plan to AppState
      // Convert the plan format to AppState format (Map<String, List<String>>)
      final Map<String, List<String>> weeklyPlan = {};
      final weekdayMap = {
        'Monday': 'Mon',
        'Tuesday': 'Tue',
        'Wednesday': 'Wed',
        'Thursday': 'Thu',
        'Friday': 'Fri',
        'Saturday': 'Sat',
        'Sunday': 'Sun',
      };
      
      plan.forEach((day, dayData) {
        final shortDay = weekdayMap[day] ?? day;
        if (dayData is Map<String, dynamic>) {
          if (dayData['rest'] == true) {
            weeklyPlan[shortDay] = ['Rest Day'];
          } else {
            final exercises = dayData['exercises'] as List<dynamic>? ?? [];
            weeklyPlan[shortDay] = exercises
                .map((e) => e is Map ? (e['name'] ?? '').toString() : e.toString())
                .where((name) => name.isNotEmpty)
                .toList();
          }
        }
      });
      
      // Save to AppState
      appState.setWeeklyWorkoutPlan(weeklyPlan);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('AI workout plan generated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error generating plan: ${e.toString()}'),
          backgroundColor: const Color(0xFF1565C0),
        ),
      );
    }
  }
}