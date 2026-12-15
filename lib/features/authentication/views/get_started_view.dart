
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/colors.dart';

class GetStartedView extends StatelessWidget {
  const GetStartedView({
    super.key,
    required this.onGetStarted,
    required this.onLogin,
  });

  final VoidCallback onGetStarted;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PulseFitColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: PulseFitColors.secondary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.monitor_heart_rounded,
                      color: Colors.white,
                      size: 29,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'PulseFit',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: PulseFitColors.primary,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 55),
              Container(
                width: double.infinity,
                height: 280,
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F3ED),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 190,
                      height: 190,
                      decoration: const BoxDecoration(
                        color: Color(0xFFC9EBDD),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const Icon(
                      Icons.fitness_center_rounded,
                      color: PulseFitColors.primary,
                      size: 105,
                    ),
                    Positioned(
                      top: 35,
                      right: 45,
                      child: _buildDecorationIcon(
                        Icons.favorite_rounded,
                        PulseFitColors.error,
                      ),
                    ),
                    Positioned(
                      bottom: 38,
                      left: 38,
                      child: _buildDecorationIcon(
                        Icons.bolt_rounded,
                        PulseFitColors.warning,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),
              const Text(
                'YOUR FITNESS JOURNEY STARTS HERE',
                style: TextStyle(
                  color: PulseFitColors.secondary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Move Better.\nFeel Stronger.',
                style: TextStyle(
                  color: PulseFitColors.primary,
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Stay active, build healthy habits and track '
                'your fitness journey with PulseFit. '
                'Your personal fitness companion starts here.',
                style: TextStyle(
                  color: PulseFitColors.textSecondary,
                  fontSize: 15,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  onPressed: onGetStarted,
                  style: FilledButton.styleFrom(
                    backgroundColor: PulseFitColors.secondary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Get Started',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Existing users can log in.
              Center(
                child: TextButton(
                  onPressed: onLogin,
                  child: const Text.rich(
                    TextSpan(
                      text: 'Already have an account? ',
                      style: TextStyle(
                        color: PulseFitColors.textSecondary,
                        fontSize: 14,
                      ),
                      children: [
                        TextSpan(
                          text: 'Log In',
                          style: TextStyle(
                            color: PulseFitColors.secondary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildDecorationIcon(IconData icon, Color color) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        icon,
        color: color,
        size: 26,
      ),
    );
  }
}
