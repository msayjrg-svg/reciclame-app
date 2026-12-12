import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme.dart';
import '../../../core/i18n/lang.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/feedback.dart';
import '../data/clean_points_repository.dart';
import '../data/route_service.dart';
import '../domain/clean_point.dart';

/// Ubicación del usuario en tiempo real (null si no dio permiso).
final userPositionProvider = StreamProvider.autoDispose<LatLng?>((ref) async* {
  if (!await Geolocator.isLocationServiceEnabled()) {
    yield null;
    return;
  }
  var perm = await Geolocator.checkPermission();
  if (perm == LocationPermission.denied) {
    perm = await Geolocator.requestPermission();
  }
  if (perm == LocationPermission.denied ||
      perm == LocationPermission.deniedForever) {
    yield null;
    return;
  }
  yield* Geolocator.getPositionStream(
    locationSettings: const LocationSettings(distanceFilter: 10),
  ).map((p) => LatLng(p.latitude, p.longitude));
});

/// Mapa de puntos limpios (RF-02).
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  static const hangaRoa = LatLng(-27.1494, -109.4268);

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final _map = MapController();

  /// Punto destacado por "Buscar el más cercano".
  String? _nearestId;
  bool _searching = false;

  /// Ruta dibujada en el mapa con línea punteada (null = ninguna).
  WalkingRoute? _route;
  String? _routeTo;

  /// Calcula la ruta más corta a pie hasta [p] y la dibuja punteada.
  Future<void> _showRoute(CleanPoint p, LatLng me) async {
    final lang = ref.read(langProvider);
    setState(() => _searching = true);
    final route = await RouteService.walking(me, p.position);
    if (!mounted) return;
    setState(() {
      _searching = false;
      _route = route;
      _routeTo = p.name;
      _nearestId = p.id;
    });
    _map.fitCamera(
      CameraFit.coordinates(
        coordinates: route.points,
        padding: const EdgeInsets.all(60),
        maxZoom: 17,
      ),
    );
    if (!route.byStreets) {
      _snack(
        lang.t(
          'Sin conexión: se muestra la dirección en línea recta.',
          'Offline: showing a straight-line direction.',
        ),
      );
    }
  }

  /// Pide la ubicación actual del teléfono (con permiso), busca el punto
  /// limpio más cercano, lo destaca en el mapa y muestra la distancia.
  Future<void> _findNearest(List<CleanPoint> points) async {
    final lang = ref.read(langProvider);
    setState(() => _searching = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _snack(
          lang.t(
            'Activa la ubicación (GPS) del teléfono.',
            'Turn on your phone location (GPS).',
          ),
        );
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        _snack(
          lang.t(
            'Sin permiso de ubicación. Actívalo en Ajustes › Apps › Recíclame.',
            'Location permission denied. Enable it in Settings › Apps.',
          ),
        );
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      final me = LatLng(pos.latitude, pos.longitude);
      final found = nearestCleanPoint(me, points);
      if (found == null || !mounted) return;
      setState(() => _nearestId = found.point.id);
      // Encuadra tu posición y el punto en la misma vista.
      _map.fitCamera(
        CameraFit.coordinates(
          coordinates: [me, found.point.position],
          padding: const EdgeInsets.all(70),
          maxZoom: 17,
        ),
      );
      _showDetails(found.point, me, nearest: true);
    } catch (_) {
      _snack(
        lang.t(
          'No se pudo obtener tu ubicación. Intenta de nuevo al aire libre.',
          'Could not get your location. Try again outdoors.',
        ),
      );
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  void _snack(String text) {
    if (mounted) showSnack(context, text);
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(langProvider);
    // Sin puntos en Firestore se muestran los puntos base.
    final loaded = ref.watch(cleanPointsProvider).value ?? const [];
    final points = loaded.isEmpty ? defaultCleanPoints : loaded;
    final me = ref.watch(userPositionProvider).value;
    const distance = Distance();
    final sorted = [...points];
    if (me != null) {
      sorted.sort(
        (a, b) => distance(me, a.position).compareTo(distance(me, b.position)),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(lang.t('Puntos limpios', 'Recycling points')),
        actions: const [NoticeBell()],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: FilledButton.icon(
              key: const ValueKey('punto-cercano'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                backgroundColor: ReciclameColors.green,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _searching ? null : () => _findNearest(points),
              icon: _searching
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.near_me),
              label: Text(
                _searching
                    ? lang.t('Buscando tu ubicación…', 'Finding your location…')
                    : lang.t(
                        'Buscar punto de reciclaje más cercano a mi posición',
                        'Find the nearest recycling point to me',
                      ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              children: [
                for (final p in sorted)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ActionChip(
                      avatar: const Icon(Icons.place, size: 18),
                      label: Text(p.name),
                      onPressed: () {
                        _map.move(p.position, 16);
                        _showDetails(p, me);
                      },
                    ),
                  ),
              ],
            ),
          ),
          if (_route != null)
            Material(
              color: const Color(0xFFFFEDD5),
              child: ListTile(
                key: const ValueKey('ruta-info'),
                dense: true,
                leading: const Icon(
                  Icons.directions_walk,
                  color: Color(0xFF9A3412),
                ),
                title: Text(
                  '${lang.t('Ruta a', 'Route to')} $_routeTo',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${formatDistance(_route!.meters)} · ~${_route!.minutes} min '
                  '${lang.t('a pie', 'walking')}'
                  '${_route!.byStreets ? '' : lang.t(' (línea recta)', ' (straight line)')}',
                ),
                trailing: IconButton(
                  tooltip: lang.t('Quitar ruta', 'Clear route'),
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _route = null),
                ),
              ),
            ),
          Expanded(
            child: FlutterMap(
              mapController: _map,
              options: const MapOptions(
                initialCenter: MapScreen.hangaRoa,
                initialZoom: 14,
                minZoom: 11,
                maxZoom: 18,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'cl.reciclame.app',
                ),
                if (_route != null)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: _route!.points,
                        strokeWidth: 6,
                        color: const Color(0xFFF97316),
                        borderStrokeWidth: 2,
                        borderColor: Colors.white,
                        // Línea punteada.
                        pattern: const StrokePattern.dotted(spacingFactor: 1.6),
                      ),
                    ],
                  ),
                MarkerLayer(
                  markers: [
                    for (final p in points)
                      Marker(
                        point: p.position,
                        width: p.id == _nearestId ? 60 : 44,
                        height: p.id == _nearestId ? 60 : 44,
                        child: GestureDetector(
                          onTap: () => _showDetails(p, me),
                          // El más cercano se destaca en naranjo y grande.
                          child: p.id == _nearestId
                              ? Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF97316),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 3,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Colors.black38,
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.recycling,
                                    color: Colors.white,
                                    size: 34,
                                  ),
                                )
                              : const Icon(
                                  Icons.recycling,
                                  color: ReciclameColors.green,
                                  size: 38,
                                ),
                        ),
                      ),
                    if (me != null)
                      Marker(
                        point: me,
                        width: 22,
                        height: 22,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                        ),
                      ),
                  ],
                ),
                const RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution('© OpenStreetMap contributors'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      // A la izquierda: a la derecha está el botón de Vanaŋa.
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      floatingActionButton: me == null
          ? null
          : FloatingActionButton.small(
              onPressed: () => _map.move(me, 16),
              child: const Icon(Icons.my_location),
            ),
    );
  }

  void _showDetails(CleanPoint p, LatLng? me, {bool nearest = false}) {
    final lang = ref.read(langProvider);
    final meters = me == null ? null : const Distance()(me, p.position);
    showModalBottomSheet<void>(
      context: context,
      builder: (c) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (nearest)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEDD5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  lang.t('📍 El más cercano a ti', '📍 Nearest to you'),
                  style: const TextStyle(
                    color: Color(0xFF9A3412),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            Text(p.name, style: Theme.of(c).textTheme.titleLarge),
            const SizedBox(height: 6),
            if (p.materials.isNotEmpty) Text(p.materials.join(', ')),
            if (p.schedule.isNotEmpty)
              Row(
                children: [
                  const Icon(Icons.schedule, size: 16),
                  const SizedBox(width: 4),
                  Text(p.schedule),
                ],
              ),
            if (meters != null)
              Row(
                children: [
                  const Icon(Icons.near_me, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '${formatDistance(meters)} '
                    '${lang.t('de tu ubicación', 'from you')}'
                    // Unos 80 m por minuto caminando.
                    ' · ~${(meters / 80).ceil()} min ${lang.t('a pie', 'walking')}',
                  ),
                ],
              ),
            const SizedBox(height: 16),
            if (me != null) ...[
              FilledButton.icon(
                key: const ValueKey('ver-ruta'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFF97316),
                ),
                onPressed: () {
                  Navigator.pop(c);
                  _showRoute(p, me);
                },
                icon: const Icon(Icons.route),
                label: Text(
                  lang.t(
                    'Ver ruta más corta en el mapa',
                    'Show shortest route',
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            OutlinedButton.icon(
              onPressed: () => _navigate(p),
              icon: const Icon(Icons.directions),
              label: Text(
                lang.t('Abrir en Google Maps', 'Open in Google Maps'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Abre la navegación con ruta desde la ubicación actual.
  Future<void> _navigate(CleanPoint p) async {
    final lat = p.position.latitude, lng = p.position.longitude;
    final uri = !kIsWeb && Platform.isIOS
        ? Uri.parse('https://maps.apple.com/?daddr=$lat,$lng&dirflg=w')
        : Uri.parse(
            'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=walking',
          );
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) showSnack(context, 'No se pudo abrir la app de mapas.');
  }
}
