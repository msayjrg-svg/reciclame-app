import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/brand.dart';
import 'role_picker.dart';

/// Paso 2 del ingreso: ¿cuál es tu perfil? (RF-01).
class ChooseRoleScreen extends StatelessWidget {
  const ChooseRoleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: ReciclameColors.indigo,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        children: [
          Center(
            child: Container(
              width: 76,
              height: 76,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(color: Color(0x22000000), blurRadius: 12),
                ],
              ),
              child: Image.asset('assets/branding/logo.png'),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '¿Cuál es tu perfil?',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          const Text(
            'La app adapta tu experiencia y tus derechos según la Ley N.º '
            '21.070 de residencia en Rapa Nui.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 22),
          RolePicker(
            selected: null,
            allowMunicipal: true,
            onChanged: (role) => context.push('/acceso/${role.name}'),
          ),
          const SizedBox(height: 18),
          const GlyphBand(color: ReciclameColors.indigo, opacity: 0.22),
        ],
      ),
    );
  }
}
