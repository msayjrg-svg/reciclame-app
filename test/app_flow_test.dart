import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reciclame/app/app.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:reciclame/core/connectivity/connectivity_provider.dart';
import 'package:reciclame/core/firebase/firebase_providers.dart';
import 'package:reciclame/features/auth/domain/user_role.dart';
import 'package:reciclame/features/community/domain/sector.dart';
import 'package:reciclame/features/profile/domain/user_profile.dart';

Future<FakeFirebaseFirestore> _start(
  WidgetTester tester,
  UserRole? role, {
  bool signedIn = true,
}) async {
  // Pantalla de teléfono (390 x 844), como la del prototipo.
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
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
          MockFirebaseAuth(signedIn: signedIn, mockUser: user),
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
  setUp(() => SharedPreferences.setMockInitialValues({}));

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
    expect(find.text('2 kg'), findsOneWidget, reason: 'kilos del mes');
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
    await tester.ensureVisible(find.byKey(const ValueKey('ir-recompensas')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ir-recompensas')));
    await tester.pumpAndSettle();
    expect(find.text('⭐ 200 pts'), findsOneWidget);
    // Calcula cuánto falta para cada canje con el saldo actual.
    expect(
      find.text('Te faltan\n200 pts', skipOffstage: false),
      findsOneWidget,
      reason: 'bolsas',
    );
    expect(
      find.text('Te faltan\n4.800 pts', skipOffstage: false),
      findsOneWidget,
    );
    await db.doc('usuarios/u1').update({'puntos': 900});
    await tester.pumpAndSettle();
    expect(
      find.text('Te faltan\n100 pts', skipOffstage: false),
      findsOneWidget,
      reason: 'plantas',
    );
  });

  testWidgets('perfil muestra insignia y CO₂ evitado', (tester) async {
    final db = await _start(tester, UserRole.resident);
    await db.doc('usuarios/u1').update({
      'registros': 1,
      'kgTotal': 2.0,
      'kgPorMaterial': {'aluminum': 2.0},
    });
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('🏅 Huella'), findsOneWidget);
    expect(find.text('18.0 kg'), findsOneWidget, reason: '2 kg de latas');
  });

  testWidgets('vecino se une a su sector y su reciclaje suma al sector', (
    tester,
  ) async {
    final db = await _start(tester, UserRole.resident);
    await db.doc('sectores/tahai').set(Sector.newData('Tahai'));
    await db.doc('sectores/moeroa').set(Sector.newData('Moeroa'));
    await tester.tap(find.text('Comunidad'));
    await tester.pumpAndSettle();
    expect(find.text('Sector Tahai'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('unirse-sector')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tahai').last);
    await tester.pumpAndSettle();
    expect((await db.doc('usuarios/u1').get()).data()!['sector'], 'tahai');
    expect((await db.doc('sectores/tahai').get()).data()!['vecinos'], 1);
    expect(find.text('Tu equipo'), findsOneWidget);

    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ir-registrar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('material-glass')));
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
    await tester.tap(find.byKey(const ValueKey('registrar')));
    await tester.pumpAndSettle();
    final sector = (await db.doc('sectores/tahai').get()).data()!;
    expect(sector['puntos'], 100);
    expect((sector['kgMes'] as Map).values.single, 1);
  });

  testWidgets('aviso municipal aparece en la campanita', (tester) async {
    final db = await _start(tester, UserRole.resident);
    await db.collection('avisos').add({
      'titulo': 'Corte de agua',
      'texto': 'Mañana de 9 a 12 en Hanga Roa.',
      'tipo': 'emergencia',
      'creadoEn': Timestamp.now(),
    });
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('campanita')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('campanita')));
    await tester.pumpAndSettle();
    expect(find.text('Corte de agua'), findsOneWidget);
    await tester.tap(find.text('Marcar leídas'));
    await tester.pumpAndSettle();
    expect(
      (await db.doc('usuarios/u1').get()).data()!['avisosLeidosHasta'],
      isNotNull,
    );
  });

  testWidgets('turista parte en el mapa y puede cambiar a inglés', (
    tester,
  ) async {
    final db = await _start(tester, UserRole.tourist);
    expect(find.text('Puntos limpios'), findsWidgets);
    expect(find.byKey(const ValueKey('punto-cercano')), findsOneWidget);
    expect(find.text('Mi visita'), findsOneWidget);
    expect(find.text('Comunidad'), findsNothing);
    expect(find.textContaining('pts'), findsNothing);
    // El turista también tiene a Vanaŋa flotante (ya no en la barra).
    expect(find.byKey(const ValueKey('vananga-fab')), findsOneWidget);

    await tester.tap(find.text('Mi visita'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('idioma-en')));
    await tester.pumpAndSettle();
    expect((await db.doc('usuarios/u1').get()).data()!['idioma'], 'en');
    expect(find.text('My visit'), findsWidgets);
    expect(find.text('Recycling points'), findsOneWidget);
  });

  testWidgets('Vanaŋa flotante aparece y abre el chat', (tester) async {
    await _start(tester, UserRole.resident);
    expect(find.byKey(const ValueKey('vananga-fab')), findsOneWidget);
    // Se puede arrastrar: al soltarlo queda pegado al borde izquierdo.
    final before = tester.getTopLeft(find.byKey(const ValueKey('vananga-fab')));
    await tester.drag(
      find.byKey(const ValueKey('vananga-fab')),
      const Offset(-250, -200),
    );
    await tester.pumpAndSettle();
    final after = tester.getTopLeft(find.byKey(const ValueKey('vananga-fab')));
    expect(after.dx, lessThan(20));
    expect(after.dy, lessThan(before.dy));
    await tester.tap(find.byKey(const ValueKey('vananga-fab')));
    await tester.pumpAndSettle();
    expect(find.text('Asistente de lengua rapanui'), findsOneWidget);
    await tester.tap(find.text('¿Cómo se dice gracias?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Maururu'), findsOneWidget);
    expect(find.byKey(const ValueKey('vananga-fab')), findsNothing);
  });

  testWidgets('funcionario entra al panel municipal', (tester) async {
    await _start(tester, UserRole.municipal);
    expect(find.textContaining('Panel Municipal'), findsOneWidget);
    expect(find.text('Retiros pendientes'), findsOneWidget);
    expect(find.text('Turistas registrados'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byKey(const ValueKey('vananga-fab')), findsNothing);
  });

  testWidgets('ingreso: pantalla inicial, perfil y luego acceso', (
    tester,
  ) async {
    await _start(tester, null, signedIn: false);
    expect(find.text('RECÍCLAME'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('comenzar')));
    await tester.pumpAndSettle();
    expect(find.text('¿Cuál es tu perfil?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('perfil-resident')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ingresar')), findsOneWidget);
    expect(find.byKey(const ValueKey('google')), findsOneWidget);
    expect(find.byKey(const ValueKey('recordarme')), findsOneWidget);
    expect(find.text('¿Olvidaste tu contraseña?'), findsOneWidget);
    // El ojo muestra y oculta la contraseña escrita.
    EditableText pass() => tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const ValueKey('login-password')),
        matching: find.byType(EditableText),
      ),
    );
    expect(pass().obscureText, isTrue);
    await tester.tap(find.byKey(const ValueKey('ver-contrasena')));
    await tester.pump();
    expect(pass().obscureText, isFalse);
    await tester.ensureVisible(find.byKey(const ValueKey('crear-cuenta')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('crear-cuenta')));
    await tester.pumpAndSettle();
    expect(find.text('Crear cuenta · Residente'), findsOneWidget);

    // El funcionario solo inicia sesión (su cuenta la crea el municipio).
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('perfil-municipal')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('perfil-municipal')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ingresar')), findsOneWidget);
    expect(find.byKey(const ValueKey('google')), findsNothing);
    await tester.ensureVisible(find.byKey(const ValueKey('crear-cuenta')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('crear-cuenta')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('codigo-municipal')), findsOneWidget);
    expect(find.byKey(const ValueKey('google')), findsNothing);
  });

  testWidgets('funcionario envía una difusión', (tester) async {
    final db = await _start(tester, UserRole.municipal);
    // El botón flota en todas las pestañas y se puede mover.
    await tester.tap(find.text('Comunidad'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('enviar-difusion')), findsOneWidget);
    final before = tester.getTopLeft(
      find.byKey(const ValueKey('enviar-difusion')),
    );
    await tester.drag(
      find.byKey(const ValueKey('enviar-difusion')),
      const Offset(300, -250),
    );
    await tester.pumpAndSettle();
    final after = tester.getTopLeft(
      find.byKey(const ValueKey('enviar-difusion')),
    );
    expect(after.dx, greaterThan(before.dx));
    expect(after.dy, lessThan(before.dy));
    await tester.tap(find.byKey(const ValueKey('enviar-difusion')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Corte de luz');
    await tester.enterText(find.byType(TextField).last, 'Hoy de 14 a 16 h.');
    await tester.tap(find.text('Enviar'));
    await tester.pumpAndSettle();
    final avisos = (await db.collection('avisos').get()).docs;
    expect(avisos.single.data()['titulo'], 'Corte de luz');
  });

  testWidgets('cuenta nueva de Google debe elegir perfil', (tester) async {
    final db = await _start(tester, null);
    expect(find.text('¿Cuál es tu perfil?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('perfil-tourist')));
    await tester.pumpAndSettle();
    expect((await db.doc('usuarios/u1').get()).data()!['rol'], 'tourist');
    expect(find.text('Mi visita'), findsOneWidget);
  });

  testWidgets('Educación muestra videos sugeridos sin cargar datos', (
    tester,
  ) async {
    await _start(tester, UserRole.resident);
    await tester.tap(find.text('Educación'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Videos'));
    await tester.pumpAndSettle();
    expect(find.textContaining('La Ruta del Plástico'), findsOneWidget);
  });
}
