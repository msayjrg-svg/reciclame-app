# Ícono oficial de Recíclame

`icon.png` (fondo blanco) e `icon_fg.png` (capa transparente para el ícono
adaptable de Android) salen de la imagen que entregó Mario: flechas de
reciclaje azules con la isla de Rapa Nui y un moai. Se limpió el fondo, se
amplió a 1024 px, se le dio más nitidez y color.

Para regenerar los íconos del teléfono:

    dart run flutter_launcher_icons
    git checkout ios/Runner.xcodeproj/project.pbxproj
