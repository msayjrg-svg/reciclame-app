import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/theme.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../../core/widgets/brand.dart';
import '../../community/data/community_repository.dart';
import '../../community/domain/sector.dart';
import '../../pickup/data/pickup_repository.dart';
import '../../pickup/domain/pickup_request.dart';
import '../../recycling/domain/recyclable_material.dart';
import '../../recycling/domain/recycling_record.dart';
import '../../rewards/data/rewards_repository.dart';
import '../../rewards/domain/reward.dart';
import 'admin_content.dart';

/// Registros del mes en curso (el municipio puede leerlos todos).
final monthRecordsProvider = StreamProvider<List<RecyclingRecord>>((ref) {
  final FirebaseFirestore db = ref.watch(firestoreProvider);
  final now = DateTime.now();
  final start = DateTime(now.year, now.month).millisecondsSinceEpoch;
  return db
      .collection(Col.registros)
      .where('creadoLocal', isGreaterThanOrEqualTo: start)
      .snapshots()
      .map((s) => s.docs.map(RecyclingRecord.fromDoc).toList());
});

/// Vecinos residentes registrados.
final residentsCountProvider = FutureProvider<int>((ref) async {
  final FirebaseFirestore db = ref.watch(firestoreProvider);
  final q = db.collection(Col.usuarios).where('rol', isEqualTo: 'resident');
  try {
    return (await q.count().get()).count ?? 0;
  } catch (_) {
    return (await q.get()).size;
  }
});

final adminPickupsProvider = StreamProvider<List<PickupRequest>>(
  (ref) => ref.watch(pickupRepositoryProvider).watchAll(),
);
final adminRedemptionsProvider = StreamProvider<List<Redemption>>(
  (ref) => ref.watch(rewardsRepositoryProvider).watchAllRedemptions(),
);

/// Resumen del panel municipal (RF-09): indicadores, kg por material,
/// retiros recientes y reporte mensual.
class AdminSummary extends ConsumerWidget {
  const AdminSummary({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final month = monthNames[now.month - 1];
    final records = ref.watch(monthRecordsProvider).value ?? const [];
    final pickups = ref.watch(adminPickupsProvider).value ?? const [];
    final redemptions = ref.watch(adminRedemptionsProvider).value ?? const [];
    final residents = ref.watch(residentsCountProvider).value;

    final kgBy = {for (final m in RecyclableMaterial.values) m: 0.0};
    for (final r in records) {
      kgBy[r.material] = kgBy[r.material]! + r.kg;
    }
    final totalKg = kgBy.values.fold<double>(0, (a, b) => a + b);
    final maxKg = kgBy.values.fold<double>(1, (a, b) => b > a ? b : a);
    final pending = pickups
        .where((p) => p.status == RequestStatus.pendiente)
        .length;
    final redeemed = redemptions
        .where((r) => r.status != RequestStatus.rechazado)
        .fold<int>(0, (s, r) => s + r.cost);
    final nf = NumberFormat.decimalPattern('es');

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        // Difusión a todos los usuarios, siempre a mano.
        Material(
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF97316), Color(0xFFEF4444)],
              ),
            ),
            child: ListTile(
              key: const ValueKey('enviar-difusion'),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 6,
              ),
              leading: const Text('📣', style: TextStyle(fontSize: 30)),
              title: const Text(
                'Enviar difusión',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                ),
              ),
              subtitle: const Text(
                'Emergencias, información y noticias para todos los usuarios',
                style: TextStyle(color: Colors.white),
              ),
              trailing: const Icon(Icons.send_rounded, color: Colors.white),
              onTap: () => showBroadcastDialog(context, ref),
            ),
          ),
        ),
        const SizedBox(height: 14),
        _StatGrid(
          cards: [
            StatCard(
              icon: Icons.inventory_2_outlined,
              color: const Color(0xFF10B981),
              value: nf.format(totalKg.round()),
              label: 'Kg recolectados ($month)',
            ),
            StatCard(
              icon: Icons.people_outline,
              color: ReciclameColors.indigo,
              value: residents == null ? '…' : nf.format(residents),
              label: 'Vecinos registrados',
            ),
            StatCard(
              icon: Icons.local_shipping_outlined,
              color: const Color(0xFFF59E0B),
              value: '$pending',
              label: 'Retiros pendientes',
            ),
            StatCard(
              icon: Icons.card_giftcard_outlined,
              color: const Color(0xFF8B5CF6),
              value: nf.format(redeemed),
              label: 'Puntos canjeados',
            ),
          ],
        ),
        const SizedBox(height: 14),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📊 Kg por material — $month ${now.year}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              for (final e in kgBy.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 92,
                        child: Text(
                          e.key.label.split(' ').first,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      Expanded(
                        child: Stack(
                          children: [
                            Container(
                              height: 18,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(9),
                              ),
                            ),
                            FractionallySizedBox(
                              widthFactor: (e.value / maxKg).clamp(0.02, 1),
                              child: Container(
                                height: 18,
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 6),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      ReciclameColors.indigo,
                                      Color(0xFF8B5CF6),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: e.value == 0
                                    ? null
                                    : Text(
                                        e.value.toStringAsFixed(0),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '🚚 Solicitudes de retiro recientes',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              if (pickups.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('Sin solicitudes.'),
                ),
              for (final p in pickups.take(4))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(p.type.label),
                  subtitle: Text(
                    '${DateFormat('d MMM yyyy', 'es').format(p.date)} · ${p.slot}',
                  ),
                  trailing: _StatusPill(p.status),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          key: const ValueKey('reporte-sma'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(60),
            side: const BorderSide(color: ReciclameColors.indigo, width: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          onPressed: () => _shareReport(records, kgBy, now, {
            for (final s in ref.read(sectorsProvider).value ?? const <Sector>[])
              s.id: s.name,
          }),
          icon: const Icon(Icons.description_outlined),
          label: const Text(
            'Descargar reporte mensual de residuos',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Planilla (CSV, se abre en Excel) con los kilos del mes por '
          'material y por sector, y el detalle de cada registro. Sirve de '
          'respaldo para declarar los residuos municipales (Ley 20.920).',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black45, fontSize: 12),
        ),
      ],
    );
  }

  /// Planilla CSV (se abre en Excel o Google Sheets) que se comparte por
  /// correo, WhatsApp o Drive con el menú de compartir del teléfono.
  Future<void> _shareReport(
    List<RecyclingRecord> records,
    Map<RecyclableMaterial, double> kgBy,
    DateTime now,
    Map<String, String> sectorNames,
  ) async {
    // Kg por sector y material.
    final bySector = <String, Map<RecyclableMaterial, double>>{};
    for (final r in records) {
      final name = sectorNames[r.sector] ?? 'Sin sector';
      final m = bySector.putIfAbsent(name, () => {});
      m[r.material] = (m[r.material] ?? 0) + r.kg;
    }
    final key = monthKey(now);
    final fmt = DateFormat('yyyy-MM-dd HH:mm');
    final b = StringBuffer()
      ..writeln('Reporte mensual de trazabilidad de residuos;$key')
      ..writeln('Ilustre Municipalidad de Isla de Pascua - Recíclame')
      ..writeln()
      ..writeln('Resumen por material;kg')
      ..writeAll([
        for (final e in kgBy.entries)
          '${e.key.label};${e.value.toStringAsFixed(2)}\n',
      ])
      ..writeln()
      ..writeln(
        'Resumen por sector;${RecyclableMaterial.values.map((m) => m.label).join(';')};Total kg',
      );
    for (final e in bySector.entries) {
      final total = e.value.values.fold<double>(0, (a, c) => a + c);
      b.writeln(
        '${e.key};${RecyclableMaterial.values.map((m) => (e.value[m] ?? 0).toStringAsFixed(2)).join(';')};${total.toStringAsFixed(2)}',
      );
    }
    b
      ..writeln()
      ..writeln('Fecha;Material;Kg;Puntos;Sector;Usuario');
    for (final r
        in records..sort((a, c) => a.createdAt.compareTo(c.createdAt))) {
      b.writeln(
        '${fmt.format(r.createdAt)};${r.material.label};'
        '${r.kg.toStringAsFixed(2)};${r.points};'
        '${sectorNames[r.sector] ?? ''};${r.uid}',
      );
    }
    // BOM para que Excel lea bien los tildes.
    final bytes = utf8.encode('﻿$b');
    await SharePlus.instance.share(
      ShareParams(
        subject: 'Reporte Recíclame $key',
        files: [
          XFile.fromData(
            bytes,
            mimeType: 'text/csv',
            name: 'reporte-reciclame-$key.csv',
          ),
        ],
        fileNameOverrides: ['reporte-reciclame-$key.csv'],
      ),
    );
  }
}

/// Indicadores en dos columnas, con la altura de su contenido.
class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.cards});
  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < cards.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: cards[i]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: i + 1 < cards.length
                        ? cards[i + 1]
                        : const SizedBox(),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill(this.status);
  final RequestStatus status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      RequestStatus.pendiente => (
        const Color(0xFFFEF3C7),
        const Color(0xFF92400E),
      ),
      RequestStatus.rechazado => (
        const Color(0xFFFEE2E2),
        const Color(0xFF991B1B),
      ),
      _ => (const Color(0xFFD1FAE5), const Color(0xFF065F46)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.label,
        style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }
}
