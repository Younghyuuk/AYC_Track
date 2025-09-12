class Workout {
  final String date;
  final String split;
  final List<Exercise> exercises;

  Workout({
    required this.date,
    required this.split,
    required this.exercises,
  });

  Map<String, dynamic> toJson() => {
    'date': date,
    'split': split,
    'exercises': exercises.map((e) => e.toJson()).toList(),
  };

  static Workout fromJson(Map<String, dynamic> json) => Workout(
    date: json['date'],
    split: json['split'],
    exercises: (json['exercises'] as List)
        .map((e) => Exercise.fromJson(e))
        .toList(),
  );
}

class Exercise {
  final String name;
  final int sets;
  final int reps;
  final String targetMuscle; // e.g. "Chest", "Back"

  Exercise({
    required this.name,
    required this.sets,
    required this.reps,
    required this.targetMuscle,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'sets': sets,
    'reps': reps,
    'targetMuscle': targetMuscle,
  };

  static Exercise fromJson(Map<String, dynamic> json) => Exercise(
    name: json['name'],
    sets: json['sets'],
    reps: json['reps'],
    targetMuscle: json['targetMuscle'],
  );
}
