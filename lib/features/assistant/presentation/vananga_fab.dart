import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/data/auth_repository.dart';
import '../../auth/domain/user_role.dart';

/// Botón flotante de Vanaŋa, visible en todas las pantallas de la app
/// ciudadana (identidad de Recíclame). Se oculta antes de iniciar sesión,
/// en el panel municipal y dentro del propio chat.
class VanangaFab extends ConsumerWidget {
  const VanangaFab({super.key, required this.router});

  final GoRouter router;

  static const _hiddenOn = {
    '/',
    '/ingresar',
    '/registro',
    '/perfil',
    '/cargando',
    '/vananga',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider).value;
    return ListenableBuilder(
      listenable: router.routerDelegate,
      builder: (context, _) {
        final config = router.routerDelegate.currentConfiguration;
        final loc = config.isEmpty ? '/' : config.last.matchedLocation;
        final visible =
            profile != null &&
            // El turista tiene a Vanaŋa en su barra inferior.
            profile.role == UserRole.resident &&
            !_hiddenOn.contains(loc) &&
            !loc.startsWith('/admin');
        if (!visible) return const SizedBox.shrink();
        return _DraggableVananga(router: router);
      },
    );
  }
}

/// Botón de Vanaŋa que se puede arrastrar. Al soltarlo se acomoda al
/// borde más cercano para no tapar el contenido.
class _DraggableVananga extends StatefulWidget {
  const _DraggableVananga({required this.router});

  /// Se recibe desde afuera: el botón vive fuera del Navigator.
  final GoRouter router;

  static const size = Size(86, 92);

  @override
  State<_DraggableVananga> createState() => _DraggableVanangaState();
}

class _DraggableVanangaState extends State<_DraggableVananga> {
  /// Posición (esquina superior izquierda). Null = abajo a la derecha.
  Offset? _pos;
  bool _dragging = false;

  Offset _clamp(Offset p, Size screen, EdgeInsets pad) {
    const s = _DraggableVananga.size;
    return Offset(
      p.dx.clamp(4, screen.width - s.width - 4),
      p.dy.clamp(pad.top + 4, screen.height - s.height - pad.bottom - 84),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    const s = _DraggableVananga.size;
    final pos = _clamp(
      _pos ??
          Offset(
            screen.width - s.width - 10,
            screen.height - s.height - pad.bottom - 92,
          ),
      screen,
      pad,
    );
    return AnimatedPositioned(
      duration: _dragging ? Duration.zero : const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      left: pos.dx,
      top: pos.dy,
      child: Semantics(
        label: 'Abrir Vanaŋa. Puedes arrastrarlo.',
        button: true,
        child: GestureDetector(
          key: const ValueKey('vananga-fab'),
          onTap: () => widget.router.push('/vananga'),
          onPanStart: (_) => setState(() {
            _dragging = true;
            _pos = pos;
          }),
          onPanUpdate: (d) =>
              setState(() => _pos = _clamp(_pos! + d.delta, screen, pad)),
          onPanEnd: (_) => setState(() {
            _dragging = false;
            final left = _pos!.dx + s.width / 2 < screen.width / 2;
            _pos = Offset(left ? 6 : screen.width - s.width - 6, _pos!.dy);
          }),
          child: AnimatedScale(
            scale: _dragging ? 1.08 : 1,
            duration: const Duration(milliseconds: 120),
            child: Image.asset(
              'assets/branding/vananga_fab.png',
              width: s.width,
              height: s.height,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}
