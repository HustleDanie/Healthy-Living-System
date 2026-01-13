class FitnessService {
  /// Returns a dummy weekly plan based on preferences
  /// Map<String, List<String>> keys: 'Mon','Tue','Wed','Thu','Fri','Sat','Sun'
  static Map<String, List<String>> generateRoutine({
    required String trainingType,        // Athlete/Performance, General Health, Elderly/Light, Rehab-friendly
    required String level,               // Beginner/Intermediate/Advanced
    required int timePerDayMins,         // 10..60
    required int daysPerWeek,            // 2..6
    required String equipment,           // None/Bands/Dumbbells/Gym/Bodyweight
    required List<String> focus,         // Strength/Cardio/Mobility/Weight loss
  }) {
    // 1) Derive a base template from level + equipment
    final baseExercises = _getBaseExercises(level, equipment);
    
    // 2) Bias selections by focus
    final focusedExercises = _applyFocusBias(baseExercises, focus);
    
    // 3) Fill only 'daysPerWeek' days; leave the rest as 'Rest' day
    final workoutDays = _selectWorkoutDays(daysPerWeek);
    
    // 4) Generate daily routines
    final weeklyPlan = <String, List<String>>{};
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    
    for (final day in weekdays) {
      if (workoutDays.contains(day)) {
        weeklyPlan[day] = _generateDailyRoutine(
          focusedExercises, 
          timePerDayMins, 
          trainingType,
          day,
        );
      } else {
        weeklyPlan[day] = ['Rest Day'];
      }
    }
    
    return weeklyPlan;
  }
  
  static List<String> _getBaseExercises(String level, String equipment) {
    final exercises = <String>[];
    
    // Base exercises by equipment
    switch (equipment.toLowerCase()) {
      case 'none':
      case 'bodyweight':
        exercises.addAll([
          'Push-ups',
          'Squats',
          'Lunges',
          'Plank',
          'Mountain climbers',
          'Burpees',
          'Jumping jacks',
          'High knees',
          'Wall sit',
          'Tricep dips',
        ]);
        break;
      case 'bands':
        exercises.addAll([
          'Band pull-aparts',
          'Band rows',
          'Band squats',
          'Band chest press',
          'Band bicep curls',
          'Band tricep extensions',
          'Band lateral raises',
          'Band leg curls',
        ]);
        break;
      case 'dumbbells':
        exercises.addAll([
          'Dumbbell squats',
          'Dumbbell lunges',
          'Dumbbell press',
          'Dumbbell rows',
          'Dumbbell curls',
          'Dumbbell tricep extensions',
          'Dumbbell lateral raises',
          'Dumbbell deadlifts',
        ]);
        break;
      case 'gym':
      case 'full gym access':
        exercises.addAll([
          'Barbell squats',
          'Deadlifts',
          'Bench press',
          'Overhead press',
          'Pull-ups',
          'Rows',
          'Leg press',
          'Chest flyes',
          'Lat pulldowns',
          'Shoulder press',
        ]);
        break;
    }
    
    // Adjust intensity by level
    if (level.toLowerCase() == 'beginner') {
      exercises.removeWhere((exercise) => 
        exercise.toLowerCase().contains('burpee') ||
        exercise.toLowerCase().contains('deadlift') ||
        exercise.toLowerCase().contains('pull-up'));
    }
    
    return exercises;
  }
  
  static List<String> _applyFocusBias(List<String> baseExercises, List<String> focus) {
    final biasedExercises = List<String>.from(baseExercises);
    
    for (final focusArea in focus) {
      switch (focusArea.toLowerCase()) {
        case 'strength':
          biasedExercises.addAll([
            'Squats',
            'Push-ups',
            'Plank',
            'Wall sit',
          ]);
          break;
        case 'cardio':
          biasedExercises.addAll([
            'Jumping jacks',
            'High knees',
            'Mountain climbers',
            'Burpees',
          ]);
          break;
        case 'mobility':
        case 'flexibility':
          biasedExercises.addAll([
            'Cat-cow stretch',
            'Hip circles',
            'Arm circles',
            'Leg swings',
          ]);
          break;
        case 'weight loss':
          biasedExercises.addAll([
            'Burpees',
            'Mountain climbers',
            'Jumping jacks',
            'High knees',
          ]);
          break;
      }
    }
    
    return biasedExercises;
  }
  
  static List<String> _selectWorkoutDays(int daysPerWeek) {
    // Prefer weekdays for consistency
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
    final weekends = ['Sat', 'Sun'];
    
    if (daysPerWeek <= weekdays.length) {
      return weekdays.take(daysPerWeek).toList();
    } else {
      final selectedDays = List<String>.from(weekdays);
      final remainingDays = daysPerWeek - weekdays.length;
      selectedDays.addAll(weekends.take(remainingDays));
      return selectedDays;
    }
  }
  
  static List<String> _generateDailyRoutine(
    List<String> exercises, 
    int timePerDayMins, 
    String trainingType,
    String day,
  ) {
    final routine = <String>[];
    
    // Add warm-up
    routine.add('Warm-up: 5 min light movement');
    
    // Calculate exercise time (subtract warm-up and cooldown)
    final exerciseTime = timePerDayMins - 10; // 5 min warm-up + 5 min cooldown
    final exercisesPerDay = (exerciseTime / 8).round().clamp(3, 8); // ~8 min per exercise
    
    // Shuffle and select exercises
    final shuffledExercises = List<String>.from(exercises)..shuffle();
    final selectedExercises = shuffledExercises.take(exercisesPerDay).toList();
    
    // Add exercises with sets/reps
    for (final exercise in selectedExercises) {
      final sets = _getSetsForExercise(exercise, trainingType);
      final reps = _getRepsForExercise(exercise, trainingType);
      
      if (exercise.toLowerCase().contains('plank') || 
          exercise.toLowerCase().contains('wall sit')) {
        routine.add('$exercise: $sets x ${reps}s');
      } else {
        routine.add('$exercise: $sets x $reps');
      }
    }
    
    // Add cooldown
    routine.add('Cooldown: 5 min stretching');
    
    return routine;
  }
  
  static int _getSetsForExercise(String exercise, String trainingType) {
    if (trainingType.toLowerCase().contains('athlete') || 
        trainingType.toLowerCase().contains('performance')) {
      return 4;
    } else if (trainingType.toLowerCase().contains('elderly') || 
               trainingType.toLowerCase().contains('light') ||
               trainingType.toLowerCase().contains('rehab')) {
      return 2;
    } else {
      return 3; // General Health
    }
  }
  
  static int _getRepsForExercise(String exercise, String trainingType) {
    if (exercise.toLowerCase().contains('plank') || 
        exercise.toLowerCase().contains('wall sit')) {
      if (trainingType.toLowerCase().contains('elderly') || 
          trainingType.toLowerCase().contains('light') ||
          trainingType.toLowerCase().contains('rehab')) {
        return 20; // 20 seconds
      } else {
        return 30; // 30 seconds
      }
    }
    
    if (trainingType.toLowerCase().contains('athlete') || 
        trainingType.toLowerCase().contains('performance')) {
      return 15;
    } else if (trainingType.toLowerCase().contains('elderly') || 
               trainingType.toLowerCase().contains('light') ||
               trainingType.toLowerCase().contains('rehab')) {
      return 8;
    } else {
      return 12; // General Health
    }
  }
}
