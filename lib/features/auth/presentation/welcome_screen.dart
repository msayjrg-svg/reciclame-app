import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import 'google_button.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1E1650), ReciclameColors.violet],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                const Spacer(),
                const Icon(Icons.recycling, size: 120, color: Colors.white),
                const SizedBox(height: 24),
                Text(
                  'Bienvenidos a',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(color: Colors.white70),
                ),
                Text(
                  'RECÍCLAME',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: Colors.tealAccent.shade100,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4,
                  ),
                ),
                const Spacer(),
                const Text(
                  'Recicla hoy, construimos un mejor mañana',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: ReciclameColors.green,
                  ),
                  onPressed: () => context.push('/ingresar'),
                  icon: const Icon(Icons.check),
                  label: const Text('Iniciar sesión'),
                ),
                const SizedBox(height: 12),
                const GoogleButton(onDark: true),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white54),
                  ),
                  onPressed: () => context.push('/registro'),
                  icon: const Icon(Icons.person_outline),
                  label: const Text('Registrarse'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
