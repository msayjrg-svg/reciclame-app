import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/error_view.dart';
import '../../auth/data/auth_repository.dart';
import '../data/recycling_repository.dart';
import '../domain/recycling_record.dart';

final historyProvider = StreamProvider<List<RecyclingRecord>>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return Stream.value(const []);
  return ref.watch(recyclingRepositoryProvider).watchHistory(uid);
});

/// Historial de registros (RF-07).
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historyProvider);
    final fmt = DateFormat('d MMM yyyy, HH:mm', 'es');
    return Scaffold(
      appBar: AppBar(title: const Text('Historial de registros')),
      body: history.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            ErrorView(message: 'No se pudo cargar el historial.', error: e),
        data: (items) => items.isEmpty
            ? const Center(child: Text('Aún no registras reciclaje.'))
            : ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final r = items[i];
                  return ListTile(
                    title: Text('${r.material.label} · ${r.kg} kg'),
                    subtitle: Text(fmt.format(r.createdAt)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (r.pendingSync)
                          const Tooltip(
                            message: 'Pendiente de sincronizar',
                            child: Icon(Icons.cloud_upload_outlined, size: 18),
                          ),
                        const SizedBox(width: 6),
                        Text(
                          '+${r.points} pts',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
