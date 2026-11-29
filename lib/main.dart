import 'package:material_ui/material_ui.dart';

import 'app/navigation/main_navigation.dart';
import 'app/theme/theme.dart';

void main() {
  runApp(const PulseFitApp());
}

class PulseFitApp extends StatelessWidget {
  const PulseFitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PulseFit',
      debugShowCheckedModeBanner: false,
      theme: PulseFitTheme.lightTheme,
      home: const MainNavigation(),
    );
  }
}
