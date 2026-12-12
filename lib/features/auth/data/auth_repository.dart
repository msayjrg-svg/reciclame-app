import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../../firebase_options.dart';
import '../../profile/domain/user_profile.dart';
import '../domain/user_role.dart';

/// Inicio de sesión con correo/contraseña o Google (Firebase Auth).
class AuthRepository {
  AuthRepository(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  bool _googleReady = false;

  Stream<User?> authStateChanges() => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String? municipalCode,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await cred.user!.updateDisplayName(name.trim());
    try {
      await createProfile(
        uid: cred.user!.uid,
        name: name.trim(),
        email: email.trim(),
        role: role,
        municipalCode: municipalCode,
      );
    } on FirebaseException catch (e) {
      // Si el código municipal no es válido, no se deja una cuenta a medias.
      await cred.user!.delete();
      if (e.code == 'permission-denied' && role == UserRole.municipal) {
        throw MunicipalCodeError();
      }
      rethrow;
    }
  }

  Future<void> signInWithEmail(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  /// Si es la primera vez, la cuenta queda sin perfil y la app pide elegirlo.
  ///
  /// 1) Selector nativo de cuentas de Google del teléfono (Credential
  ///    Manager). Es el camino estándar en Android y usa la huella SHA-1
  ///    registrada en Firebase.
  /// 2) Si falla (no cancelado), se intenta con la pestaña de Chrome de
  ///    Firebase. Si ambos fallan se muestra el detalle técnico de los dos.
  Future<void> signInWithGoogle() async {
    if (kIsWeb) {
      await _auth.signInWithProvider(_googleProvider());
      return;
    }
    Object nativeError;
    try {
      await _signInWithNativeGoogle();
      return;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw GoogleLoginError('Inicio con Google cancelado.');
      }
      nativeError = e;
    } catch (e) {
      nativeError = e;
    }
    debugPrint('Google (nativo) falló: ${_describe(nativeError)}');
    try {
      await _auth.signInWithProvider(_googleProvider());
    } on FirebaseAuthException catch (e) {
      if (_isCancel(e.code)) {
        throw GoogleLoginError('Inicio con Google cancelado.');
      }
      throw GoogleLoginError(
        'No se pudo entrar con Google.\n'
        'Selector nativo: ${_describe(nativeError)}\n'
        'Firebase: ${e.code}${e.message == null ? '' : ' – ${e.message}'}',
      );
    }
  }

  static GoogleAuthProvider _googleProvider() => GoogleAuthProvider()
    ..addScope('email')
    ..setCustomParameters({'prompt': 'select_account'});

  static bool _isCancel(String code) => const {
    'web-context-canceled',
    'canceled',
    'cancelled',
    'user-cancelled',
    'popup-closed-by-user',
  }.contains(code);

  static String _describe(Object e) => switch (e) {
    GoogleSignInException(:final code, :final description) =>
      '${code.name}${description == null ? '' : ' – $description'}',
    FirebaseAuthException(:final code, :final message) =>
      '$code${message == null ? '' : ' – $message'}',
    _ => '$e',
  };

  Future<void> _signInWithNativeGoogle() async {
    final google = GoogleSignIn.instance;
    if (!_googleReady) {
      await google.initialize(
        clientId: defaultTargetPlatform == TargetPlatform.iOS
            ? GoogleClientIds.ios
            : null,
        serverClientId: GoogleClientIds.server,
      );
      _googleReady = true;
    }
    final account = await google.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw StateError(
        'Google no entregó idToken (revisar el cliente web en Firebase).',
      );
    }
    await _auth.signInWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    );
  }

  /// ¿El usuario ya tiene su perfil en Firestore?
  Future<bool> hasProfile(String uid) async =>
      (await _db.collection(Col.usuarios).doc(uid).get()).exists;

  /// Residente y turista se crean libremente. El funcionario municipal
  /// necesita el código que la municipalidad guarda en `privado/municipal`
  /// (las reglas de Firestore lo comparan; nadie puede leerlo desde la app).
  Future<void> createProfile({
    required String uid,
    required String name,
    required String email,
    required UserRole role,
    String? municipalCode,
  }) {
    if (role == UserRole.municipal &&
        (municipalCode == null || municipalCode.trim().isEmpty)) {
      throw MunicipalCodeError();
    }
    return _db.collection(Col.usuarios).doc(uid).set({
      ...UserProfile.newUserData(name: name, email: email, role: role),
      if (role == UserRole.municipal) 'codigoMunicipal': municipalCode!.trim(),
    });
  }

  Future<void> signOut() async {
    await _auth.signOut();
    if (_googleReady) await GoogleSignIn.instance.signOut();
  }
}

final authRepositoryProvider = Provider(
  (ref) => AuthRepository(
    ref.watch(firebaseAuthProvider),
    ref.watch(firestoreProvider),
  ),
);

final authStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);

/// Perfil del usuario conectado; `null` si no hay sesión o aún no eligió perfil.
final currentProfileProvider = StreamProvider<UserProfile?>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(null);
  return ref
      .watch(firestoreProvider)
      .collection(Col.usuarios)
      .doc(user.uid)
      .snapshots()
      .map((s) => s.exists ? UserProfile.fromDoc(s) : null);
});

/// Mensajes de error de Firebase Auth en español.
/// Error de Google con el detalle técnico, para poder diagnosticarlo.
class GoogleLoginError implements Exception {
  GoogleLoginError(this.message);
  final String message;
  @override
  String toString() => message;
}

/// El código de funcionario no coincide con el de la municipalidad.
class MunicipalCodeError implements Exception {}

String authErrorMessage(Object e) {
  if (e is GoogleLoginError) return e.message;
  if (e is MunicipalCodeError) {
    return 'El código de funcionario no es válido. Pídelo a la Municipalidad.';
  }
  if (e is FirebaseAuthException) {
    return switch (e.code) {
      'invalid-email' => 'El correo no es válido.',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' => 'Correo o contraseña incorrectos.',
      'email-already-in-use' => 'Ya existe una cuenta con ese correo.',
      'weak-password' => 'La contraseña debe tener al menos 6 caracteres.',
      'network-request-failed' =>
        'Sin conexión. Para ingresar la primera vez necesitas internet.',
      'operation-not-allowed' =>
        'El ingreso con Google no está activado en Firebase '
            '(Authentication › Método de acceso › Google).',
      'account-exists-with-different-credential' =>
        'Ese correo ya tiene cuenta con contraseña. Ingresa con tu correo '
            'y contraseña.',
      _ => 'No se pudo completar: ${e.message ?? e.code}',
    };
  }
  if (e is GoogleSignInException &&
      e.code == GoogleSignInExceptionCode.canceled) {
    return 'Inicio con Google cancelado.';
  }
  return 'Ocurrió un error inesperado: $e';
}
