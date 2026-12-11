# Ícono oficial de Recíclame (opción 3, "Moderno")

Elegido por Mario: degradado verde a azul, flechas de reciclaje blancas y la
isla de Rapa Nui con el moai (recortada de su imagen) con borde blanco.

- `icon.png`: ícono completo (iOS y Android antiguos).
- `icon_bg.png` + `icon_fg.png`: fondo y figura del ícono adaptable de Android.
- `logo.png`: logo con esquinas redondeadas para las pantallas de la app.

Se generan con `/mnt/project-files/diseno/logos/gen.py` (SVG renderizado con
Chromium). Para regenerar los íconos del teléfono:

    dart run flutter_launcher_icons
    git checkout ios/Runner.xcodeproj/project.pbxproj

`emblema.png` (opción 2, "Emblema") se usa en la pantalla de bienvenida.
