# Recíclame

Aplicación móvil gamificada para la gestión de residuos en Rapa Nui, con
persistencia sin conexión y tres perfiles de usuario (residente,
turista/visitante y funcionario municipal). Proyecto de título.

**Stack:** Flutter (Dart) · Riverpod · go_router · Firebase (Auth, Cloud
Firestore con caché offline, Cloud Functions, Cloud Messaging).

## Estructura

```
lib/
  app/            # App, tema y rutas (con control de acceso por rol)
  core/           # Conectividad y widgets compartidos
  features/
    auth/         # Bienvenida, selección de perfil (RF-01), sesión
    home/         # Barra inferior y dashboard
    recycling/    # Materiales y cálculo de puntos (RF-03, RF-08)
test/             # Pruebas unitarias y de widgets
firestore.rules   # Reglas de seguridad por rol
firebase.json     # Configuración de emuladores
```

## Etapas

| Etapa | Contenido | RF |
|---|---|---|
| 0 | Base del proyecto, tema, navegación, perfiles, CI | — |
| 1 | Firebase Auth, roles con custom claims | RF-01 |
| 2 | Registro de reciclaje sin conexión, puntos, dashboard, historial | RF-08, RF-07 |
| 3 | Niveles, insignias, misión del día | RF-03 |
| 4 | Recompensas y canje, retiros a domicilio, notificaciones | RF-09, RF-06 |
| 5 | Mapa de puntos limpios offline, educación, idiomas | RF-02, RF-05 |
| 6 | Equipos vecinales y ranking | RF-04 |
| 7 | Panel municipal web y reportes | RF-09 |
| 8 | Vanaŋa (opcional), pruebas de aceptación, publicación | — |

## Desarrollo

```bash
flutter pub get
flutter test
flutter run            # en un emulador o teléfono Android
```

Firebase se conecta en la etapa 1 con `flutterfire configure`.
