import 'package:material_ui/material_ui.dart';

/// Botón flotante que se puede arrastrar con el dedo.
///
/// Debe ir como hijo directo de un [Stack]: ocupa todo el Stack
/// ([Positioned.fill]) pero solo el botón recibe toques, así que la
/// pantalla de abajo sigue funcionando. Al soltarlo se acomoda al borde
/// izquierdo o derecho más cercano para no tapar el contenido.
class DraggableFab extends StatefulWidget {
  const DraggableFab({
    super.key,
    required this.size,
    required this.onTap,
    required this.child,
    this.fabKey,
    this.semanticsLabel,
    this.startLeft = false,
    this.topInset = 4,
    this.bottomInset = 4,
    this.startBottom = 12,
  });

  /// Tamaño del botón.
  final Size size;
  final VoidCallback onTap;
  final Widget child;

  /// Llave para encontrar el botón en las pruebas.
  final Key? fabKey;
  final String? semanticsLabel;

  /// Posición inicial: abajo a la izquierda (true) o a la derecha (false).
  final bool startLeft;

  /// Espacio que el botón nunca invade arriba y abajo (barras del sistema,
  /// barra de navegación inferior, etc.).
  final double topInset;
  final double bottomInset;

  /// Distancia inicial al borde inferior permitido.
  final double startBottom;

  @override
  State<DraggableFab> createState() => _DraggableFabState();
}

class _DraggableFabState extends State<DraggableFab> {
  /// Esquina superior izquierda del botón. Null = posición inicial.
  Offset? _pos;
  bool _dragging = false;

  /// Mantiene el botón dentro del área permitida.
  Offset _clamp(Offset p, Size area) {
    final s = widget.size;
    final maxY = area.height - s.height - widget.bottomInset;
    return Offset(
      p.dx.clamp(4, (area.width - s.width - 4).clamp(4, double.infinity)),
      p.dy.clamp(
        widget.topInset,
        maxY < widget.topInset ? widget.topInset : maxY,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return Positioned.fill(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final area = constraints.biggest;
          final pos = _clamp(
            _pos ??
                Offset(
                  widget.startLeft ? 10 : area.width - s.width - 10,
                  area.height -
                      s.height -
                      widget.bottomInset -
                      widget.startBottom,
                ),
            area,
          );
          return Stack(
            children: [
              AnimatedPositioned(
                duration: _dragging
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                left: pos.dx,
                top: pos.dy,
                child: Semantics(
                  label: widget.semanticsLabel,
                  button: true,
                  child: GestureDetector(
                    key: widget.fabKey,
                    onTap: widget.onTap,
                    onPanStart: (_) => setState(() {
                      _dragging = true;
                      _pos = pos;
                    }),
                    onPanUpdate: (d) =>
                        setState(() => _pos = _clamp(_pos! + d.delta, area)),
                    onPanEnd: (_) => setState(() {
                      _dragging = false;
                      // Se pega al borde más cercano.
                      final left = _pos!.dx + s.width / 2 < area.width / 2;
                      _pos = Offset(
                        left ? 6 : area.width - s.width - 6,
                        _pos!.dy,
                      );
                    }),
                    child: AnimatedScale(
                      scale: _dragging ? 1.08 : 1,
                      duration: const Duration(milliseconds: 120),
                      child: SizedBox.fromSize(size: s, child: widget.child),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
