import 'package:material_ui/material_ui.dart';

import '../../../app/theme/colors.dart';
import '../models/workout.dart';
import '../models/workout_exercise.dart';

import 'package:provider/provider.dart';

import '../viewModel/myworkouts_view_model.dart';

class AddWorkoutView extends StatefulWidget {
  final Workout? workout;
  const AddWorkoutView({super.key, this.workout});
  @override
  State<AddWorkoutView> createState() => _AddWorkoutViewState();
}

class _AddWorkoutViewState extends State<AddWorkoutView> {
  final _formKey = GlobalKey<FormState>();
  final _exerciseFormKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final durationController = TextEditingController();
  final equipmentController = TextEditingController();
  final exerciseNameController = TextEditingController();
  final exerciseDescriptionController = TextEditingController();
  final setsController = TextEditingController();
  final repetitionsController = TextEditingController();
  final exerciseDurationController = TextEditingController();
  final restController = TextEditingController(text: '30');
  WorkoutCategory selectedCategory = WorkoutCategory.cardio;
  WorkoutDifficulty selectedDifficulty = WorkoutDifficulty.beginner;
  bool useDuration = false;
  bool _isSaving = false;
  List<WorkoutExercise> exercises = [];
  int? _editingExerciseIndex;
  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    durationController.dispose();
    equipmentController.dispose();
    exerciseNameController.dispose();
    exerciseDescriptionController.dispose();
    setsController.dispose();
    repetitionsController.dispose();
    exerciseDurationController.dispose();
    restController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.workout != null) {
      final workout = widget.workout!;
      //load workout info
      nameController.text = workout.name;
      descriptionController.text = workout.description;
      durationController.text = workout.durationMinutes.toString();
      equipmentController.text = workout.equipment.join(', ');
      selectedCategory = workout.category;
      selectedDifficulty = workout.difficulty;
      //load existing exercises
      exercises = List<WorkoutExercise>.from(workout.exercises);
      //display the first exercise in input fields
      if (exercises.isNotEmpty) {
        _editingExerciseIndex = 0;
        final exercise = exercises[0];
        exerciseNameController.text = exercise.name;
        exerciseDescriptionController.text = exercise.description;
        setsController.text = exercise.sets.toString();
        restController.text = exercise.restSeconds.toString();
        useDuration = exercise.durationSeconds != null;
        if (useDuration) {
          exerciseDurationController.text = exercise.durationSeconds.toString();
        } else {
          repetitionsController.text = exercise.repetitions.toString();
        }
      }
    }
  }

  //sdd an exercise to the workout
  void addExercise() {
    if (!_exerciseFormKey.currentState!.validate()) {
      return;
    }
    final exercise = WorkoutExercise(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: exerciseNameController.text.trim(),
      description: exerciseDescriptionController.text.trim(),
      sets: int.parse(setsController.text),
      repetitions: useDuration ? null : int.parse(repetitionsController.text),
      durationSeconds: useDuration
          ? int.parse(exerciseDurationController.text)
          : null,
      restSeconds: int.parse(restController.text),
    );
    final isEditing = _editingExerciseIndex != null;
    setState(() {
      if (isEditing) {
        exercises[_editingExerciseIndex!] = exercise;
      } else {
        exercises.add(exercise);
      }
      _editingExerciseIndex = null;
      useDuration = false;
    });
    exerciseNameController.clear();
    exerciseDescriptionController.clear();
    setsController.clear();
    repetitionsController.clear();
    exerciseDurationController.clear();
    restController.text = '30';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isEditing
              ? 'Exercise updated successfully.'
              : 'Exercise added successfully.',
        ),
      ),
    );
  }

  //remove an exercise from the workout
  void removeExercise(int index) {
    setState(() {
      exercises.removeAt(index);
    });
  }

  //load existing exercise into input fields
  void editExercise(int index) {
    final exercise = exercises[index];
    setState(() {
      _editingExerciseIndex = index;
      exerciseNameController.text = exercise.name;
      exerciseDescriptionController.text = exercise.description;
      setsController.text = exercise.sets.toString();
      restController.text = exercise.restSeconds.toString();
      useDuration = exercise.durationSeconds != null;
      repetitionsController.text = exercise.repetitions?.toString() ?? '';
      exerciseDurationController.text =
          exercise.durationSeconds?.toString() ?? '';
    });
  }

  //save the workout to the backend.

  // Save a new workout or update an existing workout.
  Future<void> saveWorkout() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (exercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one exercise.')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    // Keep the existing ID when editing
    final workout = Workout(
      id:
          widget.workout?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: nameController.text.trim(),
      description: descriptionController.text.trim(),
      category: selectedCategory,
      durationMinutes: int.parse(durationController.text),
      difficulty: selectedDifficulty,
      equipment: equipmentController.text.trim().isEmpty
          ? []
          : equipmentController.text
                .split(',')
                .map((item) => item.trim())
                .where((item) => item.isNotEmpty)
                .toList(),
      exercises: exercises,
    );
    try {
      final viewModel = context.read<MyWorkoutsViewModel>();

      bool success;

      // Check whether this is an Add or Edit operation.
      if (widget.workout != null) {
        success = await viewModel.updateWorkout(widget.workout!.id, workout);
      } else {
        success = await viewModel.addWorkout(workout);
      }
      if (!mounted) return;
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.workout != null
                  ? 'Workout updated successfully!'
                  : 'Workout saved successfully!',
            ),
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(viewModel.errorMessage ?? 'Unable to save workout.'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.workout == null ? 'Add Workout' : 'Edit Workout'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Workout Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: PulseFitColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            // Workout information form
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Workout Name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a workout name.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: descriptionController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a description.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<WorkoutCategory>(
                    initialValue: selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    items: WorkoutCategory.values.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(category.label),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          selectedCategory = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: durationController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Duration (minutes)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final duration = int.tryParse(value ?? '');
                      if (duration == null || duration <= 0) {
                        return 'Enter a valid duration.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<WorkoutDifficulty>(
                    initialValue: selectedDifficulty,
                    decoration: const InputDecoration(
                      labelText: 'Difficulty',
                      border: OutlineInputBorder(),
                    ),
                    items: WorkoutDifficulty.values.map((difficulty) {
                      return DropdownMenuItem(
                        value: difficulty,
                        child: Text(difficulty.label),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          selectedDifficulty = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: equipmentController,
                    decoration: const InputDecoration(
                      labelText: 'Equipment',
                      hintText: 'Example: Dumbbells, Yoga mat',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              'Exercises',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: PulseFitColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            // Exercise information form
            Form(
              key: _exerciseFormKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: exerciseNameController,
                    decoration: const InputDecoration(
                      labelText: 'Exercise Name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter an exercise name.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: exerciseDescriptionController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Exercise Description',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter an exercise description.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: setsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Number of Sets',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final sets = int.tryParse(value ?? '');
                      if (sets == null || sets <= 0) {
                        return 'Enter a valid number of sets.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<bool>(
                    initialValue: useDuration,
                    decoration: const InputDecoration(
                      labelText: 'Exercise Target Type',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: false,
                        child: Text('Repetitions'),
                      ),
                      DropdownMenuItem(
                        value: true,
                        child: Text('Duration (Seconds)'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          useDuration = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  if (!useDuration)
                    TextFormField(
                      controller: repetitionsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Repetitions',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final reps = int.tryParse(value ?? '');

                        if (reps == null || reps <= 0) {
                          return 'Enter valid repetitions.';
                        }
                        return null;
                      },
                    )
                  else
                    TextFormField(
                      controller: exerciseDurationController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Exercise Duration (Seconds)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final seconds = int.tryParse(value ?? '');
                        if (seconds == null || seconds <= 0) {
                          return 'Enter a valid duration.';
                        }
                        return null;
                      },
                    ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: restController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Rest Period (Seconds)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final rest = int.tryParse(value ?? '');
                      if (rest == null || rest < 0) {
                        return 'Enter a valid rest period.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: addExercise,
                      icon: const Icon(Icons.add),
                      label: Text(
                        _editingExerciseIndex != null
                            ? 'Update Exercise'
                            : 'Add Exercise',
                      ),
                    ),
                  ),
                  if (_editingExerciseIndex != null)
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _editingExerciseIndex = null;
                          useDuration = false;
                        });

                        exerciseNameController.clear();
                        exerciseDescriptionController.clear();
                        setsController.clear();
                        repetitionsController.clear();
                        exerciseDurationController.clear();
                        restController.text = '30';
                      },
                      child: const Text('Add New Exercise'),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Added Exercises',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: PulseFitColors.primary,
              ),
            ),
            const SizedBox(height: 10),
            if (exercises.isEmpty)
              const Text(
                'No exercises added yet.',
                style: TextStyle(color: PulseFitColors.textSecondary),
              )
            else
              ...List.generate(exercises.length, (index) {
                final exercise = exercises[index];
                return Card(
                  child: ListTile(
                    title: Text(exercise.name),
                    subtitle: Text(exercise.targetLabel),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => editExercise(index),
                          icon: const Icon(Icons.edit),
                        ),
                        IconButton(
                          onPressed: () => removeExercise(index),
                          icon: const Icon(
                            Icons.delete_outline,
                            color: PulseFitColors.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : saveWorkout,
                child: Text(_isSaving ? 'Saving...' : 'Save Workout'),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
