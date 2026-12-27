# Metrolist con descarga en MP3

Versión no oficial de [Metrolist](https://github.com/MetrolistGroup/Metrolist) que agrega **Download MP3** a los menús. No está afiliada a Metrolist, YouTube ni Google.

Cada seis horas, este repositorio revisa si hay una versión estable nueva de Metrolist, le pone el MP3, la compila y la publica en [Releases](../../releases/latest). La app instalada desde ahí busca sus actualizaciones aquí.

- `mp3-fork.bundle`: el commit de Git con la función de MP3.
- `preparar.sh`: pone ese commit en una versión de Metrolist.
- `.github/workflows/compilar.yml`: compila, firma y publica.

Si una compilación falla, GitHub avisa por correo y la app instalada sigue igual.

El código fuente de cada versión es el de Metrolist con esa misma etiqueta más `mp3-fork.bundle`. Se distribuye con la licencia GPL-3.0. El conversor es [LAME](https://lame.sourceforge.io), con licencia LGPL.
