import 'dart:convert';
import 'dart:io';

import 'package:latlong2/latlong.dart';

/// Ruta a pie calculada: la línea a dibujar, sus metros y minutos.
/// [byStreets] es false cuando no hubo internet o el servicio falló y la
/// línea es en línea recta (igual sirve para orientarse).
class WalkingRoute {
  const WalkingRoute({
    required this.points,
    required this.meters,
    required this.minutes,
    required this.byStreets,
  });

  final List<LatLng> points;
  final double meters;
  final int minutes;
  final bool byStreets;
}

/// Calcula la ruta más corta caminando con OSRM (motor de rutas libre
/// sobre los mapas de OpenStreetMap). No necesita clave ni plan pagado.
class RouteService {
  static const _host = 'router.project-osrm.org';

  static Future<WalkingRoute> walking(LatLng from, LatLng to) async {
    try {
      // OSRM pide las coordenadas como longitud,latitud.
      final uri = Uri.https(
        _host,
        '/route/v1/foot/'
        '${from.longitude},${from.latitude};${to.longitude},${to.latitude}',
        {'overview': 'full', 'geometries': 'geojson'},
      );
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 8);
      try {
        final req = await client.getUrl(uri);
        final res = await req.close().timeout(const Duration(seconds: 12));
        if (res.statusCode != 200) throw HttpException('${res.statusCode}');
        final body = await res.transform(utf8.decoder).join();
        return parseOsrm(body);
      } finally {
        client.close();
      }
    } catch (_) {
      return straightLine(from, to);
    }
  }

  /// Lee la respuesta JSON de OSRM y arma la ruta.
  static WalkingRoute parseOsrm(String body) {
    final json = jsonDecode(body) as Map<String, dynamic>;
    if (json['code'] != 'Ok') throw const FormatException('sin ruta');
    final route = (json['routes'] as List).first as Map<String, dynamic>;
    final coords = (route['geometry']['coordinates'] as List)
        .cast<List>()
        .map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
        .toList();
    final meters = (route['distance'] as num).toDouble();
    return WalkingRoute(
      points: coords,
      meters: meters,
      // Se calcula a ~80 m por minuto, ritmo normal caminando.
      minutes: (meters / 80).ceil(),
      byStreets: true,
    );
  }

  /// Respaldo sin internet: línea recta entre los dos puntos.
  static WalkingRoute straightLine(LatLng from, LatLng to) {
    final meters = const Distance()(from, to).toDouble();
    return WalkingRoute(
      points: [from, to],
      meters: meters,
      minutes: (meters / 80).ceil(),
      byStreets: false,
    );
  }
}
