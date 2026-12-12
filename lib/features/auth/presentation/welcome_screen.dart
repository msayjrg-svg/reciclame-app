import 'dart:math';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/brand.dart';

/// Pantalla inicial de Recíclame (paso 1 del ingreso), con el cielo
/// estrellado de Rapa Nui, siluetas de moai y glifos rongorongo.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF1E1B5C),
                  Color(0xFF4C2A9E),
                  Color(0xFF241552),
                ],
              ),
            ),
          ),
          const CustomPaint(painter: _StarsPainter()),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 260,
            child: CustomPaint(painter: _MoaiPainter()),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 24, 28, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(),
                  Center(
                    child: Container(
                      width: 190,
                      height: 190,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF6EE7B7)
                                .withValues(alpha: 0.45),
                            blurRadius: 40,
                          ),
                        ],
                      ),
                      // Emblema elegido por Mario para la bienvenida.
                      child: Image.asset('assets/branding/emblema.png'),
                    ),
                  ),
                  const SizedBox(height: 26),
                  const Text(
                    'Bienvenidos a la Aplicación',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF99F6E4), fontSize: 22),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'RECÍCLAME',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF99F6E4),
                      fontSize: 42,
                      fontWeight: FontWeight.w300,
                      letterSpacing: 6,
                    ),
                  ),
                  // El mensaje y los botones van justo bajo el título.
                  const SizedBox(height: 30),
                  const Text(
                    'Recicla hoy, construimos un mejor mañana',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    key: const ValueKey('comenzar'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF059669),
                    ),
                    onPressed: () => context.push('/elegir'),
                    child: const Text(
                      'Comenzar',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.white10,
                      side: const BorderSide(color: Colors.white38),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => context.push('/ingresar'),
                    child: const Text('Ya tengo cuenta · Iniciar sesión'),
                  ),
                  const Spacer(flex: 4),
                  // Adorno rongorongo al pie de la bienvenida.
                  const GlyphBand(opacity: 0.55, height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Cielo estrellado (siempre las mismas estrellas: semilla fija).
class _StarsPainter extends CustomPainter {
  const _StarsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = Random(7);
    final paint = Paint()..color = Colors.white;
    for (var i = 0; i < 160; i++) {
      final p = Offset(
        rnd.nextDouble() * size.width,
        rnd.nextDouble() * size.height * 0.75,
      );
      paint.color = Colors.white.withValues(
        alpha: 0.25 + rnd.nextDouble() * 0.6,
      );
      canvas.drawCircle(p, 0.5 + rnd.nextDouble() * 1.3, paint);
    }
    // Vía Láctea: una franja difusa en diagonal.
    final milky = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0x00FFFFFF), Color(0x22D8C8FF), Color(0x00FFFFFF)],
      ).createShader(Offset.zero & size)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30);
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height * 0.15)
        ..lineTo(size.width, size.height * 0.02)
        ..lineTo(size.width, size.height * 0.22)
        ..lineTo(0, size.height * 0.36)
        ..close(),
      milky,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

/// Siluetas de moai en fila (como el Ahu Tongariki) al pie de la pantalla.
class _MoaiPainter extends CustomPainter {
  const _MoaiPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xB31A1045);
    const count = 6;
    final w = size.width / count;
    for (var i = 0; i < count; i++) {
      final h = size.height * (0.62 + (i.isEven ? 0.12 : 0.0));
      final x = i * w + w * 0.18;
      final mw = w * 0.64;
      final top = size.height - h;
      final path = Path()
        // cabeza alargada
        ..moveTo(x + mw * 0.22, top + h * 0.05)
        ..quadraticBezierTo(
          x + mw * 0.5,
          top - h * 0.02,
          x + mw * 0.78,
          top + h * 0.05,
        )
        ..lineTo(x + mw * 0.82, top + h * 0.38)
        // mentón y hombros
        ..lineTo(x + mw * 0.74, top + h * 0.46)
        ..lineTo(x + mw, top + h * 0.56)
        ..lineTo(x + mw, size.height)
        ..lineTo(x, size.height)
        ..lineTo(x, top + h * 0.56)
        ..lineTo(x + mw * 0.26, top + h * 0.46)
        ..lineTo(x + mw * 0.18, top + h * 0.38)
        ..close();
      canvas.drawPath(path, paint);
    }
    // Plataforma (ahu)
    canvas.drawRect(
      Rect.fromLTWH(0, size.height - 18, size.width, 18),
      Paint()..color = const Color(0xCC120A33),
    );
  }

  @override
  bool shouldRepaint(_) => false;
}
