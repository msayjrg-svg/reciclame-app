// Configuración de Firebase del proyecto reciclame-bcea2.
// Generado a partir de google-services.json y GoogleService-Info.plist
// (equivalente a `flutterfire configure`).
// ignore_for_file: lines_longer_than_80_chars
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

abstract final class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => ios,
    TargetPlatform.android => android,
    _ => throw UnsupportedError(
      'Recíclame solo está configurado para Android e iOS.',
    ),
  };

  static const android = FirebaseOptions(
    apiKey: 'AIzaSyAtMhOKUDLPKasLAReXSIL8PaiQ-GBw6DQ',
    appId: '1:1039349557314:android:36403b392c018614c525db',
    messagingSenderId: '1039349557314',
    projectId: 'reciclame-bcea2',
    storageBucket: 'reciclame-bcea2.firebasestorage.app',
  );

  static const ios = FirebaseOptions(
    apiKey: 'AIzaSyAfmELUr2rRHSUvTcWJIaUB69mABosQMiU',
    appId: '1:1039349557314:ios:a21d83e79649a185c525db',
    messagingSenderId: '1039349557314',
    projectId: 'reciclame-bcea2',
    storageBucket: 'reciclame-bcea2.firebasestorage.app',
    iosClientId: '1039349557314-4l2ceoto7kb6rjijd9btfq638kmiluc6.apps.googleusercontent.com',
    iosBundleId: 'cl.reciclame.app',
  );
}

/// Clientes OAuth para "Continuar con Google".
abstract final class GoogleClientIds {
  /// Cliente web (tipo 3): Android lo usa para obtener el idToken.
  static const server =
      '1039349557314-s1lduh5pfugdm032va4gnrai0dh9fjoa.apps.googleusercontent.com';
  static const ios =
      '1039349557314-4l2ceoto7kb6rjijd9btfq638kmiluc6.apps.googleusercontent.com';
}
