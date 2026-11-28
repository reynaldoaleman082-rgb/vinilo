# Vinilo

Reproductor de música **local** para iPhone e iPad. Lee los archivos de audio
guardados en el propio teléfono y los reproduce sin red, sin cuentas y sin
anuncios.

## Funciones

- MP3, M4A/AAC, ALAC, FLAC, WAV, AIFF, CAF.
- Importar desde la app Archivos o copiar por USB a la carpeta de la app.
- Título, artista, álbum, duración y carátula.
- Búsqueda por título, artista o álbum.
- Lista de canciones y vista de álbumes.
- Reproducción en segundo plano y con la pantalla bloqueada.
- Controles en la pantalla de bloqueo y en el Centro de Control.
- Aleatorio, repetir todo y repetir una.
- Borrar canciones deslizando la fila.

## Instalación sin Mac (gratis)

La app se compila en GitHub Actions y se instala en el iPhone con una cuenta
Apple gratuita.

1. En el iPhone, instala **LocalDevVPN** desde la App Store.
2. En el ordenador, instala **iloader** (<https://iloader.site>) y conecta el
   iPhone por USB. Inicia sesión con una cuenta Apple gratuita (mejor una
   cuenta aparte, no la principal) e instala **SideStore**.
3. En el iPhone: **Ajustes → General → VPN y gestión de dispositivos**, confía
   en el perfil de desarrollador. Activa también **Modo de desarrollador**.
4. Descarga el `Vinilo.ipa` desde la pestaña **Actions** del repositorio
   (artefacto `Vinilo-ipa`), ábrelo con SideStore e instálalo.
5. Repite el paso 4 cada vez que haya una versión nueva.

### Límites de la cuenta gratuita

- La app caduca a los **7 días**; SideStore la renueva desde el propio iPhone
  con LocalDevVPN conectado.
- Máximo **3 apps** instaladas a la vez (SideStore cuenta como una).
- Máximo **10 App IDs por semana**.

Estos límites son de Apple, no de la app. Con una cuenta de desarrollador de
pago desaparecen, pero aquí no se usa ninguna.

## Añadir música

- **Desde el iPhone:** abre **Archivos → En mi iPhone → Vinilo** y copia ahí
  tus archivos. O usa el botón **+** en la pestaña Canciones.
- **Desde el ordenador (Linux):** con `libimobiledevice` puedes montar la
  carpeta de la app:

  ```bash
  ifuse --documents com.rey.vinilo ~/vinilo-telefono
  cp ~/Música/*.mp3 ~/vinilo-telefono/
  fusermount -u ~/vinilo-telefono
  ```

  El identificador real puede llevar un sufijo del equipo tras la firma;
  `ifuse --list-apps` muestra el correcto.

## Desarrollo

Requisitos: `xcodegen` y Xcode 16 o superior (solo en macOS o en CI).

```bash
xcodegen generate
xcodebuild test -project Vinilo.xcodeproj -scheme Vinilo \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

Cada `push` a `main` ejecuta los tests y genera un IPA sin firmar como
artefacto.

## Estructura

```
Vinilo/
  App/          entrada y navegación
  Domain/       Track y PlaybackQueue (sin frameworks, con tests)
  Data/         lectura de archivos, metadatos y estado de la biblioteca
  Playback/     AVAudioPlayer, pantalla de bloqueo y coordinación
  Features/     vistas SwiftUI
ViniloTests/    tests de la cola de reproducción
```

## Fallos posibles

- **"No se pudo reproducir"**: el archivo está corrupto o usa un códec que
  AVFoundation no soporta (por ejemplo Ogg Vorbis o WMA). Conviértelo a MP3,
  M4A o FLAC.
- **No aparece la música**: pulsa **Ajustes → Volver a escanear**.
- **Deja de sonar al bloquear**: comprueba que la app no está en modo de bajo
  consumo extremo y que el volumen multimedia no está a cero.
- **La app no abre tras unos días**: ha caducado la firma. Abre SideStore con
  LocalDevVPN y pulsa el contador de días para renovarla.

## Licencia

MIT.
