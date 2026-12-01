import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/notifications/reminder_service.dart';
import '../../../core/widgets/feedback.dart';
import '../../auth/data/auth_repository.dart';
import '../data/pickup_repository.dart';
import '../domain/pickup_request.dart';

final myPickupsProvider = StreamProvider<List<PickupRequest>>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return Stream.value(const []);
  return ref.watch(pickupRepositoryProvider).watchMine(uid);
});

/// Programar retiro a domicilio.
class PickupScreen extends ConsumerStatefulWidget {
  const PickupScreen({super.key});

  @override
  ConsumerState<PickupScreen> createState() => _PickupScreenState();
}

class _PickupScreenState extends ConsumerState<PickupScreen> {
  final _form = GlobalKey<FormState>();
  final _address = TextEditingController();
  final _notes = TextEditingController();
  PickupType _type = PickupType.reciclables;
  DateTime? _date;
  String _slot = PickupSlots.all[1];

  @override
  void dispose() {
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      firstDate: now.add(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 60)),
      initialDate: _date ?? now.add(const Duration(days: 1)),
      selectableDayPredicate: (d) => d.weekday != DateTime.sunday,
      locale: const Locale('es'),
    );
    if (d != null) setState(() => _date = d);
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    if (_date == null) {
      showSnack(context, 'Elige la fecha del retiro.');
      return;
    }
    final profile = ref.read(currentProfileProvider).value!;
    final id = ref
        .read(pickupRepositoryProvider)
        .request(
          uid: profile.uid,
          userName: profile.name,
          type: _type,
          address: _address.text,
          date: _date!,
          slot: _slot,
          notes: _notes.text,
        );
    ref
        .read(reminderServiceProvider)
        .schedulePickupReminder(
          id: id.hashCode,
          pickupDate: _date!,
          slot: _slot,
        );
    showSnack(context, 'Solicitud enviada. Te recordaremos el día anterior.');
    setState(() {
      _date = null;
      _notes.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat("EEEE d 'de' MMMM", 'es');
    final mine = ref.watch(myPickupsProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(title: const Text('Programar retiro')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<PickupType>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Tipo de retiro'),
              items: [
                for (final t in PickupType.values)
                  DropdownMenuItem(value: t, child: Text(t.label)),
              ],
              onChanged: (t) => setState(() => _type = t!),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _address,
              decoration: const InputDecoration(
                labelText: 'Dirección o referencia',
                hintText: 'Ej: Te Pito o Te Henua S/N',
              ),
              validator: (v) =>
                  (v ?? '').trim().length < 4 ? 'Indica dónde retirar' : null,
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_month),
              title: Text(_date == null ? 'Elegir fecha' : fmt.format(_date!)),
              subtitle: const Text('Lunes a sábado'),
              onTap: _pickDate,
            ),
            DropdownButtonFormField<String>(
              initialValue: _slot,
              decoration: const InputDecoration(labelText: 'Bloque horario'),
              items: [
                for (final s in PickupSlots.all)
                  DropdownMenuItem(value: s, child: Text(s)),
              ],
              onChanged: (s) => setState(() => _slot = s!),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              decoration: const InputDecoration(
                labelText: 'Comentarios (opcional)',
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _submit,
              child: const Text('Confirmar solicitud'),
            ),
            if (mine.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                'Mis retiros',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              for (final p in mine)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('${fmt.format(p.date)} · ${p.slot}'),
                  subtitle: Text(p.type.label),
                  trailing: p.pendingSync
                      ? const Icon(Icons.cloud_upload_outlined)
                      : Chip(label: Text(p.status.label)),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
