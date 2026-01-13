import 'package:flutter/material.dart';

class ExerciseDetailsModal extends StatefulWidget {
  final String day;
  final List<String> exercises;
  final bool isRestDay;
  final bool isCompleted;
  final String? dayTitle;

  const ExerciseDetailsModal({
    Key? key,
    required this.day,
    required this.exercises,
    required this.isRestDay,
    required this.isCompleted,
    this.dayTitle,
  }) : super(key: key);

  @override
  State<ExerciseDetailsModal> createState() => _ExerciseDetailsModalState();
}

class _ExerciseDetailsModalState extends State<ExerciseDetailsModal> {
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

  @override
  void dispose() {
    super.dispose();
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
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: widget.isRestDay ? Colors.grey[100] : Colors.red[50],
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: widget.isRestDay ? Colors.grey[300] : Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.isRestDay ? Icons.hotel_outlined : Icons.fitness_center,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.day} - ${widget.isRestDay ? 'Rest Day' : 'Work Day'}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        if (widget.isCompleted && !widget.isRestDay)
                          Container(
                            margin: const EdgeInsets.only(top: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'Completed',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    color: Colors.grey[600],
                  ),
                ],
              ),
            ),

            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: widget.isRestDay
                    ? _buildRestDayContent()
                    : _buildWorkoutContent(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRestDayContent() {
    return Column(
      children: [
        Icon(
          Icons.hotel_outlined,
          size: 80,
          color: Colors.grey[400],
        ),
        const SizedBox(height: 16),
        Text(
          'Rest Day',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: Colors.grey[600],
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
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.red[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red[200]!),
          ),
          child: Row(
            children: [
              Icon(Icons.lightbulb_outline, color: Colors.red[600]),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Rest is just as important as exercise for building strength and muscle!',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.red[700],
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
        Text(
          'Today\'s Exercises',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 12),
        ...widget.exercises.map((exercise) => _buildExerciseItem(exercise)),
        
        const SizedBox(height: 24),
        
        // Selected Exercise Details
        if (_selectedExercise != null) ...[
          Text(
            'Exercise Details: $_selectedExercise',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          
          // Description
          if (_isLoadingDescription)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_exerciseDescription != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Text(
                _exerciseDescription!,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                  height: 1.5,
                ),
              ),
            ),
          
          const SizedBox(height: 16),
          
          // Exercise Tips
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red[200]!),
            ),
            child: Row(
              children: [
                Icon(Icons.lightbulb_outline, color: Colors.red[600]),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Focus on proper form and controlled movements for maximum benefit and safety.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.red[700],
                      fontWeight: FontWeight.w500,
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
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.red[50] : Colors.grey[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Colors.red : Colors.grey[200]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: isSelected ? Colors.red : Colors.grey[400],
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                exercise,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? Colors.red[700] : Colors.black,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
