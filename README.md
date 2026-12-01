# Recíclame

Aplicación móvil gamificada para la gestión de residuos en Rapa Nui, con
persistencia sin conexión y tres perfiles de usuario (residente,
turista/visitante y funcionario municipal). Proyecto de título.

**Stack:** Flutter (Dart) · Riverpod · go_router · Firebase (Auth, Cloud
Firestore con caché offline, Cloud Functions, Cloud Messaging).

## Funcionalidades del MVP (2 semanas)

| Módulo | Estado | RF |
|---|---|---|
| Registro con correo o Google y selección de perfil | Listo | RF-01 |
| Registro de reciclaje sin conexión y suma de puntos | Listo | RF-08 |
| Niveles (Explorador, Especialista, Guardián) e insignias (Huella, Sendero, Camino) | Listo | RF-03 |
| Historial e impacto personal | Listo | RF-07 |
| Catálogo de recompensas editable y canje | Listo | RF-09 |
| Retiro a domicilio con recordatorio local | Listo | RF-06 (parcial) |
| Mapa de puntos limpios en tiempo real con "Cómo llegar" | Listo | RF-02 |
| Educación: guías, trivias y videos | Listo | RF-05 |
| Vanaŋa (glosario básico, por afinar) | Básico | — |
| Panel municipal en la app (canjes, retiros, recompensas) | Básico | RF-09 |
| Equipos vecinales y ranking | Pendiente | RF-04 |

## Arquitectura

- **Flutter** con Riverpod (estado) y go_router (rutas con control de acceso por perfil).
- **Firebase plan Spark (gratis):** Authentication, Cloud Firestore con caché offline ilimitada.
- **Sin Cloud Functions:** los puntos se suman desde la app en una escritura atómica
  (registro + usuario) y las reglas de Firestore verifican que los puntos
  correspondan a kilos × tasa del material. Ver `firestore.rules`.
- **Offline (RF-08):** los registros usan `WriteBatch` con ID generado en el teléfono;
  quedan en cola y se sincronizan solos. Los canjes usan transacción (requieren señal).
- **Mapa:** OpenStreetMap (flutter_map) con caché de teselas; la ruta se abre en
  Google Maps / Apple Maps.

```
lib/
  app/           App, tema y rutas
  core/          Firebase, conectividad, notificaciones, widgets
  features/
    auth/        Bienvenida, ingreso, registro, perfil (RF-01)
    recycling/   Registro de reciclaje, puntos, historial
    gamification/ Niveles e insignias
    rewards/     Recompensas y canjes
    pickup/      Retiro a domicilio
    map/         Puntos limpios
    education/   Guías, trivias, videos
    assistant/   Vanaŋa
    profile/     Mi perfil
    admin/       Panel municipal y datos iniciales
test/             Pruebas de la app (flutter test)
firestore-tests/  Pruebas de reglas con el emulador (npm test)
```

## Puesta en marcha

1. Copiar `google-services.json` a `android/app/` y `GoogleService-Info.plist` a `ios/Runner/`.
2. Publicar las reglas: `firebase deploy --only firestore:rules` (o pegarlas en la consola).
3. Crear el primer funcionario: registrarse en la app y, en la consola de Firestore,
   cambiar `usuarios/{uid}.rol` a `municipal`.
4. Entrar como funcionario → menú ⋮ → **Cargar datos iniciales** (puntaje, recompensas,
   puntos limpios con coordenadas aproximadas y un video).

```bash
flutter pub get
flutter test                       # pruebas de la app
cd firestore-tests && npm ci && npm test   # pruebas de reglas (requiere Java)
flutter build apk --release
```

La firma Android usa `android/key.properties` + keystore (fuera del repo). En GitHub
Actions se configuran los secretos `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEY_PROPERTIES`
y, si el archivo no está en el repo, `GOOGLE_SERVICES_JSON`.
