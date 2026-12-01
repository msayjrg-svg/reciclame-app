import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/user_role.dart';

/// Sesión local mientras no está conectado Firebase Auth (etapa 1).
class SessionController extends Notifier<UserRole?> {
  @override
  UserRole? build() => null;

  void selectRole(UserRole role) => state = role;
  void signOut() => state = null;
}

final sessionProvider = NotifierProvider<SessionController, UserRole?>(
  SessionController.new,
);
