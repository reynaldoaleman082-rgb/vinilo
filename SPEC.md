# Vinilo — especificación

## Qué es

Reproductor de música **local** para iPhone: lee archivos de audio guardados en el
propio teléfono y los reproduce sin red, sin cuentas y sin anuncios.

## Para quién

Personas que quieren escuchar su propia música en el iPhone sin usar Apple Music,
Spotify ni servicios de suscripción.

## Plataforma

- iOS 17 o superior, iPhone y iPad.
- Swift + SwiftUI, sin dependencias externas.
- Se compila en GitHub Actions (macOS) porque el autor no tiene un Mac.

## Cómo se instala

1. GitHub Actions genera `Vinilo.ipa` **sin firmar**.
2. En el iPhone se instala con SideStore usando una cuenta Apple gratuita.
3. Al ser cuenta gratuita, la app caduca a los 7 días y SideStore la renueva.

## Cómo se actualiza

Cada `push` a `main` recompila. Se descarga el nuevo `.ipa` y se reinstala; la
biblioteca de música se conserva porque vive en la carpeta de la app.

## Funciones de la versión 0.2.14

- Biblioteca local: MP3, M4A/AAC, ALAC, FLAC, WAV, AIFF, CAF.
- Importar desde la app Archivos (selector de archivos).
- Copiar música por USB/`ifuse` a la carpeta Documents de la app.
- Metadatos: título, artista, álbum, duración y carátula.
- Búsqueda por título, artista o álbum.
- Lista de canciones y vista de álbumes.
- Reproducción en segundo plano y con la pantalla bloqueada.
- Controles en pantalla de bloqueo y Centro de Control.
- Aleatorio, repetir todo, repetir una.
- Borrar canciones deslizando.

### Cambios en 0.2.14

- La pantalla de reproducción usa el fondo del sistema y sigue el modo claro
  u oscuro, en vez de forzar siempre negro.
- La pista y el punto del progreso usan colores adaptativos.
- Incluye los cambios de 0.2.13.
- Build 16 para forzar el reemplazo del bundle en iOS.

### Cambios en 0.2.13

- Ajustes deja solo Biblioteca y Acerca de: se quitan las secciones "Cómo
  añadir música" y "Privacidad".
- Incluye el arreglo del mini reproductor de 0.2.12.
- Build 15 para forzar el reemplazo del bundle en iOS.

### Cambios en 0.2.12

- El mini reproductor responde en toda el área de 44 pt de los botones de
  play/pausa y siguiente; antes solo el glifo captaba el toque.
- El mini reproductor se separa 10 pt de la barra de pestañas (antes 2 pt).
- Build 14 para forzar el reemplazo del bundle en iOS.

### Cambios en 0.2.11

- El reproductor grande pasa a un diseño minimalista: fondo negro sólido, sin
  carátula desenfocada, cristal ni sombras.
- Carátula limpia, textos alineados a la izquierda y tipografía del sistema.
- La barra de progreso es una línea fina sin panel; el punto aparece solo al
  arrastrar.
- Los controles son planos y el cierre es una "×" discreta.
- Build 13 para forzar el reemplazo del bundle en iOS.

### Cambios en 0.2.10

- El bloque central queda centrado: dos separadores flexibles e iguales en
  lugar de uno solo, así el hueco entre el progreso y los controles se reparte
  (antes eran ~150 pt vacíos en un punto).
- La carátula crece hasta el ancho disponible (345 pt) y absorbe el aire que
  sobraba. El panel de progreso se mantiene a 300 pt (barra visible de 266 pt)
  para que la barra no vuelva a ocupar casi todo el ancho.
- El título va a una sola línea y se corta con "..." cuando el nombre es largo,
  sin empujar el resto del reproductor.
- Build 12.

### Cambios en 0.2.9

- Los cinco controles usan el mismo color de icono (texto principal); el acento
  queda solo para aleatorio/repetir activos y para el botón de play. Antes
  anterior y siguiente heredaban el tinte de `.borderless` y salían en acento.
- La barra de progreso tiene 44 pt de área táctil (la cápsula visible sigue en
  8 pt), punto de arrastre de 16 pt y pista al 12 % para que el relleno naranja
  mantenga contraste (4,5:1 medido) y también si el acento resuelve a azul.
- El fondo de la carátula usa un degradado de negro (45 % arriba, 78 % abajo)
  en lugar de un velo fijo al 55 %, y los textos secundarios suben al 82 % de
  blanco para cumplir contraste incluso con carátulas claras.
- El botón "Cerrar" mide al menos 44 pt de alto y usa fondo negro al 60 %.
- Con tamaños de texto de accesibilidad el contenido pasa a un `ScrollView`
  para que no se recorte.
- Build 11 para forzar el reemplazo del bundle en iOS.

### Cambios en 0.2.8

- La barra de progreso tiene un ancho tope de 300 pt (igual que la carátula),
  grosor de 8 pt y un punto blanco que marca la posición: antes ocupaba todo
  el ancho de la pantalla y parecía una línea perdida.
- Los botones compactos: 44 pt de área táctil para aleatorio, anterior,
  siguiente y repetir; 56 pt para play/pausa. Antes los iconos eran 40/54/72 pt.
- El botón "Cerrar" usa un fondo opaco y borde, en lugar del estilo de cristal,
  para que siempre se vea arriba a la derecha.
- Build 10 para forzar de nuevo el reemplazo del bundle en iOS.

### Cambios en 0.2.7

- La versión interna y el build pasan a `0.2.7 (9)` para que iOS reemplace el
  bundle instalado: las versiones anteriores seguían con build `7`, por lo que
  el teléfono conservaba el código antiguo aunque la release dijera otra cosa.
- El botón "Cerrar" ahora es una pieza visible arriba a la derecha, en vez de
  depender de la barra de navegación de una hoja grande (donde no aparecía).
- La barra de progreso se dibuja con un relleno de color explícito: el `Slider`
  del sistema no mostraba el segmento activo en iOS 27. Se puede arrastrar y
  también ajustar con VoiceOver.
- Artista y álbum se truncan con puntos suspensivos al final, y el artista
  muestra "Artista desconocido" cuando no hay metadatos.
- Los controles quedan en la parte inferior con 28 pt de margen sobre el safe
  area, en lugar de pegados al borde del dispositivo.
- El reproductor sigue abriéndose como hoja `.large` con `NavigationStack`,
  como se pedía.

### Cambios en 0.2.3

- El reproductor grande ya no se abre como una hoja (`sheet` con detalle
  `.large`), sino a pantalla completa (`fullScreenCover`). Era la causa de que
  pareciera grande y con márgenes de hoja, aunque se hubiera ajustado su
  contenido.

### Cambios en 0.2.2

- Adaptado el reproductor grande al dispositivo y al tamaño de texto del
  sistema: la carátula es cuadrada con un tope proporcional a la pantalla, los
  textos usan estilos dinámicos y los botones conservan 44 pt sin crecer con el
  texto. En pantallas bajas o con texto muy ampliado se compacta el layout.
- El tamaño se mide con `onGeometryChange`; en el primer render se usa un valor
  seguro para evitar una carátula diminuta.

### Cambios en 0.2.1

- Arreglada la pantalla completa del reproductor: ya no lleva un
  `NavigationStack` con fondo opaco que tapaba la carátula desenfocada detrás
  del cristal. El botón de cierre se coloca explícitamente arriba a la derecha.
- Redistribuido el espacio vertical: el `Spacer` va entre los títulos y el
  progreso, en lugar de al final. La carátula queda arriba y los controles
  cerca del pie, sin hueco muerto.
- Corregidos los márgenes del reproductor pequeño: contenido y barra de
  progreso usan ahora los mismos 12 pt a cada lado.
- Todos los botones del reproductor miden al menos 44×44 pt.

### Cambios en 0.2.0

- Liquid Glass real en iOS 26 o posterior: las barras, el reproductor
  flotante, el panel de progreso y los botones usan `glassEffect`, que
  transparenta, refracta y distorsiona lo que hay detrás en tiempo real. Las
  barras del sistema (pestañas y navegación) adoptan el cristal al compilar con
  el SDK de iOS 26.
- El reproductor pequeño es ahora una pieza flotante, separada de los bordes,
  para que la lista se vea pasar por detrás del cristal.
- La pantalla completa usa la carátula desenfocada de fondo y sus controles
  son botones de cristal; el progreso va en un panel de cristal aparte.
- iOS 17–25 mantiene un material translúcido con borde, porque la API de
  cristal no existe en esas versiones.

### Cambios en 0.1.2

- La última canción de la lista ya no queda debajo del reproductor pequeño.
  El reproductor se inserta ahora en la propia lista (y en la rejilla de
  álbumes, el detalle de álbum y los ajustes), no en el `NavigationStack`, de
  modo que el contenido reserva su altura y la última fila se puede desplazar
  por encima.

### Cambios en 0.1.1

- La barra de pestañas (Canciones / Álbumes / Ajustes) ya no desaparece al
  empezar a reproducir. El reproductor pequeño se inserta dentro de cada
  pestaña en lugar de sobre el `TabView`.
- El reproductor pequeño solo abre la pantalla completa al pulsar la portada
  o el título; antes, pulsar "reproducir" o "siguiente" también lo abría.

## Criterios de aceptación

"Funciona" significa:

1. El proyecto compila sin errores en CI.
2. Los tests de la cola de reproducción pasan.
3. En el iPhone: importo una canción, suena, sigue sonando al bloquear la
   pantalla, y los botones de la pantalla de bloqueo controlan la reproducción.

## Lo que NO hace (a propósito)

- No lee la biblioteca de Apple Music (eso requiere permisos y DRM).
- No descarga música de internet.
- No tiene ecualizador ni letras.
- No gestiona listas de reproducción propias todavía.
