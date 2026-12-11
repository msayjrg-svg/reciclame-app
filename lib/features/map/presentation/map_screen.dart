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

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(langProvider);
    final points = ref.watch(cleanPointsProvider).value ?? const [];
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
                MarkerLayer(
                  markers: [
                    for (final p in points)
                      Marker(
                        point: p.position,
                        width: 44,
                        height: 44,
                        child: GestureDetector(
                          onTap: () => _showDetails(p, me),
                          child: const Icon(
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

  void _showDetails(CleanPoint p, LatLng? me) {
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
                    meters < 1000
                        ? '${meters.round()} m ${lang.t('de tu ubicación', 'from you')}'
                        : '${(meters / 1000).toStringAsFixed(1)} km ${lang.t('de tu ubicación', 'from you')}',
                  ),
                ],
              ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => _navigate(p),
              icon: const Icon(Icons.directions),
              label: Text(lang.t('Cómo llegar', 'Get directions')),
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
