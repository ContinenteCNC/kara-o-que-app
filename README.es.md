<div align="center">

# 🎤 Kara-o-que?

<a href="https://github.com/ContinenteCNC/kara-o-que-app/releases/latest/download/Kara-o-que-Setup.exe"><img src="docs/img/baixar-es.png" width="560" alt="Descarga aquí Kara-o-que? para Windows"></a>

**El karaoke que muestra tu voz como es: una curva continua, no solo "dentro o fuera de la caja".**

Compatible con las canciones de UltraStar Deluxe · Rust + Flutter · Windows · Gratis y de código abierto

[Português](README.md) · [English](README.en.md) · [Deutsch](README.de.md) · **Español** · [Français](README.fr.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Русский](README.ru.md) · [Українська](README.uk.md)

![Cantando: la curva blanca es la voz, las cajas son las notas](docs/img/cantar-en.png)

</div>

## ¿Por qué otro karaoke?

En los karaokes de siempre, cada nota es un sí o un no: diste en la caja o no. **Kara-o-que?** dibuja tu afinación **todo el tiempo**, como un osciloscopio de la voz. Se ve el vibrato, la llegada tarde a una nota, el deslizamiento de una nota a otra y cuánto quedaste por encima o por debajo. Quien quiere mejorar ve exactamente dónde.

## Qué hace

- 🎶 **Reproduce tus canciones de UltraStar** (`.txt` + audio) tal como están, en subcarpetas.
- 〰️ **Curva continua de la voz**, que va del naranja al verde a medida que te acercas a la nota. Se ve al momento si estás afinado.
- 🔥 **Indicadores de racha y cobertura**, como en el tablero de un coche: sueltan chispas, humo y se prenden fuego según aciertas. Fácil, medio o difícil, sin tocar la puntuación.
- 🏆 **Nota de 0 a 10.000**, notas doradas, marcador por canción e historial de cada cantante.
- 📈 **Evolución por canción**: un gráfico con cada vez que la cantaste, para ver cómo mejoran la nota y la afinación.
- 🌍 **Clasificación mundial opcional**: crea una cuenta y envía las notas que quieras al marcador de internet. Allí solo aparece tu nombre de usuario. Sin cuenta, todo funciona sin conexión. Cada nota va con tu voz grabada, con tu autorización, y quien tiene cuenta puede escuchar las sesiones de los demás. [Privacidad](PRIVACY.md#english).
- 🎙️ **Graba tu voz** y escúchala después con el instrumental, con reverberación, ecualizador y compresor. Exporta a MP3 o WAV. O exporta un **vídeo** MP4 con la curva, la letra y la puntuación subiendo.
- 🎚️ **Cambia el tono** (de -6 a +6 semitonos) y el **tempo** (del 50% al 150%) de la canción, juntos o por separado, para practicar o encajar con tu voz.
- 🔊 **Mismo volumen en todas las canciones** y **retorno de tu voz por los altavoces**, en vivo.
- 🎹 **Escalas de práctica**: el programa genera escalas (mayor, menores, pentatónicas, cromática y modos) en cualquier tónica y octava, tocadas con un piano de cola grabado, y las añade a tus canciones. Las notas cuentan en la clasificación local y en la mundial.
- ✂️ **Canciones nuevas**: separa la voz del instrumental con [Ultimate Vocal Remover](https://github.com/Anjok07/ultimatevocalremovergui).
- 🎼 **Crea tus propias canciones**: con un vídeo de YouTube o un archivo, más la letra, el programa separa la voz, encaja cada sílaba, mide la altura y hace las notas. Después corriges lo que quieras en un editor de notas. Para canciones en portugués e inglés.
- 🌐 **En 10 idiomas**: portugués, inglés, español, francés, alemán, italiano, neerlandés, polaco, ruso y ucraniano.

![Resultado: nota, doradas, afinación media y marcador de la canción](docs/img/resultado-en.png)

## Instalar

El instalador para Windows (`Kara-o-que-Setup.exe`, ~33 MB) no pide administrador y ofrece instalar Ultimate Vocal Remover, que separa la voz y cambia el tono. **No incluye canciones**: usa las tuyas. Descarga el instalador más reciente en [Releases](https://github.com/ContinenteCNC/kara-o-que-app/releases/latest).

## Tutorial

Un recorrido por todo lo que hace el programa, en el orden en que lo vas a necesitar. El pie de cada pantalla muestra lo que se puede hacer en ella: basta con hacer clic.

### 1. Instalar y abrir

1. Ejecuta `Kara-o-que-Setup.exe`. Pregunta el idioma, instala en tu carpeta de usuario (sin pedir administrador) y ofrece instalar **Ultimate Vocal Remover (UVR)**. UVR es opcional, pero sin él el programa no cambia el tono ni separa la voz de canciones nuevas. El instalador ya sugiere la versión adecuada para tu tarjeta gráfica.
2. La barra lateral tiene cuatro secciones: **Cantar**, **Grabaciones**, **Puntuaciones** y **Ajustes**. Haz clic en una para abrirla. **Cerrar el programa** está al final de la barra. La pantalla completa se activa en **Ajustes > Apariencia e idioma**.
3. Usa auriculares. Con altavoces, el micrófono oye la música y el detector se confunde.
4. Cuando sale una versión nueva, el programa avisa al abrirse. Haz clic en **Descargar e instalar**: descarga, comprueba y abre el instalador. Tus canciones, puntuaciones, grabaciones y ajustes se quedan como están.

### 2. Añadir tus canciones

El programa lee canciones en el formato de **UltraStar Deluxe**: una carpeta por canción, con el `.txt` (notas y letra) y el audio que indica.

1. En **Ajustes > Canciones y separación > Carpeta de canciones**, elige la carpeta donde están tus canciones. Las subcarpetas también cuentan, y puedes tener varias carpetas.
2. En **Cantar**, cada canción muestra su estado:
   - **Lista**: tiene la canción, la voz separada y el instrumental.
   - **Sin voz separada**: puedes cantarla, pero sin la curva de la voz original y sin bajar la voz.
   - **Sin audio** o **Error en el .txt**: falta el archivo de audio o el `.txt` tiene un error (el mensaje indica la línea).
3. El campo de búsqueda, arriba, busca por título, artista o un fragmento de la letra. Los filtros de arriba muestran **Todas**, **Listas**, **Dúos**, **Nunca cantadas**, **Con récord** y **Escalas**.

¿Todavía no tienes canciones? Mira el paso 10.

![Canciones: la lista con el estado de cada una](docs/img/tutorial-en/02-escolher-musica.png)

### 3. Ajustar el audio una vez

En **Ajustes > Audio**:

- **Micrófono** y **Salida de audio**: elige tus dispositivos. Si uno se desconecta con el programa abierto, avisa y vuelve a usarlo cuando lo conectes de nuevo.
- **Calibrar audio**: apoya un lado del auricular en el micrófono y quédate en silencio 14 segundos. El programa toca sonidos cortos y mide el retardo entre que el sonido sale y vuelve por el micrófono. Así tu curva queda alineada con las notas. Repítelo si cambias de micrófono, auriculares o tarjeta de sonido.
- **Compensación de retardo**: el retardo medido por la calibración; puedes ajustarlo a mano si la curva todavía parece adelantada o atrasada.
- **Mismo volumen en todas las canciones**: compensa canciones grabadas más fuertes o más bajas (activado por defecto).
- **Modo de sonido**: cómo llega el sonido a la tarjeta. **Windows normal** funciona junto con los demás programas. **Windows exclusivo** (el predeterminado en una instalación nueva) reduce mucho el retraso de tu voz en los auriculares, pero los demás programas se quedan sin sonido mientras esté en uso. **ASIO (avanzado)** es para tarjetas con controlador propio, o con [ASIO4ALL](https://asio4all.org/), que es gratuito. Después de cambiar de modo o de tamaño del bloque, calibra el audio.

![Ajustes > Audio: micrófono, salida, nivel de la voz, retardo y calibración](docs/img/tutorial-en/11-configuracoes-audio.png)

En **Ajustes > Micrófono y detección**:

- **Sensibilidad del micrófono**: el volumen mínimo que cuenta como voz. Si la curva desaparece cuando cantas bajo, bájala; si aparece con el ruido de la sala, súbela.
- **Aceptar cualquier octava**: cantar la misma nota una octava más arriba o más abajo también vale (activado por defecto, como en UltraStar). Útil cuando la voz de la canción está en otro registro que la tuya.

### 4. Elegir la canción y prepararse

Haz clic en la canción, en **Cantar**, y aparece la pantalla **Antes de cantar**:

- **Tono**: de -6 a +6 semitonos, para que la canción encaje en tu voz. Las notas suben o bajan con él. La primera vez en un tono nuevo, UVR tarda alrededor de un minuto en preparar el audio; después queda guardado. El programa recuerda el tono de cada usuario en cada canción.
- **Tempo**: del 50% al 150% del original, de 5 en 5, sin cambiar el tono. Se pueden cambiar tono y tempo a la vez. Letra, notas y puntuación siguen a la canción. Como con el tono, la primera vez tarda cerca de un minuto en prepararse.
- En otro tono o tempo, la puntuación queda **solo en el historial**, fuera del marcador local y del mundial: el marcador compara a todos cantando la canción original.
- **Grabar mi voz**: guarda tu voz, sin la música, para escucharla después. Hay un límite de espacio (en **Ajustes > Grabaciones**); al pasarlo, se borran las grabaciones más antiguas, y el programa avisa antes.
- **Música** y **Voz original**: el volumen de cada una al empezar. La voz original bajita sirve de guía.
- **Oír mi voz en el altavoz**: retorno en directo de tu voz por la salida del programa, con los efectos de **Voz y efectos**. Desactívalo si tu micrófono ya tiene retorno propio.

Haz clic en **Continuar** para elegir quién canta, o en **Cambiar canción** para volver a la lista.

![Antes de cantar: grabar, retorno, tono y volúmenes](docs/img/tutorial-en/03-antes-de-cantar.png)

### 5. ¿Quién canta?

Después de **Continuar**, la última pantalla antes de cantar pregunta quién canta, en cada canción. Haz clic en un usuario y la canción empieza. Quien cantó por última vez ya viene elegido: en ese caso basta con hacer clic en **Cantar**. **Volver** lleva a **Antes de cantar**. Cada **usuario** tiene sus notas, récords y grabaciones.

- **Nuevo usuario** pide una cuenta de la **clasificación mundial**: haz clic en **Entrar con una cuenta** si ya tienes una, o en **Crear cuenta**. El usuario toma el nombre de usuario público de la cuenta, y sus notas pueden ir a la clasificación de todos. Varias personas pueden estar, cada una, en su cuenta en el mismo ordenador.
- Para cantar sin cuenta, usa el **Invitado**, que está siempre en la lista: sus notas quedan solo en el historial.
- Clic derecho en un usuario abre las opciones: **Entrar en una cuenta** (un usuario local pasa a estar en línea y conserva todo su historial) y **Renombrar**.
- En la tarjeta, la nube verde significa cuenta conectada. La nube gris tachada significa que el usuario tiene cuenta, pero nadie ha entrado en ella en este ordenador: las notas esperan en la cola hasta que alguien vuelva a entrar.
- Para quitar un usuario de la lista, usa **Ajustes > Usuarios**. Sus notas y grabaciones se conservan, y registrar el mismo nombre lo recupera todo.

![¿Quién canta? Usuarios locales y un usuario con cuenta (nube verde)](docs/img/tutorial-en/01-usuarios.png)

### 6. Cantando

- Las **cajas** son las notas de la canción: la altura de la caja es la nota, el largo es la duración. Las cajas **doradas** valen el doble.
- La **curva blanca** es tu voz, dibujada todo el tiempo. Donde aciertas, la caja y la curva cambian de color: **verde** justo en el centro de la nota, pasando al **naranja** cerca del límite del acierto. Usa el color para saber si estás afinado. En un vibrato, las rayas son normales. Para desactivarlo, usa **Colores del acierto** en **Ajustes > Volúmenes iniciales**.
- Los **indicadores** de la esquina solo animan, no cambian la puntuación. La **racha** sube con cada caja acertada y baja con cada error; la **cobertura** es cuánto de las últimas cajas cantaste afinado. Ellos y la curva sueltan chispas, luego humo y luego fuego. En **difícil**, un error pone la racha a cero. La dificultad y el tamaño están en **Ajustes > Volúmenes iniciales**; la dificultad se guarda con la sesión, y quien escucha ve lo mismo que tú viste.
- La **curva de la voz original** (cuando la canción tiene la voz separada) muestra cómo lo hizo el cantante original. Haz clic en **curva original**, en el pie, para mostrarla u ocultarla.
- El botón de la esquina superior izquierda **pausa y continúa**.
- La **barra bajo la letra** muestra la canción entera. Haz clic en un punto para ir hasta allí.
- En el pie, los signos **−** y **+** junto a **música**, **voz original** y **voz en el altavoz** cambian cada volumen sin dejar de cantar.
- Para salir a la mitad, haz clic en **parar**, en el pie. El programa pregunta antes: puedes continuar, **Empezar de nuevo** o **Guardar y salir**, por ejemplo.

![Cantando: la curva blanca es la voz, las cajas son las notas](docs/img/cantar-en.png)

**Cómo se calcula la nota.** Muchas veces por segundo el programa compara tu voz con la nota de ese instante. Aciertas cuando estás a menos de medio semitono del centro de la nota. Cada nota vale por el tiempo que estuviste en ella; las doradas pesan el doble; las notas *freestyle* y *rap* no cuentan. La nota final va de 0 a 10.000 y considera la canción entera: saltar partes o parar antes baja la nota. Si cantaste menos del 80% de las notas, la sesión cuenta como **práctica**.

### 7. Resultado

Al final aparecen la nota, las doradas, la afinación media (lo cerca que estuviste del centro de las notas), la mejor línea y el marcador de esa canción.

- **Guardar y enviar a la clasificación mundial** es el botón principal cuando la nota puede ir a la clasificación mundial (el usuario tiene cuenta y supera la nota que ya tiene allí). La nota va junto con tu voz grabada y la curva de lo que cantaste. Antes, una ventana explica qué se envía y, si la canción se creó aquí, ofrece compartir también las notas y la letra. Con **No volver a preguntar** marcada, la próxima vez va directo; para deshacerlo, usa **Volver a preguntar** en Ajustes > Clasificación mundial.
- **Solo guardar** (o **Guardar**, cuando la nota no puede ir a la clasificación mundial) guarda la nota solo en tu ordenador. **Descartar** desecha la sesión. Si saltaste partes, puedes elegir **Guardar en el marcador** o **Guardar fuera del marcador** (solo en el historial).
- **Cantar de nuevo** empieza otra vez la misma canción, con la misma persona.
- **Evolución** muestra el gráfico de tus notas en esa canción (mira el paso 8).

Solo cuentan para récord las canciones enteras, sin saltos y que no son práctica. Saltar hacia adelante o hacia atrás por una parte sin notas, como la introducción o un solo, no cuenta como salto.

![Resultado: nota, doradas, afinación media y marcador de la canción](docs/img/resultado-en.png)

### 8. Puntuaciones

La sección **Puntuaciones** tiene tres pestañas; haz clic en una:

- **Historial**: todas las sesiones, de la más nueva a la más antigua. El botón de arriba filtra por usuario. Haz clic en una sesión para escuchar su grabación. La nube de cada línea muestra el estado en la clasificación mundial: se puede enviar (gris), en cola, enviada (verde) o rechazada. Haz clic en la nube de una sesión que puede ir para enviarla; en las demás, deja el ratón encima para saber el motivo.
- **Local**: las canciones con el 1.er puesto de este ordenador; haz clic en una canción y su top aparece al lado, con el botón **Evolución**.
- **Mundial**: la clasificación de todos. A la izquierda, la lista general de canciones con cuántas personas las cantaron y quién va 1.º; los botones **Todas** y **Solo las mías** filtran la lista. A la derecha, el top 20 de la canción elegida, con los usuarios de este ordenador destacados y su posición aunque estén fuera del top. Cada persona aparece con su mejor resultado. El triángulo junto a una nota reproduce esa sesión con la canción de tu ordenador; hace falta una cuenta. Si la canción no está en el ordenador, el programa crea la escala, descarga la misma versión de USDB o reproduce solo la voz. **Quitar**, en las notas de las cuentas de este ordenador, saca de la clasificación mundial la sesión entera: nota, voz y curva. **Compartir**, en **Notas y letra**, aparece en las canciones que creaste en este ordenador con un enlace de YouTube: si aceptas, quien escuche una sesión puede montar la canción en su propio ordenador. **Dejar de compartir** la retira al momento.

**Evolución**: en **Local** o en el resultado, haz clic en **Evolución** para ver un punto por cada vez que cantaste la canción, con la fecha debajo, el récord destacado y la línea de tendencia. Los botones cambian la medida:

- **Puntuación**: de 0 a 10.000.
- **Afinación**: la distancia típica entre tu voz y la nota. Cuanto más alto en el gráfico, más cerca.
- **Notas cantadas**: en cuántas notas se oyó tu voz.

Haz clic en un punto para escuchar la grabación de ese día. Las sesiones que no se pueden comparar quedan atenuadas y fuera de la línea, con el motivo debajo: canción parada a la mitad, otro tono o tempo, micrófono silenciado.

![Puntuaciones > Historial: las sesiones y la nube de cada una](docs/img/tutorial-en/09-placar-historico.png)

![Puntuaciones > Local](docs/img/tutorial-en/08-placar-recordes.png)

![Puntuaciones > Mundial: la lista general y el top de la canción, con el usuario de este ordenador destacado](docs/img/tutorial-en/10-placar-online.png)

### 9. Escuchar grabaciones

En la sección **Grabaciones** (o haciendo clic en una línea del Historial), haz clic en una grabación para escucharla:

- Reproduce tu voz junto con el instrumental, en el mismo tono en que cantaste, con la curva de tu voz.
- El botón de la esquina superior izquierda pausa y continúa. Haz clic en la barra bajo la letra para ir a otro punto de la canción.
- En el pie, **−** y **+** cambian el volumen de tu voz, de la música y de la voz original, y **volver** lleva de nuevo a la lista.
- El botón **Efectos**, arriba, abre el panel con reverberación, ecualizador, compresión y el volumen de la voz. El archivo grabado guarda siempre tu voz original; los efectos solo se aplican al escuchar y al exportar.
- Haz clic en **exportar**, en el pie, para guardar la voz con la música o solo la voz, en MP3 o WAV, tal como suena (con los volúmenes y efectos de ese momento). O un **vídeo** MP4 (1080p o 720p, a 60 o 30 fotogramas por segundo) con la curva, la letra y la puntuación subiendo: tarda unos minutos y necesita UVR instalado.
- Para borrar una grabación, ve hasta ella en la lista con las flechas del pie y haz clic en **borrar**. El programa pide confirmación, y la nota sigue en el historial.
- **Sin la canción**: la canción ya no está en el ordenador. Al abrir la grabación, el programa crea la escala de nuevo u ofrece descargar la misma versión de USDB; si no sabe la versión, reproduce solo la voz.

![Grabaciones: las grabaciones de cada usuario](docs/img/tutorial-en/06-gravacoes.png)

![Escuchando una grabación, con la curva de la voz y el botón de los efectos](docs/img/tutorial-en/07-ouvir-gravacao.png)

### 10. Canciones nuevas

En **Cantar**, haz clic en **Añadir canciones**. Hay dos caminos: **Ya la tengo o quiero descargarla lista**, para canciones de UltraStar que ya existen, y **Crear desde cero**, para hacer una canción que nadie ha hecho aún (mira más abajo).

![Añadir canciones: los dos caminos](docs/img/tutorial-en/13-adicionar-caminhos.png)

En **Ya la tengo o quiero descargarla lista**:

1. **Buscar en USDB** busca en [USDB](https://usdb.animux.de/), el sitio con las notas y letras de UltraStar, dentro del programa (necesita una cuenta gratuita del sitio; se puede crear desde el programa). **Abrir USDB** abre el sitio en el navegador, si prefieres descargar el `.txt` allí.
2. **Abrir la carpeta** abre la carpeta de entrada. Pon el `.txt` allí.
3. **Preparar**: el programa descarga el audio de YouTube indicado en el `.txt` (etiqueta `#VIDEO`), separa la voz del instrumental con UVR y deja la canción lista en tu carpeta de canciones. La barra muestra el progreso y el tiempo que falta.

![Añadir canciones: USDB, carpeta de entrada y preparar](docs/img/tutorial-en/05-adicionar-musicas.png)

**Buscar en USDB**: entra con tu cuenta del sitio (**Recordar en este PC** guarda la contraseña en el Administrador de credenciales de Windows; después el campo solo muestra puntos y el programa espera a que hagas clic en **Entrar**). Busca por artista y título; **Más opciones de búsqueda** trae los mismos campos del sitio (edición, idioma, género, año, creador, orden, canciones por página, solo con notas doradas, solo revisadas [SC]). Haz clic en una canción para ponerla en la **cola**: el programa espera la cuenta atrás que pide el sitio antes de cada descarga, como en el navegador (quien subió canciones propias a USDB espera menos), y el `.txt` va solo a la carpeta de entrada. Con **Preparar canciones nuevas automáticamente** (Ajustes > Canciones y separación, activado por defecto), cada canción pasa directo a la preparación: los audios de YouTube se descargan a la vez (hasta 5 por defecto) y la voz se separa de una canción en una. La cola sigue aunque salgas de la pantalla o cierres el programa. Aparece contraída en una línea; haz clic en el título para ver la lista.

![Buscar en USDB: más opciones y la cola con la cuenta atrás del sitio](docs/usdb/3-buscar-en.png)

> **USDB bajo tu propia responsabilidad.** Kara-o-que? no es parte de USDB y aún espera la autorización del equipo del sitio. El programa se comporta como una persona usando el sitio: solo busca y descarga lo que pides, una petición a la vez con al menos 1 segundo entre ellas, respeta la espera de cada descarga y se detiene si el sitio rechaza o cambia. Para apagarlo todo, pon `"usdb": {"enabled": false}` en el `config.json` de la carpeta de datos.

La primera vez pide descargar **yt-dlp** y **Deno** (68 MB, para leer YouTube) y el modelo de separación (913 MB), siempre de los sitios oficiales y comprobando cada archivo. Descarga solo canciones que tengas derecho a usar; el audio queda solo en tu ordenador.

**¿Vídeo con restricción de edad?** En **Ajustes > Canciones y separación > Cuenta de YouTube**, elige el navegador donde tienes la sesión de YouTube iniciada (**Firefox** es el más fiable; en Windows, Chrome y Edge suelen bloquear la lectura) o un archivo `cookies.txt` exportado por una extensión. La sesión solo se usa al descargar; el programa no guarda ni envía nada.

En **Ajustes > Canciones y separación > Modelo de separación** puedes cambiar el modelo de UVR. El predeterminado es MB-Roformer-Kim; otros modelos se instalan desde el propio UVR. Con una tarjeta gráfica NVIDIA, una canción de 4 minutos tarda cerca de un minuto y medio; solo con el procesador, mucho más.

![Ajustes > Canciones y separación: carpetas, UVR y cuenta de YouTube](docs/img/tutorial-en/12-configuracoes-musicas.png)

**Crear desde cero**: haz clic en **Crear una canción** y rellena:

1. Pega el **Enlace de YouTube** y haz clic en **Leer el vídeo**: el programa rellena el título y el artista y ya busca la letra en la base libre [LRCLIB](https://lrclib.net/). Si no está, pega la letra, una frase por línea. También puedes usar un archivo de audio de tu ordenador.
2. Haz clic en **Crear**. El programa separa la voz con UVR, oye lo que se canta y muestra la letra completa, con los estribillos repetidos. Revísala y haz clic en **Hacer las notas**.
3. La canción lista aparece en **Cantar**. Haz clic en **Editar notas**, en su fila, para corregirla: arrastra una nota para cambiar la altura o el lugar, arrastra los extremos para cambiar la duración y haz clic derecho para borrarla. Cada corrección se guarda al momento, y **Volver a las notas del programa** las deshace todas. El mismo botón aparece en las canciones de USDB y en las que trajiste: el archivo original no cambia, y tus correcciones pasan a ser una versión “editada” con su propia clasificación.

La primera vez, el programa descarga los modelos de análisis de [Hugging Face](https://huggingface.co/): 1,62 GB para oír la letra y 1,26 GB por cada idioma. Quedan en tu ordenador, y todo el análisis se hace en él. Con una tarjeta gráfica tarda unos minutos por canción. Las notas salen bien, pero no perfectas: conviene escucharlas y corregirlas. **Criterios del análisis** es para quien quiera cambiar los números del análisis.

![Crear una canción: el enlace, la letra y el idioma](docs/img/tutorial-en/14-criar-musica.png)

![Editor de notas: las cajas, la curva de la voz y la letra](docs/img/tutorial-en/15-editor-de-notas.png)

**Escalas de práctica**: en **Cantar**, haz clic en **Crear escala** y elige la escala (mayor, menor natural, armónica o melódica, pentatónica mayor o menor, cromática, o los modos dórico, frigio, lidio, mixolidio y locrio), la tónica, la octava, la extensión (1 o 2 octavas), el sentido (sube, baja o sube y baja), la duración de cada nota, el espacio entre notas, las repeticiones, la **pausa para respirar** entre ellas (de 0,5 a 5 segundos) y el sonido: **Piano** (el [Salamander Grand Piano](https://archive.org/details/SalamanderGrandPianoV3) de Alexander Holm, CC-BY 3.0, afinado por el programa en temperamento igual) o **Sintetizado**. La pantalla muestra las notas y la duración total. **Crear y abrir** hace el resto: el programa escribe el `.txt` de UltraStar y el audio en `Escalas de práctica`, dentro de tu carpeta de canciones, y abre la escala para cantar. Una escala con las mismas notas y tiempos no se crea de nuevo: se abre la que ya existe. Las escalas que solo cambian en la pausa comparten el mismo marcador. Las notas en escalas cuentan en la clasificación local y pueden ir a la mundial, como las de cualquier canción.

### 11. Los ajustes, uno por uno

| Categoría | Qué contiene |
| --- | --- |
| **Audio** | Micrófono, salida de audio, calibrar audio, mismo volumen en todas las canciones. |
| **Micrófono y detección** | Sensibilidad, aceptar cualquier octava. |
| **Voz y efectos** | Retorno de la voz en el altavoz y su volumen; reverberación (sala pequeña, escenario o iglesia), ecualizador (graves, medios, agudos), compresión, cortar retumbo grave y el volumen de la voz grabada. Valen para el retorno en directo y para escuchar y exportar grabaciones. |
| **Volúmenes iniciales** | Los volúmenes de música, voz original y tu voz al empezar a cantar y al escuchar grabaciones; mostrar la curva original; indicadores de racha y cobertura, con su dificultad y tamaño; colores del acierto; unir huecos cortos de la curva. |
| **Grabaciones** | Empezar con la grabación activada, espacio máximo, carpetas de grabaciones y de exportación. |
| **Canciones y separación** | Carpetas de canciones, UVR y modelo de separación, cuenta de YouTube. |
| **Apariencia e idioma** | Idioma (10 opciones o el de Windows), pantalla completa, versión. |
| **Clasificación mundial** | Enviar todas las notas solas, un interruptor para todas las cuentas (desactivado por defecto), y la cola de envío. |
| **Usuarios** | La lista de usuarios, para quitar los que ya no usas. |

### 12. Dónde están tus datos

- Notas, usuarios y ajustes: `%APPDATA%\Kara-o-que`. Desinstalar el programa no los borra.
- Grabaciones y exportaciones: en las carpetas elegidas en **Ajustes > Grabaciones**.
- Sesión de la clasificación mundial: en el **Administrador de credenciales de Windows**, una entrada por cuenta. La contraseña nunca se guarda, solo el token que renueva la sesión. **Salir** borra la entrada.
- A la clasificación mundial solo van el nombre de usuario, el país (si eliges uno), la canción (artista, título, las notas que puntúan y el número de USDB, si lo hay), el resumen de la nota y tu voz con la curva de lo que cantaste, solo con tu autorización. El audio nunca se envía. La letra solo se envía si compartes las notas de una canción que creaste en el programa. Detalles en [Privacidad](PRIVACY.md#english).

### 13. Cuando algo no va bien

- **La curva no aparece o falla mucho**: revisa el micrófono en **Ajustes > Audio** (hay un medidor de nivel) y baja la **Sensibilidad del micrófono**. Al cantar, el punto junto a tu nombre se pone verde cuando el programa oye tu voz.
- **La curva va adelantada o atrasada respecto a las notas**: repite **Calibrar audio**.
- **La curva salta una octava**: deja activado **Aceptar cualquier octava**.
- **La canción no cambia de tono, no separa la voz o no exporta vídeo**: falta UVR. Haz clic en **Instalar UVR** en el propio mensaje o en **Ajustes > Canciones y separación**: el programa elige la versión correcta para tu tarjeta gráfica, la descarga y abre el instalador. También puedes descargarlo desde la [página de UVR](https://github.com/Anjok07/ultimatevocalremovergui/releases).
- **Se desconectó el micrófono o los auriculares**: el programa pausa y avisa. Conéctalos de nuevo y haz clic en el botón de continuar, arriba a la izquierda: la canción vuelve desde el principio de la línea.

## Compilar en Windows

```powershell
powershell -ExecutionPolicy Bypass -File scripts\setup.ps1 -Root D:\dev -BuildTools
```

El script instala Rust, Flutter, Visual Studio Build Tools y el generador del puente Rust ↔ Flutter. Build Tools pide administrador y usa algunos GB en el disco del sistema. En una terminal nueva:

```powershell
cargo test --workspace
cd app
flutter run -d windows
```

El instalador sale de `installer\build.ps1` (necesita [Inno Setup 6](https://jrsoftware.org/isinfo.php)).

## Por dentro

| Parte | Qué hace |
| --- | --- |
| `crates/koq-core` | UltraStar, detección de altura (SwiftF0), puntuación, efectos de voz. Sin E/S. |
| `crates/koq-audio` | Motor de audio (WASAPI), grabación, retorno en vivo, latencia. |
| `crates/koq-media`, `koq-store`, `koq-prep` | Decodificación y volumen, base SQLite y grabaciones, canciones nuevas. |
| `crates/koq-studio`, `koq-hear`, `koq-create` | Crear canciones: el análisis que hace las notas, las redes que oyen la voz y la cola. |
| `crates/koq-api` | La única parte que Flutter ve ([flutter_rust_bridge](https://github.com/fzyzcjy/flutter_rust_bridge)). |
| `app/` | La interfaz en Flutter. |
| `supabase/` | La clasificación mundial: base de datos, reglas de acceso y la función que revisa cada nota. |

Kara-o-que? es la versión nueva del [karaoke en Python](https://github.com/ContinenteCNC/Kara-oque).

## Apoyar

Kara-o-que? es gratis y de código abierto, y seguirá siéndolo. Si te ha sido útil y quieres apoyar su desarrollo, puedes hacerlo en [Ko-fi](https://ko-fi.com/continentecnc). Es opcional: nada en el programa depende de ello.

## Licencia

[MIT](LICENSE). El proyecto no incluye canciones. Créditos de terceros en [THIRD_PARTY.md](THIRD_PARTY.md).
