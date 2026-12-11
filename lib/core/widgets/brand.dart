import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../features/notices/data/notices_repository.dart';

/// Piezas visuales comunes del prototipo: encabezado morado, avatar,
/// campanita, accesos de colores y tarjetas de indicadores.

const brandGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF332A9E), ReciclameColors.indigo, Color(0xFF5B45E0)],
);

/// Encabezado morado con esquinas inferiores redondeadas.
class HeroHeader extends StatelessWidget {
  const HeroHeader({
    super.key,
    required this.child,
    this.bottomPadding = 24,
    this.showBack = false,
    this.title,
    this.actions = const [],
  });

  final Widget child;
  final double bottomPadding;
  final bool showBack;
  final String? title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: brandGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Stack(
        children: [
          // Glifos rongorongo de adorno en el borde inferior.
          const Positioned(
            left: 24,
            right: 24,
            bottom: 6,
            child: GlyphBand(opacity: 0.16, height: 16),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 12, bottomPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showBack || title != null || actions.isNotEmpty)
                    Row(
                      children: [
                        if (showBack && context.canPop())
                          IconButton(
                            onPressed: () => context.pop(),
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                            ),
                          ),
                        Expanded(
                          child: Text(
                            title ?? '',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 17,
                            ),
                          ),
                        ),
                        ...actions,
                        if (showBack && actions.isEmpty)
                          const SizedBox(width: 48),
                      ],
                    ),
                  child,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Avatar redondo con anillo verde agua. Muestra un emoji o la inicial.
class RingAvatar extends StatelessWidget {
  const RingAvatar({super.key, required this.text, this.size = 52});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white24,
        border: Border.all(color: const Color(0xFF6EE7B7), width: 3),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: TextStyle(
          fontSize: size * 0.42,
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Campanita con el número de avisos sin leer.
class NoticeBell extends ConsumerWidget {
  const NoticeBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadNoticesProvider);
    return IconButton(
      key: const ValueKey('campanita'),
      tooltip: 'Notificaciones',
      onPressed: () => context.push('/avisos'),
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text('$unread'),
        child: const Icon(
          Icons.notifications_none_rounded,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }
}

/// Acceso rápido: cuadro de color pastel con ícono y texto.
class ColorTile extends StatelessWidget {
  const ColorTile({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, height: 1.2),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta blanca de indicador: ícono de color, número grande y texto.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    this.color = ReciclameColors.indigo,
    this.valueColor,
  });

  final String value;
  final String label;
  final IconData? icon;
  final Color color;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: icon == null
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 10),
          ] else
            Text(
              label,
              style: const TextStyle(color: Colors.black54, fontSize: 13),
            ),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: valueColor ?? const Color(0xFF111827),
            ),
          ),
          if (icon != null)
            Text(
              label,
              style: const TextStyle(color: Colors.black54, fontSize: 12),
            ),
        ],
      ),
    );
  }
}

/// Tarjeta blanca con sombra suave. Es un `Material` para que los
/// `ListTile` de adentro muestren bien su efecto al tocar.
class SoftCard extends StatelessWidget {
  const SoftCard({super.key, required this.child, this.padding = 16});

  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 2,
      shadowColor: const Color(0x22000000),
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: EdgeInsets.all(padding), child: child),
    );
  }
}

/// Franja de glifos rongorongo (tablillas de Rapa Nui) como adorno.
class GlyphBand extends StatelessWidget {
  const GlyphBand({
    super.key,
    this.color = Colors.white,
    this.opacity = 0.35,
    this.height = 22,
    this.second = false,
  });

  final Color color;
  final double opacity;
  final double height;

  /// Usa la segunda línea de glifos (para variar).
  final bool second;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: SizedBox(
        height: height,
        child: Image.asset(
          second
              ? 'assets/branding/rongorongo_2.png'
              : 'assets/branding/rongorongo_1.png',
          color: color,
          colorBlendMode: BlendMode.srcIn,
          fit: BoxFit.cover,
          alignment: Alignment.centerLeft,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}
