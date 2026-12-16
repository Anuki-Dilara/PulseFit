import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:pulsefit/features/authentication/models/auth_user.dart';
import 'package:pulsefit/features/authentication/repositories/auth_repository.dart';
import 'package:pulsefit/features/authentication/viewModel/auth_view_model.dart';
import 'package:pulsefit/main.dart';

class FakeAuthRepository extends AuthRepository {
  FakeAuthRepository() : super();

  @override
  Future<AuthResult?> restoreSession() async {
    return null;
  }
}

void main() {
  testWidgets('PulseFit application displays its name', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AuthViewModel>(
        create: (_) => AuthViewModel(FakeAuthRepository()),
        child: const PulseFitApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('PulseFit'), findsOneWidget);
  });
}
