/// Versión de la compilación (el commit), entregada por CI con
/// `--dart-define=APP_VERSION=...`. Sirve para saber qué APK está instalado.
const appVersion = String.fromEnvironment('APP_VERSION', defaultValue: 'dev');
