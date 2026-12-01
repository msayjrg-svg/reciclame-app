import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reciclame/app/app.dart';
import 'package:reciclame/core/connectivity/connectivity_provider.dart';

Future<void> _start(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [isOnlineProvider.overrideWith((ref) => Stream.value(true))],
      child: const ReciclameApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Iniciar sesión'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('residente llega al dashboard con puntos', (tester) async {
    await _start(tester);
    await tester.tap(find.byKey(const ValueKey('perfil-resident')));
    await tester.pumpAndSettle();
    expect(find.text('0 pts'), findsOneWidget);
    expect(find.text('Conectado'), findsOneWidget);
  });

  testWidgets('turista no ve puntos ni registro de reciclaje', (tester) async {
    await _start(tester);
    await tester.tap(find.byKey(const ValueKey('perfil-tourist')));
    await tester.pumpAndSettle();
    expect(find.text('Bienvenido a Rapa Nui'), findsOneWidget);
    expect(find.textContaining('pts'), findsNothing);
  });

  testWidgets('funcionario va al panel municipal', (tester) async {
    await _start(tester);
    await tester.tap(find.byKey(const ValueKey('perfil-municipal')));
    await tester.pumpAndSettle();
    expect(find.text('Panel Municipal'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
