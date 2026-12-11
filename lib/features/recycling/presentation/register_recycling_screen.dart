import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/connectivity/connectivity_provider.dart';
import '../../../core/widgets/feedback.dart';
import '../../auth/data/auth_repository.dart';
import '../data/recycling_repository.dart';
import '../domain/points_calculator.dart';
import '../domain/recyclable_material.dart';

/// Registrar reciclaje (caso de uso central, RF-03 + RF-08).
class RegisterRecyclingScreen extends ConsumerStatefulWidget {
  const RegisterRecyclingScreen({super.key, this.initialMaterial});

  /// Material ya elegido (por ejemplo, desde la misión del día).
  final RecyclableMaterial? initialMaterial;

  @override
  ConsumerState<RegisterRecyclingScreen> createState() =>
      _RegisterRecyclingScreenState();
}

class _RegisterRecyclingScreenState
    extends ConsumerState<RegisterRecyclingScreen> {
  static const _icons = {
    RecyclableMaterial.glass: Icons.wine_bar_outlined,
    RecyclableMaterial.plastic: Icons.local_drink_outlined,
    RecyclableMaterial.paper: Icons.inventory_2_outlined,
    RecyclableMaterial.aluminum: Icons.sports_bar_outlined,
    RecyclableMaterial.organic: Icons.eco_outlined,
  };

  late RecyclableMaterial? _material = widget.initialMaterial;
  double _kg = 1;
  late final _kgCtrl = TextEditingController(text: '1');
  bool _saving = false;

  @override
  void dispose() {
    _kgCtrl.dispose();
    super.dispose();
  }

  void _setKg(double v) {
    final clamped =
        (v.clamp(0.1, PointsCalculator.maxKgPerRecord) * 10).round() / 10;
    setState(() => _kg = clamped);
    _kgCtrl.text = clamped.toStringAsFixed(1).replaceAll('.0', '');
  }

  Future<void> _save() async {
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null || _material == null) return;
    setState(() => _saving = true);
    final online = ref.read(isOnlineProvider).value ?? true;
    try {
      final points = await ref
          .read(recyclingRepositoryProvider)
          .register(
            uid: uid,
            material: _material!,
            kg: _kg,
            table: ref.read(pointsTableProvider).value,
            sector: ref.read(currentProfileProvider).value?.sector,
          );
      if (!mounted) return;
      showSnack(
        context,
        online
            ? '¡Ganaste $points pts! Gracias por cuidar Rapa Nui.'
            : 'Guardado sin conexión: +$points pts. Se sincronizará al volver la señal.',
      );
      context.pop();
    } on ArgumentError {
      showSnack(context, 'Revisa la cantidad de kilos.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final table = ref.watch(pointsTableProvider).value ?? PointsTable.defaults;
    final online = ref.watch(isOnlineProvider).value ?? true;
    final preview = _material == null
        ? null
        : PointsCalculator.pointsFor(table.rate(_material!), _kg);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar reciclaje'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Icon(online ? Icons.wifi : Icons.wifi_off),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '¿Qué material reciclaste?',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          for (final m in RecyclableMaterial.values)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: _material == m
                      ? Theme.of(context).colorScheme.primary
                      : Colors.transparent,
                  width: 2,
                ),
              ),
              child: ListTile(
                key: ValueKey('material-${m.name}'),
                leading: Icon(_icons[m]),
                title: Text(m.label),
                trailing: Text('${table.rate(m)} pts/kg'),
                onTap: () => setState(() => _material = m),
              ),
            ),
          const SizedBox(height: 16),
          Text(
            '¿Cuántos kilos?',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton.outlined(
                onPressed: () => _setKg(_kg - 0.5),
                icon: const Icon(Icons.remove),
              ),
              Expanded(
                child: TextField(
                  key: const ValueKey('kg'),
                  controller: _kgCtrl,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(suffixText: 'kg'),
                  onChanged: (v) {
                    final parsed = double.tryParse(v.replaceAll(',', '.'));
                    if (parsed != null &&
                        parsed > 0 &&
                        parsed <= PointsCalculator.maxKgPerRecord) {
                      setState(() => _kg = parsed);
                    }
                  },
                ),
              ),
              IconButton.outlined(
                onPressed: () => _setKg(_kg + 0.5),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Registro autodeclarado. Máximo ${PointsCalculator.maxKgPerRecord.toInt()} kg por registro.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 24),
          FilledButton(
            key: const ValueKey('registrar'),
            onPressed: _material == null || _saving ? null : _save,
            child: Text(
              preview == null
                  ? 'Elige un material'
                  : 'Registrar (+$preview pts)',
            ),
          ),
          TextButton(
            onPressed: () => context.push('/inicio/historial'),
            child: const Text('Historial de registros'),
          ),
        ],
      ),
    );
  }
}
