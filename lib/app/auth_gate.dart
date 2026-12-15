import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../features/authentication/viewModel/auth_view_model.dart';
import '../features/authentication/views/get_started_view.dart';
import '../features/authentication/views/login_view.dart';
import '../features/authentication/views/registration_view.dart';
import 'authenticated_app.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(context.read<AuthViewModel>().restoreSession());
      }
    });
  }

  void _openRegistration(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RegistrationView(onLogin: () => _openLogin(context)),
      ),
    );
  }

  void _openLogin(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LoginView(onRegister: () => _openRegistration(context)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();
    if (!authViewModel.isInitialised) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (authViewModel.isAuthenticated && authViewModel.user != null) {
      return AuthenticatedApp(userId: authViewModel.user!.id);
    }
    return GetStartedView(
      onGetStarted: () => _openRegistration(context),
      onLogin: () => _openLogin(context),
    );
  }
}
