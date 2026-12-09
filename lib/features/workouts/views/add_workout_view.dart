
import 'package:material_ui/material_ui.dart';
import '../../../app/theme/colors.dart';
import '../models/workout.dart';
class AddWorkoutView extends StatefulWidget {
  const AddWorkoutView({super.key});
  @override
  State<AddWorkoutView> createState() => _AddWorkoutViewState();
}

class _AddWorkoutViewState extends State<AddWorkoutView> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final durationController = TextEditingController();
  final equipmentController = TextEditingController();
  WorkoutCategory selectedCategory = WorkoutCategory.cardio;
  WorkoutDifficulty selectedDifficulty = WorkoutDifficulty.beginner;
  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    durationController.dispose();
    equipmentController.dispose();
    super.dispose();
  }
  void validateForm() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Form validated. Workout saving will be added next.',
          ),
        ),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Workout'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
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
              // Workout name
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
              // Workout description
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
              // Workout category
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
              // Workout duration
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
              // Workout difficulty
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
              // Equipment
              TextFormField(
                controller: equipmentController,
                decoration: const InputDecoration(
                  labelText: 'Equipment',
                  hintText: 'Example: Dumbbells, Yoga mat',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Exercises',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: PulseFitColors.primary,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'You can add exercises in the next development step.',
                style: TextStyle(
                  color: PulseFitColors.textSecondary,
                ),
              ),

              const SizedBox(height: 30),
              // Temporary form validation button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: validateForm,
                  child: const Text('Continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
