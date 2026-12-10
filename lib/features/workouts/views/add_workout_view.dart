import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/colors.dart';
import '../models/workout.dart';
import '../models/workout_exercise.dart';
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
  void initState() {
    super.initState();
    if (widget.workout != null) {
      final workout = widget.workout!;
      nameController.text = workout.name;
      descriptionController.text = workout.description;
      durationController.text = workout.durationMinutes.toString();
      equipmentController.text = workout.equipment.join(', ');
      selectedCategory = workout.category;
      selectedDifficulty = workout.difficulty;
      exercises = List<WorkoutExercise>.from(workout.exercises);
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

  // Add or update exercise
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
    _clearExerciseFields();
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

  // clear
  void _clearExerciseFields() {
    exerciseNameController.clear();
    exerciseDescriptionController.clear();
    setsController.clear();
    repetitionsController.clear();
    exerciseDurationController.clear();
    restController.text = '30';
  }

  // remove exercise
  void removeExercise(int index) {
    setState(() {
      exercises.removeAt(index);
      if (_editingExerciseIndex == index) {
        _editingExerciseIndex = null;
        useDuration = false;
        _clearExerciseFields();
      } else if (_editingExerciseIndex != null &&
          _editingExerciseIndex! > index) {
        _editingExerciseIndex = _editingExerciseIndex! - 1;
      }
    });
  }

  //load existing exercise into form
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

  //save new workout or update workout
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
    final isEditingWorkout = widget.workout != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditingWorkout ? 'Edit Workout' : 'Add Workout'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderCard(),
            const SizedBox(height: 28),
            _buildSectionHeading(
              number: '01',
              title: 'Workout Information',
              subtitle: 'Tell us about your workout routine.',
            ),
            const SizedBox(height: 14),
            _buildWorkoutForm(),
            const SizedBox(height: 28),
            _buildSectionHeading(
              number: '02',
              title: 'Add Exercises',
              subtitle: 'Build your routine exercise by exercise.',
            ),
            const SizedBox(height: 14),
            _buildExerciseForm(),
            const SizedBox(height: 28),
            _buildSectionHeading(
              number: '03',
              title: 'Added Exercises',
              subtitle: '${exercises.length} exercises in your routine.',
            ),
            const SizedBox(height: 14),
            _buildAddedExercises(),
            const SizedBox(height: 28),
            _buildSaveButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [PulseFitColors.primary, Color(0xFF285D6A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x2624B58A),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'CUSTOM WORKOUT',
                    style: TextStyle(
                      color: Color(0xFF8DE8C9),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  widget.workout == null
                      ? 'Build your own workout'
                      : 'Update your workout',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Create a routine that fits your fitness goals.',
                  style: TextStyle(
                    color: Color(0xFFD5E4E8),
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              color: Color(0x2624B58A),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.fitness_center_rounded,
              color: Color(0xFF8DE8C9),
              size: 30,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeading({
    required String number,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: PulseFitColors.progressBackground,
            borderRadius: BorderRadius.circular(13),
          ),
          alignment: Alignment.center,
          child: Text(
            number,
            style: const TextStyle(
              color: PulseFitColors.secondary,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: PulseFitColors.primary,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  color: PulseFitColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWorkoutForm() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            _buildTextField(
              controller: nameController,
              label: 'Workout Name',
              hint: 'Example: My Full Body Workout',
              icon: Icons.fitness_center_outlined,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a workout name.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: descriptionController,
              label: 'Description',
              hint: 'Describe your workout routine',
              icon: Icons.description_outlined,
              maxLines: 3,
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
              decoration: _inputDecoration(
                label: 'Category',
                icon: Icons.category_outlined,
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
            _buildTextField(
              controller: durationController,
              label: 'Duration (minutes)',
              hint: 'Example: 30',
              icon: Icons.timer_outlined,
              keyboardType: TextInputType.number,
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
              decoration: _inputDecoration(
                label: 'Difficulty',
                icon: Icons.signal_cellular_alt,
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

            _buildTextField(
              controller: equipmentController,
              label: 'Equipment',
              hint: 'Example: Dumbbells, Yoga mat',
              icon: Icons.sports_gymnastics_outlined,
              validator: (_) => null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExerciseForm() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Form(
        key: _exerciseFormKey,
        child: Column(
          children: [
            _buildTextField(
              controller: exerciseNameController,
              label: 'Exercise Name',
              hint: 'Example: Squats',
              icon: Icons.fitness_center_outlined,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter an exercise name.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: exerciseDescriptionController,
              label: 'Exercise Description',
              hint: 'Explain how to perform the exercise',
              icon: Icons.notes_outlined,
              maxLines: 2,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter an exercise description.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: setsController,
              label: 'Number of Sets',
              hint: 'Example: 3',
              icon: Icons.format_list_numbered,
              keyboardType: TextInputType.number,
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
              decoration: _inputDecoration(
                label: 'Exercise Target Type',
                icon: Icons.track_changes_outlined,
              ),
              items: const [
                DropdownMenuItem(value: false, child: Text('Repetitions')),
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
              _buildTextField(
                controller: repetitionsController,
                label: 'Repetitions',
                hint: 'Example: 12',
                icon: Icons.repeat,
                keyboardType: TextInputType.number,
                validator: (value) {
                  final reps = int.tryParse(value ?? '');

                  if (reps == null || reps <= 0) {
                    return 'Enter valid repetitions.';
                  }
                  return null;
                },
              )
            else
              _buildTextField(
                controller: exerciseDurationController,
                label: 'Exercise Duration (Seconds)',
                hint: 'Example: 45',
                icon: Icons.timer_outlined,
                keyboardType: TextInputType.number,
                validator: (value) {
                  final seconds = int.tryParse(value ?? '');
                  if (seconds == null || seconds <= 0) {
                    return 'Enter a valid duration.';
                  }
                  return null;
                },
              ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: restController,
              label: 'Rest Period (Seconds)',
              hint: 'Example: 30',
              icon: Icons.hourglass_bottom,
              keyboardType: TextInputType.number,
              validator: (value) {
                final rest = int.tryParse(value ?? '');

                if (rest == null || rest < 0) {
                  return 'Enter a valid rest period.';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: PulseFitColors.secondary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: addExercise,
                icon: Icon(
                  _editingExerciseIndex != null ? Icons.check : Icons.add,
                ),
                label: Text(
                  _editingExerciseIndex != null
                      ? 'Update Exercise'
                      : 'Add Exercise',
                  style: const TextStyle(fontWeight: FontWeight.bold),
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
                  _clearExerciseFields();
                },
                child: const Text('Cancel Editing'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddedExercises() {
    if (exercises.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: _cardDecoration(),
        child: const Column(
          children: [
            Icon(Icons.playlist_add, color: PulseFitColors.secondary, size: 38),
            SizedBox(height: 12),
            Text(
              'No exercises added yet',
              style: TextStyle(
                color: PulseFitColors.primary,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Add exercises using the form above to build your workout.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: PulseFitColors.textSecondary,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
        ),
      );
    }
    return Column(
      children: List.generate(exercises.length, (index) {
        final exercise = exercises[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(15),
          decoration: _cardDecoration(),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: PulseFitColors.progressBackground,
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    color: PulseFitColors.secondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name,
                      style: const TextStyle(
                        color: PulseFitColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      exercise.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: PulseFitColors.textSecondary,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: [
                        _buildExerciseTag(Icons.repeat, exercise.targetLabel),
                        _buildExerciseTag(
                          Icons.timer_outlined,
                          exercise.restLabel,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 4),

              Column(
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => editExercise(index),
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: PulseFitColors.secondary,
                      size: 21,
                    ),
                    tooltip: 'Edit Exercise',
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => removeExercise(index),
                    icon: const Icon(
                      Icons.delete_outline,
                      color: PulseFitColors.error,
                      size: 21,
                    ),
                    tooltip: 'Remove Exercise',
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildExerciseTag(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: PulseFitColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: PulseFitColors.secondary),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: PulseFitColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: PulseFitColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 17),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        onPressed: _isSaving ? null : saveWorkout,
        icon: _isSaving
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.save_outlined),
        label: Text(
          _isSaving
              ? 'Saving Workout...'
              : widget.workout == null
              ? 'Save Workout'
              : 'Update Workout',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: _inputDecoration(label: label, hint: hint, icon: icon),
      validator: validator,
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    String? hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, size: 20, color: PulseFitColors.textSecondary),
      filled: true,
      fillColor: PulseFitColors.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: PulseFitColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: PulseFitColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: PulseFitColors.secondary,
          width: 1.5,
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: PulseFitColors.surface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: PulseFitColors.border),
    );
  }
}
