import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reciclame/app/app.dart';
import 'package:reciclame/core/connectivity/connectivity_provider.dart';
import 'package:reciclame/core/firebase/firebase_providers.dart';
import 'package:reciclame/features/auth/domain/user_role.dart';
import 'package:reciclame/features/profile/domain/user_profile.dart';

Future<FakeFirebaseFirestore> _start(
  WidgetTester tester,
  UserRole? role,
) async {
  final db = FakeFirebaseFirestore();
  final user = MockUser(
    uid: 'u1',
    email: 'u@x.cl',
    displayName: 'Ana Pakarati',
  );
  if (role != null) {
    await db
        .doc('usuarios/u1')
        .set(
          UserProfile.newUserData(
            name: 'Ana Pakarati',
            email: 'u@x.cl',
            role: role,
          )..['creadoEn'] = Timestamp.now(),
        );
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        firestoreProvider.overrideWithValue(db),
        firebaseAuthProvider.overrideWithValue(
          MockFirebaseAuth(signedIn: true, mockUser: user),
        ),
        isOnlineProvider.overrideWith((ref) => Stream.value(true)),
      ],
      child: const ReciclameApp(),
    ),
  );
  await tester.pumpAndSettle();
  return db;
}

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  testWidgets('residente registra reciclaje y ve sus puntos', (tester) async {
    final db = await _start(tester, UserRole.resident);
    expect(find.text('0 pts'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('ir-registrar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('material-glass')));
    await tester.enterText(find.byKey(const ValueKey('kg')), '2');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('registrar')),
      200,
      scrollable: find
          .ancestor(
            of: find.byKey(const ValueKey('material-glass')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Registrar (+200 pts)'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('registrar')));
    await tester.pumpAndSettle();

    expect(find.text('200 pts'), findsOneWidget);
    expect(find.text('2.0 kg'), findsOneWidget);
    expect(find.text('Huella'), findsOneWidget, reason: 'primera insignia');
    expect(
      (await db.collection('registros_reciclaje').get()).docs,
      hasLength(1),
    );

    // Recompensas se abre desde los accesos del Inicio (no en la barra).
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Recompensas'),
      ),
      findsNothing,
    );
    await tester.ensureVisible(find.byIcon(Icons.card_giftcard));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.card_giftcard));
    await tester.pumpAndSettle();
    expect(find.text('⭐ 200 pts'), findsOneWidget);
  });

  testWidgets('turista ve mapa y educación, sin puntos', (tester) async {
    await _start(tester, UserRole.tourist);
    expect(find.text('Bienvenido a Rapa Nui'), findsOneWidget);
    expect(find.textContaining('pts'), findsNothing);
    expect(find.text('Ver puntos de reciclaje cercanos'), findsOneWidget);
    expect(find.text('Recompensas'), findsNothing);
  });

  testWidgets('Vanaŋa flotante aparece y abre el chat', (tester) async {
    await _start(tester, UserRole.tourist);
    expect(find.byKey(const ValueKey('vananga-fab')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('vananga-fab')));
    await tester.pumpAndSettle();
    expect(find.text('Traductor Rapa Nui'), findsOneWidget);
    expect(find.byKey(const ValueKey('vananga-fab')), findsNothing);
  });

  testWidgets('funcionario entra al panel municipal', (tester) async {
    await _start(tester, UserRole.municipal);
    expect(find.text('Panel Municipal'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byKey(const ValueKey('vananga-fab')), findsNothing);
  });

  testWidgets('cuenta nueva de Google debe elegir perfil', (tester) async {
    final db = await _start(tester, null);
    expect(find.text('¿Cuál es tu perfil?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('perfil-tourist')));
    await tester.pumpAndSettle();
    expect((await db.doc('usuarios/u1').get()).data()!['rol'], 'tourist');
    expect(find.text('Bienvenido a Rapa Nui'), findsOneWidget);
  });
}
