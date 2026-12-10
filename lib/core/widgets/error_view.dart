import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

/// Muestra un error con su código, para poder diagnosticarlo desde una
/// captura de pantalla.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.error});

  final String message;
  final Object error;

  @override
  Widget build(BuildContext context) {
    final detail = error is FirebaseException
        ? '${(error as FirebaseException).code}: ${(error as FirebaseException).message ?? ''}'
        : error.toString();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 40),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            SelectableText(
              detail,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
