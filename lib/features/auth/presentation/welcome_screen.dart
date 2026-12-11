import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/brand.dart';

/// Pantalla inicial de Recíclame (paso 1 del ingreso).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: brandGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                Center(
                  child: Container(
                    width: 150,
                    height: 150,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(36),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x40000000),
                          blurRadius: 20,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Image.asset('assets/branding/logo.png'),
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Bienvenidos a',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 20),
                ),
                const Text(
                  'RECÍCLAME',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFA7F3D0),
                    fontSize: 38,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Rapa Nui · Te Pito o te Henua',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
                const Spacer(),
                const Text(
                  'Recicla hoy, construimos un mejor mañana',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  key: const ValueKey('comenzar'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    textStyle: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onPressed: () => context.push('/elegir'),
                  child: const Text('Comenzar'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  onPressed: () => context.push('/ingresar'),
                  child: const Text('Ya tengo cuenta · Iniciar sesión'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
