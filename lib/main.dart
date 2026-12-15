
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app/auth_gate.dart';
import 'app/authenticated_app.dart';
import 'app/theme/theme.dart';

import 'features/authentication/repositories/auth_repository.dart';
import 'features/authentication/viewModel/auth_view_model.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        Provider<AuthRepository>(
          create: (_) => AuthRepository(),
        ),
        ChangeNotifierProvider<AuthViewModel>(
          create: (context) => AuthViewModel(
            context.read<AuthRepository>(),
          ),
        ),
      ],
      child: const PulseFitApp(),
    ),
  );
}

class PulseFitApp extends StatelessWidget {
  const PulseFitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PulseFit',
      debugShowCheckedModeBanner: false,
      theme: PulseFitTheme.lightTheme,
      home: const AuthGate(),

      // Place authenticated providers above the root Navigator.
      builder: (context, child) {
        final authViewModel = context.watch<AuthViewModel>();

        if (authViewModel.isAuthenticated &&
            authViewModel.user != null) {
          return AuthenticatedApp(
            userId: authViewModel.user!.id,
            child: child ?? const SizedBox.shrink(),
          );
        }

        return child ?? const SizedBox.shrink();
      },
    );
  }
}
