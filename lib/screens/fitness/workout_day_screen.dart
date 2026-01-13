import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';

class WorkoutDayScreen extends StatefulWidget {
  final String day;
  final List<String> exercises;
  final bool isRestDay;
  final bool isCompleted;
  final String? dayTitle;

  const WorkoutDayScreen({
    Key? key,
    required this.day,
    required this.exercises,
    required this.isRestDay,
    required this.isCompleted,
    this.dayTitle,
  }) : super(key: key);

  @override
  State<WorkoutDayScreen> createState() => _WorkoutDayScreenState();
}

class _WorkoutDayScreenState extends State<WorkoutDayScreen> {
  String? _selectedExercise;
  String? _exerciseDescription;
  bool _isLoadingDescription = false;

  @override
  void initState() {
    super.initState();
    if (!widget.isRestDay && widget.exercises.isNotEmpty) {
      _selectedExercise = widget.exercises.first;
      _loadExerciseDescription(_selectedExercise!);
    }
  }

  void _loadExerciseDescription(String exerciseName) {
    setState(() {
      _isLoadingDescription = true;
    });

    // Simulate AI description loading
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _exerciseDescription = _getExerciseDescription(exerciseName);
          _isLoadingDescription = false;
        });
      }
    });
  }

  String _getExerciseDescription(String exerciseName) {
    // This would normally come from AI, but for now we'll use predefined descriptions
    final descriptions = {
      'Push-ups': 'Push-ups are a fundamental bodyweight exercise that targets the chest, shoulders, and triceps. Start in a plank position, lower your body until your chest nearly touches the floor, then push back up. Keep your core tight and maintain a straight line from head to heels.',
      'Squats': 'Squats are a compound exercise that works your quadriceps, hamstrings, glutes, and core. Stand with feet shoulder-width apart, lower your body as if sitting back into a chair, then return to standing. Keep your chest up and knees tracking over your toes.',
      'Plank': 'The plank is an isometric core exercise that strengthens your abs, back, and shoulders. Hold a push-up position with your body in a straight line from head to heels. Engage your core and breathe normally while maintaining the position.',
      'Lunges': 'Lunges target your quadriceps, hamstrings, and glutes. Step forward with one leg, lowering your hips until both knees are bent at 90 degrees. Push back to the starting position and repeat with the other leg.',
      'Burpees': 'Burpees are a full-body exercise combining a squat, push-up, and jump. Start standing, drop into a squat, place hands on floor, jump feet back to plank, do a push-up, jump feet back to squat, then jump up with arms overhead.',
      'Mountain Climbers': 'Mountain climbers are a cardio exercise that works your core, shoulders, and legs. Start in a plank position, then rapidly alternate bringing your knees toward your chest, as if running in place.',
      'Jumping Jacks': 'Jumping jacks are a simple cardio exercise. Start standing, then jump while spreading your legs and raising your arms overhead. Jump again to return to the starting position.',
      'Wall Sit': 'Wall sits strengthen your quadriceps and glutes. Stand with your back against a wall, slide down until your knees are at 90 degrees, and hold the position. Keep your back flat against the wall.',
      'Tricep Dips': 'Tricep dips target your triceps and shoulders. Sit on the edge of a chair or bench, place hands beside your hips, slide forward, then lower and raise your body by bending and straightening your arms.',
    };

    return descriptions[exerciseName] ?? 'A great exercise to include in your workout routine. Focus on proper form and controlled movements for maximum benefit.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          '${widget.day} - ${widget.isRestDay ? 'Rest Day' : 'Work Day'}',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        actions: [
          if (widget.isCompleted && !widget.isRestDay)
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Completed',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: Consumer<AppState>(
        builder: (context, appState, child) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  
                  // Header Section
                  _buildHeaderSection(),
                  
                  const SizedBox(height: 32),
                  
                  // Content Section
                  widget.isRestDay ? _buildRestDayContent() : _buildWorkoutContent(),
                  
                  const SizedBox(height: 32),
                  
                  // Action Button
                  if (!widget.isRestDay) _buildActionButton(appState),
                  
                  const SizedBox(height: 40),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.black,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: widget.isRestDay ? Colors.grey[300] : Colors.black,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              widget.isRestDay ? Icons.hotel_outlined : Icons.fitness_center,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.isRestDay ? 'Rest Day' : 'Workout Day',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.isRestDay 
                    ? 'Take time to recover and let your muscles heal'
                    : '${widget.exercises.length} exercises planned for today',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRestDayContent() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.grey[300]!,
              width: 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                Icons.hotel_outlined,
                size: 80,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 24),
              const Text(
                'Rest Day',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Today is your rest day! Take time to recover and let your muscles heal. You can do light activities like walking, stretching, or gentle yoga.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[700],
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 24),
        
        Container(
          padding: const EdgeInsets.all(20),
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
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.lightbulb_outline,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Rest is just as important as exercise for building strength and muscle!',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWorkoutContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Exercise List
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.black,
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
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.list_alt,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Today\'s Exercises',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ...widget.exercises.map((exercise) => _buildExerciseItem(exercise)),
            ],
          ),
        ),
        
        const SizedBox(height: 24),
        
        // Selected Exercise Details
        if (_selectedExercise != null) ...[
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.black,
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
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.info_outline,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Exercise Details: $_selectedExercise',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                
                // Description
                if (_isLoadingDescription)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                      ),
                    ),
                  )
                else if (_exerciseDescription != null)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Text(
                      _exerciseDescription!,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[700],
                        height: 1.5,
                      ),
                    ),
                  ),
                
                const SizedBox(height: 20),
                
                // Exercise Tips
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.lightbulb_outline,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          'Focus on proper form and controlled movements for maximum benefit and safety.',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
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
    );
  }

  Widget _buildExerciseItem(String exercise) {
    final isSelected = exercise == _selectedExercise;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedExercise = exercise;
        });
        _loadExerciseDescription(exercise);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.grey[100] : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.black : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: isSelected ? Colors.black : Colors.grey[400],
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                exercise,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? Colors.black : Colors.grey[700],
                ),
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: Colors.black,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(AppState appState) {
    final isTodayWorkoutDone = appState.isTodayWorkoutDone;
    
    return Container(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isTodayWorkoutDone 
            ? null 
            : () => _logTodaysWorkout(appState),
        style: ElevatedButton.styleFrom(
          backgroundColor: isTodayWorkoutDone 
              ? Colors.grey[400] 
              : Colors.black,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: Text(
          isTodayWorkoutDone 
              ? 'Workout Completed!'
              : 'Mark Workout as Complete',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void _logTodaysWorkout(AppState appState) {
    // Check if workout has already been logged for today
    if (appState.isTodayWorkoutDone) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You have already logged your workout for today!'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    
    // Mark today's workout as completed
    appState.markWorkoutDoneForToday(true);
    
    // Show success message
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
                'Great job! Today\'s workout logged successfully.',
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
