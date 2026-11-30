import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:pulsefit/features/workouts/repositories/workout_repository.dart';
import 'package:pulsefit/features/workouts/viewModel/workout_view_model.dart';
import 'package:pulsefit/main.dart';

void main() {
  testWidgets('PulseFit application displays its name', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<WorkoutViewModel>(
        create: (_) => WorkoutViewModel(WorkoutRepository()),
        child: const PulseFitApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('PulseFit'), findsOneWidget);
  });
}
