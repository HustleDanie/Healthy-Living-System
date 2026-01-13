import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../state/app_state.dart';
import '../../services/openai_service.dart';
import '../shell/main_shell.dart';

class FitnessProgressScreen extends StatefulWidget {
  const FitnessProgressScreen({super.key});

  @override
  State<FitnessProgressScreen> createState() => _FitnessProgressScreenState();
}

class _FitnessProgressScreenState extends State<FitnessProgressScreen> {
  bool _isGeneratingDailyRoutine = false;
  String _todayRoutine = '';
  bool _todayRoutineCompleted = false;
  final OpenAIService _openAIService = OpenAIService();
  // Track which exercise demos have been clicked
  final Set<String> _clickedDemos = {};

  @override
  void initState() {
    super.initState();
    // Check if today's routine exists, if not generate it
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndGenerateTodayRoutine();
    });
  }
  
  void _checkAndGenerateTodayRoutine() {
    final appState = Provider.of<AppState>(context, listen: false);
    final todayKey = appState.todayKey;
    final existingRoutine = appState.getDailyRoutine(todayKey);
    
    // If no routine exists for today, generate it
    if (existingRoutine == null || existingRoutine.isEmpty) {
      _generateDailyRoutine();
    } else {
      // Load existing routine for today
      setState(() {
        _todayRoutine = existingRoutine;
        _clickedDemos.clear();
      });
    }
  }
  
  @override
  void didUpdateWidget(FitnessProgressScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset clicked demos if routine changes
    _clickedDemos.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Fitness Progress',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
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
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  
                  // Today's Progress Section
                  _buildTodaysProgress(appState),
                  
                  const SizedBox(height: 32),
                  
                  // Fitness Plan Section
                  _buildFitnessPlan(appState),
                  
                  const SizedBox(height: 32),
                  
                  // Today's Routine
                  _buildTodaysRoutine(appState),
                  
                  const SizedBox(height: 40),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTodaysProgress(AppState appState) {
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
                  Navigator.pushNamed(context, '/fitness_insights');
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
                  value: appState.workoutsDoneThisWeek.toString(),
                  label: 'Workouts',
                  subtitle: 'of ${appState.daysPerWeek} this week',
                ),
              ),
              Container(
                width: 1,
                height: 60,
                color: Colors.grey[300],
              ),
              Expanded(
                child: _buildMinimalMetric(
                  value: '${((appState.workoutsDoneThisWeek / appState.daysPerWeek) * 100).round()}%',
                  label: 'Completion',
                  subtitle: 'Weekly goal',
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


  Widget _buildTodaysRoutine(AppState appState) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.6,
      ),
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
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
          Container(
                  padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
                    color: const Color(0xFF1565C0),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    color: Colors.white,
              size: 18,
            ),
          ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Today's Routine",
                        style: TextStyle(
                          fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
          Text(
                      _getTodayDate(),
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
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Routine Content - Scrollable
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
            children: [
                  if (_isGeneratingDailyRoutine)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF1565C0)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Generating personalized routine...',
                style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (_todayRoutine.isNotEmpty)
                    _buildDetailedRoutineAnalysis(_todayRoutine, _todayRoutineCompleted, appState)
                  else
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.fitness_center_outlined,
                            color: Colors.grey[400],
                            size: 32,
                          ),
                          const SizedBox(height: 8),
              Text(
                            'No routine generated yet',
                style: TextStyle(
                              fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
                          const SizedBox(height: 8),
                          ElevatedButton.icon(
                            onPressed: () => _generateDailyRoutine(),
                            icon: const Icon(Icons.auto_awesome, size: 18),
                            label: const Text('Generate Routine'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1565C0),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFitnessPlan(AppState appState) {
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
                  "Fitness Plan",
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
                onTap: () => _showEditFitnessPlanModal(context, appState),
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
          _buildPlanDetail('Training Type', appState.trainingType, Icons.fitness_center),
          const SizedBox(height: 12),
          _buildPlanDetail('Fitness Level', appState.level, Icons.trending_up),
          const SizedBox(height: 12),
          _buildPlanDetail('Time per Day', '${appState.timePerDayMins} minutes', Icons.access_time),
          const SizedBox(height: 12),
          _buildPlanDetail('Days per Week', '${appState.daysPerWeek} days', Icons.calendar_today),
          const SizedBox(height: 12),
          _buildPlanDetail('Equipment', appState.equipment, Icons.sports_gymnastics),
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



  Future<void> _generateDailyRoutine() async {
    if (_isGeneratingDailyRoutine) return;
    
    final appState = Provider.of<AppState>(context, listen: false);
    final todayKey = appState.todayKey;
    
    // Check if today's routine already exists
    final existingRoutine = appState.getDailyRoutine(todayKey);
    if (existingRoutine != null && existingRoutine.isNotEmpty) {
      // Load existing routine
      setState(() {
        _todayRoutine = existingRoutine;
        _clickedDemos.clear();
      });
      return;
    }
    
    setState(() {
      _isGeneratingDailyRoutine = true;
    });

    try {
      // Check if user has a weekly workout plan
      final todayWeekday = appState.todayWeekday;
      final todayExercises = appState.weeklyWorkoutPlan[todayWeekday] ?? [];
      
      // Map short weekday to full weekday name for checking workout plan structure
      final weekdayMap = {
        'Mon': 'Monday',
        'Tue': 'Tuesday',
        'Wed': 'Wednesday',
        'Thu': 'Thursday',
        'Fri': 'Friday',
        'Sat': 'Saturday',
        'Sun': 'Sunday',
      };
      final todayFullDay = weekdayMap[todayWeekday] ?? todayWeekday;
      
      String prompt;
      
      if (todayExercises.isNotEmpty && todayExercises[0] != 'Rest Day') {
        // User has a fitness plan - generate routine based on today's planned exercises
        final exercisesList = todayExercises.join(', ');
        
        prompt = '''
        Create a detailed daily fitness routine for today (${todayFullDay}) based on the user's selected fitness plan.
        
        Today's Planned Exercises: $exercisesList
        
        User Preferences:
        - Training Type: ${appState.trainingType}
        - Level: ${appState.level}
        - Time Available: ${appState.timePerDayMins} minutes
        - Equipment: ${appState.equipment}
        - Focus: ${appState.fitnessFocus.join(', ')}
        
        Generate a detailed routine that includes:
        - All the planned exercises listed above
        - Specific sets, reps, and rest periods for each exercise
        - Format: "Exercise Name: X sets × Y reps (Z min rest)"
        - Total time should be approximately ${appState.timePerDayMins} minutes
        - Ensure exercises are appropriate for ${appState.level} level
        - Use ${appState.equipment} equipment
        
        Response format:
        **WORKOUT DAY**
        
        [Detailed routine with all exercises in bullet points]
        
        Keep response under 200 words. Be specific with sets, reps, and rest times.
        ''';
      } else {
        // No plan or rest day - use general preferences
        final preferences = {
          'trainingType': appState.trainingType,
          'level': appState.level,
          'timePerDayMins': appState.timePerDayMins,
          'daysPerWeek': appState.daysPerWeek,
          'equipment': appState.equipment,
          'fitnessFocus': appState.fitnessFocus,
          'todayWeekday': todayWeekday,
        };
        
        // Get weekly completion data for AI to determine rest/work days
        final weeklyData = _getWeeklyCompletionData(appState);
        
        prompt = '''
        Create a precise, concise daily fitness routine for today (${todayWeekday}):
        
        User: ${preferences['trainingType']}, ${preferences['level']}, ${preferences['timePerDayMins']}min, ${preferences['equipment']}, ${preferences['fitnessFocus']}
        
        Weekly Progress:
        $weeklyData
        
        Determine: Workout day or Rest day?
        
        If WORKOUT DAY:
        - 3-5 exercises max
        - Format: "Exercise Name: X sets × Y reps (Z min rest)"
        - Total time: ${preferences['timePerDayMins']} minutes
        
        If REST DAY:
        - 2-3 light activities
        - Format: "Activity: X minutes"
        - Recovery focus
        
        Response format:
        **WORKOUT DAY** or **REST DAY**
        
        [Brief routine in bullet points]
        
        Keep response under 150 words. Be direct and actionable.
        ''';
      }
      
      final response = await _openAIService.generateResponse(prompt);
      
      if (response.isNotEmpty) {
        setState(() {
          _todayRoutine = response.trim();
          _todayRoutineCompleted = false;
          // Reset clicked demos when new routine is generated
          _clickedDemos.clear();
        });
        
        // Save the routine to AppState for weekly tracking
        _saveDailyRoutine(appState, response.trim());
      }
    } catch (e) {
      print('Error generating daily routine: $e');
      setState(() {
        _todayRoutine = 'Unable to generate routine. Please try again.';
      });
    } finally {
      setState(() {
        _isGeneratingDailyRoutine = false;
      });
    }
  }

  String _getWeeklyCompletionData(AppState appState) {
    final now = DateTime.now();
    final weekdaysFull = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    
    String weeklyData = '';
    
    for (int i = 0; i < 7; i++) {
      final date = now.subtract(Duration(days: i));
      final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final weekdayFull = weekdaysFull[date.weekday - 1];
      
      final isCompleted = appState.workoutDoneByDate[dateKey] ?? false;
      final isToday = i == 0;
      
      weeklyData += '- $weekdayFull (${date.day}/${date.month}): ${isCompleted ? 'Workout completed' : 'No workout'}${isToday ? ' [TODAY]' : ''}\n';
    }
    
    return weeklyData;
  }

  void _saveDailyRoutine(AppState appState, String routine) {
    final now = DateTime.now();
    final dateKey = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    
    // Save routine to AppState for tracking
    appState.setDailyRoutine(dateKey, routine);
  }


  Widget _buildDetailedRoutineAnalysis(String routine, bool isCompleted, AppState appState) {
    // Parse the routine to extract structured information
    final routineData = _parseRoutineData(routine);
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCompleted ? Colors.grey[100] : Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
            border: Border.all(
          color: isCompleted ? Colors.grey[400]! : Colors.grey[300]!,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Routine Type Header
          _buildRoutineTypeHeader(routineData['type'] ?? 'Workout Day'),
          
          const SizedBox(height: 12),
          
          // Main Routine Content
          _buildRoutineContent(routineData),
        ],
      ),
    );
  }

  Widget _buildRoutineTypeHeader(String type) {
    final isWorkoutDay = type.toLowerCase().contains('workout');
    final isRestDay = type.toLowerCase().contains('rest');
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isWorkoutDay 
            ? Colors.blue.withValues(alpha: 0.1)
            : isRestDay 
                ? Colors.green.withValues(alpha: 0.1)
                : Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isWorkoutDay 
              ? Colors.blue.withValues(alpha: 0.3)
              : isRestDay 
                  ? Colors.green.withValues(alpha: 0.3)
                  : Colors.orange.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
          Icon(
            isWorkoutDay 
                ? Icons.fitness_center
                : isRestDay 
                    ? Icons.spa
                    : Icons.schedule,
            color: isWorkoutDay 
                ? Colors.blue[700]
                : isRestDay 
                    ? Colors.green[700]
                    : Colors.orange[700],
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            type,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isWorkoutDay 
                  ? Colors.blue[700]
                  : isRestDay 
                      ? Colors.green[700]
                      : Colors.orange[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoutineContent(Map<String, dynamic> routineData) {
    final exercises = routineData['exercises'] as List<Map<String, dynamic>>? ?? [];
    final activities = routineData['activities'] as List<Map<String, dynamic>>? ?? [];
    final duration = routineData['duration'];
    final focus = routineData['focus'];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Duration and Focus
        if (duration != null || focus != null) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (duration != null)
                _buildInfoChip('Duration', duration, Icons.access_time, Colors.blue),
              if (focus != null)
                _buildInfoChip('Focus', focus, Icons.flag, Colors.purple),
            ],
          ),
          const SizedBox(height: 8),
        ],
        
        // Exercises or Activities
        if (exercises.isNotEmpty) ...[
          Text(
            'Exercises',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 6),
          ...exercises.map((exercise) => _buildExerciseCard(exercise)),
        ] else if (activities.isNotEmpty) ...[
          Text(
            'Activities',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 6),
          ...activities.map((activity) => _buildActivityCard(activity)),
        ],
        
        // Additional Notes
        if (routineData['notes'] != null) ...[
          const SizedBox(height: 8),
              Container(
            padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.amber.withValues(alpha: 0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  color: Colors.amber[700],
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                child: Text(
                    routineData['notes'],
                  style: TextStyle(
                      fontSize: 14,
                      color: Colors.amber[800],
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildInfoChip(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              '$label: $value',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseCard(Map<String, dynamic> exercise) {
    final exerciseName = exercise['name'] ?? 'Exercise';
    final isDemoClicked = _clickedDemos.contains(exerciseName);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDemoClicked 
              ? const Color(0xFF1565C0).withValues(alpha: 0.5)
              : Colors.grey[300]!,
          width: isDemoClicked ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Icon(
                  Icons.fitness_center,
                  size: 14,
                  color: Colors.blue[700],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  exerciseName,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
              if (isDemoClicked)
                Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    color: Color(0xFF1565C0),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 12,
                  ),
                ),
            ],
          ),
          if (exercise['sets'] != null || exercise['reps'] != null || exercise['duration'] != null) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                if (exercise['sets'] != null)
                  _buildMiniChip('Sets', exercise['sets'], Colors.blue),
                if (exercise['reps'] != null)
                  _buildMiniChip('Reps', exercise['reps'], Colors.green),
                if (exercise['duration'] != null)
                  _buildMiniChip('Time', exercise['duration'], Colors.orange),
              ],
            ),
          ],
          const SizedBox(height: 8),
          // Watch Demo Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _openExerciseVideo(exerciseName),
              icon: Icon(
                isDemoClicked ? Icons.check_circle : Icons.play_circle_outline,
                size: 18,
              ),
              label: Text(
                isDemoClicked ? 'Demo Watched' : 'Watch Demo',
                style: TextStyle(fontSize: 13),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: isDemoClicked 
                    ? Colors.grey[600]
                    : const Color(0xFF1565C0),
                side: BorderSide(
                  color: isDemoClicked 
                      ? Colors.grey[300]!
                      : const Color(0xFF1565C0),
                  width: 1,
                ),
                padding: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Future<void> _openExerciseVideo(String exerciseName) async {
    // Mark this demo as clicked
    setState(() {
      _clickedDemos.add(exerciseName);
    });
    
    // Create YouTube search URL for the exercise
    final searchQuery = Uri.encodeComponent('$exerciseName exercise tutorial how to');
    final youtubeUrl = Uri.parse('https://www.youtube.com/results?search_query=$searchQuery');
    
    try {
      // Try to launch the URL directly without checking canLaunchUrl first
      // This works better on Android 11+
      final launched = await launchUrl(
        youtubeUrl,
        mode: LaunchMode.externalApplication,
      );
      
      if (!launched) {
        // If launch failed, try with platformDefault mode
        await launchUrl(
          youtubeUrl,
          mode: LaunchMode.platformDefault,
        );
      }
      
      // Check if all demos have been clicked
      _checkAndAutoMarkWorkout();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open YouTube. Please make sure you have a browser or YouTube app installed.'),
            backgroundColor: const Color(0xFF1565C0),
            duration: const Duration(seconds: 3),
          ),
        );
      }
      print('Error opening YouTube: $e');
    }
  }
  
  void _checkAndAutoMarkWorkout() {
    // Get the current routine data to find all exercises
    final routineData = _parseRoutineData(_todayRoutine);
    final exercises = routineData['exercises'] as List<Map<String, dynamic>>? ?? [];
    
    // Only check if it's a workout day (has exercises)
    if (exercises.isEmpty) return;
    
    // Get all exercise names
    final allExerciseNames = exercises
        .map((e) => (e['name'] ?? 'Exercise').toString())
        .where((name) => name.isNotEmpty && name != 'Exercise')
        .toSet();
    
    // Check if all exercises have been clicked
    if (allExerciseNames.isNotEmpty && 
        allExerciseNames.every((name) => _clickedDemos.contains(name))) {
      // All demos clicked - automatically mark workout as done
      final appState = Provider.of<AppState>(context, listen: false);
      
      // Only mark if not already done
      if (!appState.isTodayWorkoutDone) {
        appState.markWorkoutDoneForToday(true);
        
        // Generate tomorrow's routine now that today's workout is complete
        _generateTomorrowRoutine(appState);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Great! All exercise demos watched. Workout automatically logged!',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              backgroundColor: const Color(0xFF1565C0),
              duration: const Duration(seconds: 3),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          );
        }
      }
    }
  }
  
  Future<void> _generateTomorrowRoutine(AppState appState) async {
    try {
      // Calculate tomorrow's date
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final tomorrowKey = '${tomorrow.year}-${tomorrow.month.toString().padLeft(2, '0')}-${tomorrow.day.toString().padLeft(2, '0')}';
      
      // Check if tomorrow's routine already exists
      final existingTomorrowRoutine = appState.getDailyRoutine(tomorrowKey);
      if (existingTomorrowRoutine != null && existingTomorrowRoutine.isNotEmpty) {
        // Tomorrow's routine already exists, skip generation
        return;
      }
      
      // Get tomorrow's weekday
      final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      final tomorrowWeekday = weekdays[tomorrow.weekday - 1];
      
      // Check if user has a weekly workout plan for tomorrow
      final tomorrowExercises = appState.weeklyWorkoutPlan[tomorrowWeekday] ?? [];
      
      String prompt;
      
      if (tomorrowExercises.isNotEmpty && tomorrowExercises[0] != 'Rest Day') {
        // User has a fitness plan - generate routine based on tomorrow's planned exercises
        final exercisesList = tomorrowExercises.join(', ');
        final weekdayMap = {
          'Mon': 'Monday',
          'Tue': 'Tuesday',
          'Wed': 'Wednesday',
          'Thu': 'Thursday',
          'Fri': 'Friday',
          'Sat': 'Saturday',
          'Sun': 'Sunday',
        };
        final tomorrowFullDay = weekdayMap[tomorrowWeekday] ?? tomorrowWeekday;
        
        prompt = '''
        Create a detailed daily fitness routine for tomorrow (${tomorrowFullDay}) based on the user's selected fitness plan.
        
        Tomorrow's Planned Exercises: $exercisesList
        
        User Preferences:
        - Training Type: ${appState.trainingType}
        - Level: ${appState.level}
        - Time Available: ${appState.timePerDayMins} minutes
        - Equipment: ${appState.equipment}
        - Focus: ${appState.fitnessFocus.join(', ')}
        
        Generate a detailed routine that includes:
        - All the planned exercises listed above
        - Specific sets, reps, and rest periods for each exercise
        - Format: "Exercise Name: X sets × Y reps (Z min rest)"
        - Total time should be approximately ${appState.timePerDayMins} minutes
        - Ensure exercises are appropriate for ${appState.level} level
        - Use ${appState.equipment} equipment
        
        Response format:
        **WORKOUT DAY**
        
        [Detailed routine with all exercises in bullet points]
        
        Keep response under 200 words. Be specific with sets, reps, and rest times.
        ''';
      } else {
        // No plan or rest day - use general preferences
        final preferences = {
          'trainingType': appState.trainingType,
          'level': appState.level,
          'timePerDayMins': appState.timePerDayMins,
          'daysPerWeek': appState.daysPerWeek,
          'equipment': appState.equipment,
          'fitnessFocus': appState.fitnessFocus,
          'todayWeekday': tomorrowWeekday,
        };
        
        prompt = '''
        Create a precise, concise daily fitness routine for tomorrow (${tomorrowWeekday}):
        
        User: ${preferences['trainingType']}, ${preferences['level']}, ${preferences['timePerDayMins']}min, ${preferences['equipment']}, ${preferences['fitnessFocus']}
        
        Determine: Workout day or Rest day?
        
        If WORKOUT DAY:
        - 3-5 exercises max
        - Format: "Exercise Name: X sets × Y reps (Z min rest)"
        - Total time: ${preferences['timePerDayMins']} minutes
        
        If REST DAY:
        - 2-3 light activities
        - Format: "Activity: X minutes"
        - Recovery focus
        
        Response format:
        **WORKOUT DAY** or **REST DAY**
        
        [Brief routine in bullet points]
        
        Keep response under 150 words. Be direct and actionable.
        ''';
      }
      
      final response = await _openAIService.generateResponse(prompt);
      
      if (response.isNotEmpty) {
        // Save tomorrow's routine to AppState
        appState.setDailyRoutine(tomorrowKey, response.trim());
        print('✅ Tomorrow\'s routine generated and saved');
      }
    } catch (e) {
      print('⚠️ Error generating tomorrow\'s routine: $e');
      // Silently fail - this is a background operation
    }
  }

  Widget _buildActivityCard(Map<String, dynamic> activity) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
            ),
            child: Icon(
              Icons.spa,
              size: 14,
              color: Colors.green[700],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              activity['name'] ?? 'Activity',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
          if (activity['duration'] != null) ...[
            _buildMiniChip('Time', activity['duration'], Colors.green),
          ],
        ],
      ),
    );
  }

  Widget _buildMiniChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }


  Map<String, dynamic> _parseRoutineData(String routine) {
    // Parse the AI routine response to extract structured data
    final lines = routine.split('\n').where((line) => line.trim().isNotEmpty).toList();
    
    String type = 'Workout Day';
    String? duration;
    String? focus;
    List<Map<String, dynamic>> exercises = [];
    List<Map<String, dynamic>> activities = [];
    String? notes;
    
    // Check if it's a rest day
    if (routine.toLowerCase().contains('rest day')) {
      type = 'Rest Day';
    }
    
    // Parse exercises and activities
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      
      // Skip headers and empty lines
      if (line.startsWith('**') || line.startsWith('[') || line.isEmpty) {
        continue;
      }
      
      // Look for exercise patterns
      if (line.contains(':') && (line.contains('sets') || line.contains('reps') || line.contains('min'))) {
        final parts = line.split(':');
        if (parts.length >= 2) {
          final name = parts[0].trim();
          final details = parts[1].trim();
          
          // Extract sets, reps, duration
          String? sets, reps, duration;
          if (details.contains('×')) {
            final setRepParts = details.split('×');
            if (setRepParts.length >= 2) {
              sets = setRepParts[0].trim();
              reps = setRepParts[1].split('(')[0].trim();
              if (details.contains('(') && details.contains('min')) {
                final timeMatch = RegExp(r'\((\d+)\s*min').firstMatch(details);
                if (timeMatch != null) {
                  duration = '${timeMatch.group(1)} min';
                }
              }
            }
          } else if (details.contains('min')) {
            final timeMatch = RegExp(r'(\d+)\s*min').firstMatch(details);
            if (timeMatch != null) {
              duration = '${timeMatch.group(1)} min';
            }
          }
          
          exercises.add({
            'name': name,
            'sets': sets,
            'reps': reps,
            'duration': duration,
          });
        }
      } else if (line.contains('min') && !line.contains(':')) {
        // Activity with duration
        final timeMatch = RegExp(r'(\d+)\s*min').firstMatch(line);
        if (timeMatch != null) {
          final activityName = line.replaceAll(RegExp(r'\d+\s*min'), '').trim();
          activities.add({
            'name': activityName,
            'duration': '${timeMatch.group(1)} min',
          });
        }
      } else if (line.length > 20 && !line.contains('**')) {
        // General notes or tips
        if (notes == null) {
          notes = line;
        } else {
          notes += ' $line';
        }
      }
    }
    
    // Extract duration and focus from the routine
    if (routine.contains('Total time') || routine.contains('minutes')) {
      final timeMatch = RegExp(r'(\d+)\s*minutes?').firstMatch(routine);
      if (timeMatch != null) {
        duration = '${timeMatch.group(1)} min';
      }
    }
    
    if (routine.contains('focus') || routine.contains('Focus')) {
      final focusMatch = RegExp(r'[Ff]ocus[:\s]+([^.\n]+)').firstMatch(routine);
      if (focusMatch != null) {
        focus = focusMatch.group(1)?.trim();
      }
    }
    
    return {
      'type': type,
      'duration': duration,
      'focus': focus,
      'exercises': exercises,
      'activities': activities,
      'notes': notes,
    };
  }

  String _getTodayDate() {
    final now = DateTime.now();
    final weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    
    return '${weekdays[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }

  void _showEditFitnessPlanModal(BuildContext context, AppState appState) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditFitnessPlanModal(appState: appState),
    );
  }
}

class EditFitnessPlanModal extends StatefulWidget {
  final AppState appState;

  const EditFitnessPlanModal({super.key, required this.appState});

  @override
  State<EditFitnessPlanModal> createState() => _EditFitnessPlanModalState();
}

class _EditFitnessPlanModalState extends State<EditFitnessPlanModal> {
  String _selectedTrainingType = 'Strength Training';
  String _selectedLevel = 'Beginner';
  String _selectedTimePerDay = '30';
  String _selectedDaysPerWeek = '3';
  String _selectedEquipment = 'Basic';

  @override
  void initState() {
    super.initState();
    // Initialize with current values from AppState
    _selectedTrainingType = widget.appState.trainingType;
    _selectedLevel = widget.appState.level;
    _selectedTimePerDay = widget.appState.timePerDayMins.toString();
    _selectedDaysPerWeek = widget.appState.daysPerWeek.toString();
    _selectedEquipment = widget.appState.equipment;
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
                  'Edit Fitness Plan',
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
          
          // Form content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Training Preferences'),
                  const SizedBox(height: 16),
                  
                  _buildDropdownField(
                    label: 'Training Type',
                    value: _selectedTrainingType,
                    items: ['Strength Training', 'Cardio', 'HIIT', 'Yoga', 'Pilates', 'Mixed', 'Moderate'],
                    onChanged: (value) {
                      setState(() {
                        _selectedTrainingType = value!;
                      });
                    },
                  ),
                  
                  const SizedBox(height: 16),
                  
                  _buildDropdownField(
                    label: 'Fitness Level',
                    value: _selectedLevel,
                    items: ['Beginner', 'Intermediate', 'Advanced', 'Moderate'],
                    onChanged: (value) {
                      setState(() {
                        _selectedLevel = value!;
                      });
                    },
                  ),
                  
                  const SizedBox(height: 16),
                  
                  Row(
                    children: [
                      Expanded(
                        child: _buildDropdownField(
                          label: 'Time (mins)',
                          value: _selectedTimePerDay,
                          items: ['15', '30', '45', '60', '90'],
                          onChanged: (value) {
                            setState(() {
                              _selectedTimePerDay = value!;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildDropdownField(
                          label: 'Days/Week',
                          value: _selectedDaysPerWeek,
                          items: ['2', '3', '4', '5', '6', '7'],
                          onChanged: (value) {
                            setState(() {
                              _selectedDaysPerWeek = value!;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  _buildDropdownField(
                    label: 'Available Equipment',
                    value: _selectedEquipment,
                    items: ['Basic', 'Gym', 'Home Gym', 'No Equipment', 'Bodyweight', 'Full Gym'],
                    onChanged: (value) {
                      setState(() {
                        _selectedEquipment = value!;
                      });
                    },
                  ),
                  
                  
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


  void _savePlan() {
    // Update AppState with new values
    widget.appState.setTrainingType(_selectedTrainingType);
    widget.appState.setLevel(_selectedLevel);
    widget.appState.setTimePerDayMins(int.parse(_selectedTimePerDay));
    widget.appState.setDaysPerWeek(int.parse(_selectedDaysPerWeek));
    widget.appState.setEquipment(_selectedEquipment);
    
    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: const Text('Fitness plan updated successfully!'),
        backgroundColor: const Color(0xFF1565C0),
      ),
    );
    
    // Close modal
    Navigator.pop(context);
  }
}