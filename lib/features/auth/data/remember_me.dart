import 'package:shared_preferences/shared_preferences.dart';

/// "Recordarme": guarda solo el CORREO en el teléfono para no tener que
/// escribirlo de nuevo. La contraseña nunca se guarda aquí (sería
/// inseguro); de eso se encarga el gestor de contraseñas del teléfono.
/// La sesión de Firebase ya queda abierta hasta que se cierra sesión.
class RememberMe {
  static const _key = 'recordar_correo';

  /// Correo guardado, o null si no se marcó "Recordarme".
  static Future<String?> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key);
  }

  /// Guarda el correo si [remember] es true; si no, lo borra.
  static Future<void> save(String email, {required bool remember}) async {
    final prefs = await SharedPreferences.getInstance();
    if (remember) {
      await prefs.setString(_key, email.trim());
    } else {
      await prefs.remove(_key);
    }
  }
}
