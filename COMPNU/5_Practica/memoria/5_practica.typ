// Memoria de la Práctica 5: Contenedores Docker
// Computación en la Nube — Adrián Quiroga Linares

#set document(title: "Práctica 5: Contenedores Docker", author: "Adrián Quiroga Linares")
#set page(paper: "a4", margin: (x: 2.5cm, y: 2.5cm))
#set text(lang: "es", font: "New Computer Modern", size: 11pt)
#set par(justify: true)
#set heading(numbering: none)
#set figure(numbering: none)

#show heading.where(level: 1): it => {
  v(0.8em)
  block(width: 100%, below: 0.8em, sticky: true)[
    #text(size: 14pt, weight: "bold", it.body)
    #v(-0.6em)
    #line(length: 100%, stroke: 0.6pt)
  ]
}
#show heading.where(level: 2): it => {
  block(above: 1.2em, below: 0.7em, sticky: true, text(size: 12pt, weight: "bold", it.body))
}
#show figure.caption: set text(size: 9.5pt)

// Título de captura con su descripción en cursiva debajo
#let captura(titulo, desc) = block(breakable: false, sticky: true, above: 1.2em, below: 0.6em)[
  *#titulo* \
  #emph(desc)
]

// Hueco visible para capturas que aún no se han hecho
#let pendiente(titulo) = figure(
  rect(width: 100%, height: 2.5cm, stroke: (dash: "dashed", paint: gray))[
    #align(center + horizon, text(fill: gray)[Captura pendiente])
  ],
  caption: [#titulo],
)

// ───────────────────────── PORTADA ─────────────────────────
#page(numbering: none)[
  #align(center)[
    #v(3cm)
    #text(size: 13pt)[Grado en Ingeniería Informática]
    #v(0.3cm)
    #text(size: 16pt, weight: "bold")[Computación en la Nube]
    #v(0.3cm)
    #text(size: 12pt)[Curso 2026/27]
    #v(3.5cm)
    #line(length: 80%, stroke: 0.8pt)
    #v(0.4cm)
    #text(size: 20pt, weight: "bold")[MEMORIA DE PRÁCTICAS]
    #v(0.2cm)
    #text(size: 16pt)[PRÁCTICA 5: Contenedores Docker]
    #v(0.4cm)
    #line(length: 80%, stroke: 0.8pt)
    #v(1fr)
    #text(size: 12pt)[Adrián Quiroga Linares]
    #v(0.2cm)
    #text(size: 12pt)[27 de octubre de 2026]
    #v(2cm)
  ]
]

#set page(numbering: "1")
#counter(page).update(1)

// ───────────────────────── ACTIVIDAD 1 ─────────────────────────
= ACTIVIDAD 1: Creación manual de los contenedores

== Paso 1.a: Lanza un shell bash en un contenedor usando como imagen base debian:stable

#captura[Captura 1.a.1: contenedor iniciado][Debe mostrar el terminal en el que se vea el comando docker ejecutado para crear la red, el que se usó para lanzar el contenedor en ella y el prompt de Debian]
#figure(
  image("capturas/Clipboard 2026-10-29 at 11.09.33.png", width: 85%),
  caption: [Captura 1.a.1: contenedor iniciado],
)
Creo la red `red-adrian` y lanzo en ella un contenedor con `bash` a partir de `debian:stable`.

#captura[Captura 1.a.2: compilación de Redis][Debe mostrar la finalización del proceso de compilación y la ejecución de make install]
#figure(
  image("capturas/Clipboard 2026-10-29 at 11.13.52.png", width: 60%),
  caption: [Captura 1.a.2: compilación de Redis],
)
Al final de la compilación se generan `redis-server`, `redis-cli` y `redis-benchmark`, y `make install` los copia a `/usr/local/bin`. Los avisos de `pkg-config: not found` no afectan: solo indican que no se usan librerías opcionales.

#captura[Captura 1.a.3: directorio /data][Debe mostrar el directorio /data con el usuario y el grupo adecuados]
#figure(
  image("capturas/Clipboard 2026-10-29 at 11.14.53.png", width: 55%),
  caption: [Captura 1.a.3: directorio /data],
)
`/data` tiene como propietario al usuario y grupo `redis`.

== Paso 1.b: Creación de la imagen

#captura[Captura 1.b: Creación y lista de imágenes][Debe mostrar el comando usado para crear la imagen y la lista de imágenes disponibles, incluida la que se acaba de crear]
#figure(
  stack(
    spacing: 0.4em,
    image("capturas/Clipboard 2026-10-29 at 21.00.50.png", width: 85%),
    image("capturas/Clipboard 2026-10-29 at 21.00.55.png", width: 85%),
  ),
  caption: [Captura 1.b: Creación y lista de imágenes],
)
Con `docker container commit` guardo el contenedor `redis-debian` como la imagen `redis-imagen`, que ya aparece en el listado. Después borro el contenedor.

== Paso 1.c: Inicio del servidor Redis

#captura[Captura 1.c: Inicio del contenedor para ejecutar el servidor Redis][Debe mostrar el comando docker usado para iniciar el contenedor y el inicio del servidor Redis]
#figure(
  image("capturas/Clipboard 2026-10-29 at 21.01.58.png", width: 85%),
  caption: [Captura 1.c: Inicio del contenedor para ejecutar el servidor Redis],
)
El contenedor se lanza con `--rm` para que se borre al pararlo. Dentro, paso al usuario `redis` con `su redis` y arranco el servidor desde `/data`. Queda escuchando en el puerto 6379.

== Paso 1.d: Ejecución del cliente Redis

#captura[Captura 1.d.1: Lanzamiento del contenedor que ejecuta el comando ping][Debe mostrar el comando docker usado para ejecutar el cliente Redis con ping, junto con la respuesta del servidor]
#figure(
  image("capturas/Clipboard 2026-10-29 at 21.02.34.png", width: 100%),
  caption: [Captura 1.d.1: Lanzamiento del contenedor que ejecuta el comando ping],
)
El cliente encuentra al servidor por su nombre (`redis-servidor`) gracias al DNS de la red `red-adrian`, y responde `PONG`.

#captura[Captura 1.d.2: Lanzamiento del contenedor para iniciar el terminal de Redis y ejecución en él del comando info server][Debe mostrar el comando docker usado para ejecutar el cliente Redis, el prompt de Redis y la salida del comando info server ejecutado en él]
#figure(
  image("capturas/Clipboard 2026-10-29 at 21.03.08.png", width: 75%),
  caption: [Captura 1.d.2: Lanzamiento del contenedor para iniciar el terminal de Redis y ejecución en él del comando info server],
)

// ───────────────────────── ACTIVIDAD 2 ─────────────────────────
= ACTIVIDAD 2: Uso de Dockerfile

== Paso 2.a: Crea el Dockerfile

#captura[Captura 2.a.1: Dockerfile][Debe mostrar el contenido del Dockerfile]
#figure(
  image("capturas/Clipboard 2026-10-29 at 20.48.32.png", width: 80%),
  caption: [Captura 2.a.1: Dockerfile],
)
Es lo mismo que en la actividad 1, pero en un único `RUN`, que al final borra el código fuente y el `tar.gz`. Luego se fija el usuario `redis`, el directorio `/data`, se expone el 6379 y se pone como `ENTRYPOINT` (formato _exec_) `redis-server --protected-mode no`.

#captura[Captura 2.a.2: Dockerfile][Debe mostrar la ejecución del comando para construir la imagen a partir del Dockerfile]
#figure(
  image("capturas/Clipboard 2026-10-29 at 20.50.06.png", width: 85%),
  caption: [Captura 2.a.2: Dockerfile],
)
Uso `--no-cache` para que se ejecute todo desde cero. El `RUN` con la descarga y compilación es lo que más tarda (unos 71 s).

== Paso 2.b: Inicio del servidor en segundo plano

#captura[Captura 2.b.1: Inicio del contenedor para ejecutar el servidor Redis][Debe mostrar el comando docker usado para iniciar el contenedor]
#figure(
  image("capturas/Clipboard 2026-10-29 at 20.37.42.png", width: 100%),
  caption: [Captura 2.b.1: Inicio del contenedor para ejecutar el servidor Redis],
)
No hace falta pasar ningún comando porque ya lo define el `ENTRYPOINT`. Con `--rm` se borra al pararlo.

#captura[Captura 2.b.2: Logs del servidor Redis][Debe mostrar los logs de ejecución del servidor Redis, usando docker container logs]
#figure(
  image("capturas/Clipboard 2026-10-29 at 20.37.56.png", width: 100%),
  caption: [Captura 2.b.2: Logs del servidor Redis],
)
Redis 6.2.1 arranca en el puerto 6379 y queda listo para aceptar conexiones.

== Paso 2.c: Ejecución del cliente Redis

#captura[Captura 2.c: Inicio del contenedor para ejecutar el cliente Redis con ping][Debe mostrar el comando docker usado para lanzar el contenedor, así como la salida]
#figure(
  image("capturas/Clipboard 2026-10-29 at 20.38.25.png", width: 100%),
  caption: [Captura 2.c: Inicio del contenedor para ejecutar el cliente Redis con ping],
)
Como la imagen arranca `redis-server` por defecto, lo cambio con `--entrypoint redis-cli`. Lo que va después del nombre de la imagen (`-h redis-servidor ping`) son los argumentos del cliente.

== Paso 2.d: Terminal del cliente Redis

#captura[Captura 2.d: Inicio del contenedor para obtener el terminal del cliente Redis][Debe mostrar el comando docker usado para lanzar el contenedor, junto con el terminal de Redis y la ejecución en este del comando info server]
#figure(
  image("capturas/Clipboard 2026-10-29 at 20.39.18.png", width: 75%),
  caption: [Captura 2.d: Inicio del contenedor para obtener el terminal del cliente Redis],
)
Igual que antes, pero con `-it` y sin `ping` para entrar en el terminal de Redis.

// ───────────────────────── ACTIVIDAD 3 ─────────────────────────
= ACTIVIDAD 3: Despliegue de una aplicación web

== Paso 3.b: Inicio del contenedor que ejecuta counter.py

#captura[Captura 3.b.1: Inicio del contenedor que ejecuta counter.py][Debe mostrar el comando docker usado para iniciar el contenedor]
#figure(
  image("capturas/Clipboard 2026-10-29 at 20.51.36.png", width: 100%),
  caption: [Captura 3.b.1: Inicio del contenedor que ejecuta counter.py],
)
La imagen ya lleva el código (`COPY`) y arranca Flask con su `ENTRYPOINT`. El contenedor va en `red-adrian` para poder hablar con `redis-servidor`, y el puerto 5000 se publica en el 80 del host.

#captura[Captura 3.b.2: Aplicación web en ejecución][Debe mostrar el navegador (incluida la barra de direcciones) o el comando curl mostrando la respuesta de la aplicación web]
#figure(
  image("capturas/Clipboard 2026-10-29 at 21.17.29.png", width: 80%),
  caption: [Captura 3.b.2: Aplicación web en ejecución],
)
Cada petición sube el contador en uno.

#captura[Captura 3.b.3: Logs del cliente Flask][Debe mostrar los logs de ejecución del contenedor]
#figure(
  image("capturas/Clipboard 2026-10-29 at 21.17.47.png", width: 100%),
  caption: [Captura 3.b.3: Logs del cliente Flask],
)
Aparecen las cuatro peticiones `GET /` de los `curl` anteriores.

== Paso 3.c: Cambios en el fichero counter.py

#captura[Captura 3.c.1: Inicio del contenedor que ejecuta counter.py con los cambios indicados][Debe mostrar el comando docker usado para iniciar el contenedor]
#figure(
  image("capturas/Clipboard 2026-10-29 at 21.19.27.png", width: 100%),
  caption: [Captura 3.c.1: Inicio del contenedor que ejecuta counter.py con los cambios indicados],
)
Tras comentar el `COPY` y reconstruir la imagen, el código ya no va dentro. Monto `src` del host en `/src` con `-v`, y como Flask está en modo _debug_, recarga `counter.py` en cuanto lo modifico, sin reconstruir nada.

#captura[Captura 3.c.2: Aplicación web en ejecución con el mensaje cambiado][Debe mostrar el navegador (incluida la barra de direcciones) o el comando curl (o wget) mostrando la respuesta de la aplicación web]
#figure(
  image("capturas/Clipboard 2026-10-29 at 21.19.35.png", width: 75%),
  caption: [Captura 3.c.2: Aplicación web en ejecución con el mensaje cambiado],
)
Aparece el texto nuevo y el contador sigue por donde iba, porque está guardado en Redis.

// ───────────────────────── ACTIVIDAD 4 ─────────────────────────
= ACTIVIDAD 4: Despliegue de una aplicación multicontenedor usando Docker Compose

== Paso 4.d: Salida del comando docker compose config

#captura[Captura 4.d: Salida del comando docker compose config][Debe mostrar el comando docker compose config y su salida]
#figure(
  image("capturas/Clipboard 2026-10-27 at 19.22.20.png", width: 75%),
  caption: [Captura 4.d: Salida del comando docker compose config],
)

== Paso 4.e: Construcción de las imágenes e inicio de los contenedores

#captura[Captura 4.e.1: Construcción de las imágenes usando docker compose build][Debe mostrar el inicio de la ejecución del comando docker compose build]
#figure(
  image("capturas/Clipboard 2026-10-29 at 10.52.25.png", width: 85%),
  caption: [Captura 4.e.1: Construcción de las imágenes usando docker compose build],
)

#captura[Captura 4.e.2: Inicio de las imágenes][Debe mostrar el comando docker compose up -d y su salida, y los logs de los contenedores en ejecución]
#figure(
  image("capturas/Clipboard 2026-10-29 at 10.53.08.png", width: 85%),
  caption: [Captura 4.e.2: Inicio de las imágenes],
)
Compose crea la red `red-adrian` y los dos contenedores. En los logs se ve cómo arrancan Redis y Flask, y la petición `GET /` del `curl`.

== Paso 4.f: Parada e inicio de los contenedores

#captura[Captura 4.f: Comprobación de que la aplicación se puede detener y volver a iniciar][Debe mostrar la salida de la aplicación antes de detener los contenedores, después de detenerlos y después de volver a iniciarlos. Debe incluir la ejecución de ambos comandos.]
#figure(
  image("capturas/Clipboard 2026-10-29 at 10.54.23.png", width: 85%),
  caption: [Captura 4.f: Comprobación de que la aplicación se puede detener y volver a iniciar],
)
Con los contenedores parados el `curl` falla. Al arrancarlos de nuevo, el contador sigue (de 2 a 3).

== Paso 4.g: Eliminación y nuevo inicio de los contenedores

#captura[Captura 4.g: Comprobación de la eliminación de los contenedores][Debe mostrar la salida de la aplicación antes de detener y borrar los contenedores, después de detenerlos y borrarlos (con docker compose down) y después de volver a iniciarlos (con docker compose up -d). Debe incluir la ejecución de ambos comandos.]
#figure(
  image("capturas/Clipboard 2026-10-29 at 10.56.31.png", width: 85%),
  caption: [Captura 4.g: Comprobación de la eliminación de los contenedores],
)
`down` borra los contenedores y la red. Al levantarlo todo otra vez, el contador empieza de cero (de 5 a 1).

== Responde a las siguientes preguntas

=== ¿Por qué no es necesario publicar el puerto 6379 del servidor y sí el 5000 de la aplicación?

Porque a Redis solo se conecta Flask, y los dos están en la misma red de Docker. Dentro de esa red los contenedores se ven entre sí por nombre y pueden usar cualquier puerto sin publicarlo. Publicar un puerto solo sirve para entrar desde fuera de Docker. Hacerlo con el 6379 dejaría la base de datos accesible desde el host sin necesidad, y además sin contraseña y con `protected-mode` desactivado.

Con la aplicación es al revés: el usuario entra desde el navegador, que está fuera de Docker, así que el 5000 sí hay que publicarlo (en el 80 del host).

=== ¿Por qué en el punto 4.f se mantiene el número de accesos al reiniciar los contenedores, no siendo así en el punto 4.g?

Redis trabaja en memoria, pero cuando se para de forma ordenada (con `stop` o `down`, que mandan SIGTERM) guarda los datos en `/data/dump.rdb` y los vuelve a cargar al arrancar. Como no hay ningún volumen, ese fichero está dentro del propio contenedor.

Con `stop`/`start` el contenedor no se borra, así que `dump.rdb` sigue ahí y el contador se recupera. Con `down` el contenedor se elimina junto con el fichero, y `up -d` crea uno nuevo con `/data` vacío, por lo que el contador vuelve a empezar.

// ───────────────────────── OPCIONAL 1 ─────────────────────────
= ACTIVIDAD OPCIONAL 1: Seguridad y aislamiento

En el `docker-compose.yml` hay dos redes: `frontend` y `backend` (con `internal: true`). Redis solo está en `backend` y la aplicación en las dos. La contraseña va en el `.env` como `REDIS_PASSWORD`; Redis arranca con `--requirepass ${REDIS_PASSWORD}` y la aplicación recibe la misma variable, que `counter.py` lee con `os.environ.get` y pasa en `password` de `redis.Redis`.

== Paso OP1.a: Redes frontend y backend

#captura[Captura OP1.a.1: Comprobación de redes internas y externas][Captura con la salida del comando `docker network inspect <proyecto>_<red> --format '{{.Internal}}'` para las dos redes creadas. Debe mostrar el comando y su salida.]
#figure(
  image("capturas/Clipboard 2026-10-27 at 19.53.19.png", width: 75%),
  caption: [Captura OP1.a.1: Comprobación de redes internas y externas],
)
`frontend` no es interna (`false`) y `backend` sí (`true`), así que lo que esté solo en `backend` no tiene acceso al exterior ni se puede alcanzar desde el host.

#captura[Captura OP1.a.2: Contenedores conectados a cada red][Captura con la salida del comando `docker network inspect <proyecto>_<red> --format '{{json .Containers}}'` para las dos redes creadas. Debe mostrar el comando y su salida.]
#figure(
  image("capturas/Clipboard 2026-10-27 at 19.54.23.png", width: 100%),
  caption: [Captura OP1.a.2: Contenedores conectados a cada red],
)
En `frontend` solo está la aplicación; en `backend` están la aplicación y Redis. Por tanto, a Redis solo se llega desde la aplicación.

== Paso OP1.b: Comprobación de la contraseña

#captura[Captura OP1.b: Comprueba que la aplicación falla con una contraseña incorrecta.][Captura en la que se vea el fallo de la aplicación]
#figure(
  image("capturas/Clipboard 2026-10-27 at 20.02.30.png", width: 100%),
  caption: [Captura OP1.b: Fallo de la aplicación con una contraseña incorrecta],
)
Con una contraseña incorrecta en `counter.py`, Redis rechaza la conexión y Flask muestra un `AuthenticationError` en `cache.incr('hits')`. Al volver a leerla de la variable de entorno, funciona otra vez.

== Paso OP1.c: Usuario no root

En el Dockerfile de la aplicación añado `RUN useradd -m appuser` y `USER appuser`.

#captura[Captura OP1.c: Comprobación de que la aplicación se está ejecutando como usuario no root][Captura en la que se vea la salida de docker compose exec para ver el UID]
#figure(
  image("capturas/Clipboard 2026-10-27 at 20.04.05.png", width: 70%),
  caption: [Captura OP1.c: Comprobación de que la aplicación se ejecuta como usuario no root],
)
`id` devuelve `uid=1000(appuser)`, así que no es `root`.

// ───────────────────────── OPCIONAL 2 ─────────────────────────
= ACTIVIDAD OPCIONAL 2: Persistencia y ciclo de vida

Partiendo de la opcional 1, añado un volumen `redis-data` montado en `/data` de Redis, que es donde guarda `dump.rdb`.

== Paso OP2.a: Volumen con los datos de Redis

#captura[Captura OP2.a.1: Comprobación de que los contenedores se pueden borrar y se mantiene la base de datos][Debe mostrar la salida de la aplicación antes de detener y borrar los contenedores, después de detenerlos y borrarlos (con docker compose down) y después de volver a iniciarlos (con docker compose up -d). Debe incluir la ejecución de ambos comandos.]
#figure(
  image("capturas/Clipboard 2026-10-27 at 21.42.30.png", width: 85%),
  caption: [Captura OP2.a.1: Los datos se mantienen tras docker compose down],
)
Después de `down` no queda ningún contenedor, pero el volumen `52_practica_redis-data` sigue ahí. Al volver a levantar todo, el contador continúa (de 1 a 2).

#captura[Captura OP2.a.2: Comprobación de lo que ocurre con docker compose down -v][Debe mostrar la salida de la aplicación antes de detener y borrar los contenedores, después de detenerlos y borrarlos (con docker compose down -v) y después de volver a iniciarlos. Debe incluir la ejecución de ambos comandos.]
#figure(
  image("capturas/Clipboard 2026-10-27 at 21.43.17.png", width: 85%),
  caption: [Captura OP2.a.2: Los datos se pierden con docker compose down -v],
)
Con `-v` también se borra el volumen (ya no sale en `docker volume ls`). Al hacer `up -d` se crea uno vacío y el contador vuelve a 1.

#captura[Captura OP2.a.3: Comprobación de lo que ocurre con docker compose kill][Debe mostrar la salida de la aplicación antes de matar los contenedores, después de matarlos (con docker compose kill) y después de volver a iniciarlos (con docker compose up -d). Debe incluir la ejecución de ambos comandos.]
#figure(
  image("capturas/Clipboard 2026-10-27 at 21.44.45.png", width: 70%),
  caption: [Captura OP2.a.3: Pérdida de datos con docker compose kill],
)
Tras 25 peticiones seguidas el contador está en 26. Después de `kill` y `up -d` vuelve a 1: se ha perdido todo.

=== Explica la diferencia de comportamiento entre docker compose down, docker compose down -v y docker compose kill con respecto a los datos en Redis.

- *`down`*: manda `SIGTERM`, así que Redis se para bien y guarda los datos en `dump.rdb` antes de salir. Se borran contenedores y redes, pero no el volumen, y al arrancar de nuevo Redis recupera el contador.
- *`down -v`*: igual que el anterior, pero también borra el volumen. Da igual que Redis haya guardado el `dump.rdb`, porque se elimina con él. Se pierden los datos.
- *`kill`*: manda `SIGKILL`, que mata el proceso al momento sin dejarle guardar nada. Solo queda lo que ya estuviera en disco. Por defecto Redis solo hace instantáneas cada cierto tiempo (`save 3600 1`, `save 300 100` y `save 60 10000`: al menos 1 cambio en una hora, 100 en 5 minutos o 10000 en 1 minuto). Las 26 peticiones se hicieron en pocos segundos, así que no se cumplió ninguna regla y no se llegó a guardar nada. Por eso el contador vuelve a 1. Para evitarlo habría que activar AOF (`--appendonly yes`) o poner reglas `save` más frecuentes.

== Paso OP2.b: Comprobación de la contraseña

La contraseña se configura igual que en la opcional 1.

#captura[Captura OP2.b: Comprueba que la aplicación falla con una contraseña incorrecta.][Captura en la que se vea el fallo de la aplicación]
#figure(
  image("capturas/Clipboard 2026-11-08 at 12.54.44.png", width: 80%),
  caption: [Captura OP2.b: Fallo de la aplicación sin la contraseña correcta],
)
En esta prueba cambié `counter.py` para que no leyera `REDIS_PASSWORD`, así que la aplicación se conecta sin contraseña. Redis la rechaza y Flask muestra un `AuthenticationError`. Al volver a leer la variable de entorno, todo funciona de nuevo.

== Paso OP2.c: Healthcheck y dependencias

A Redis le añado un `healthcheck` con `redis-cli ping` cada 5 s y la variable `REDISCLI_AUTH=${REDIS_PASSWORD}` para que `redis-cli` pueda autenticarse. En la aplicación, `depends_on` usa ahora `condition: service_healthy`, así que no arranca hasta que Redis responde al `ping`.

#captura[Captura OP2.c: Comprueba que, al iniciar con docker compose up -d, Redis aparece como healthy antes de que se inicie el servicio de la aplicación.][Captura en la que se vea la salida de docker compose up -d]
#figure(
  image("capturas/Clipboard 2026-10-27 at 21.50.12.png", width: 100%),
  caption: [Captura OP2.c: Redis aparece como healthy antes de iniciar la aplicación],
)
Redis pasa a `Healthy` a los 5,1 s y justo después arranca la aplicación (5,2 s). Sin el healthcheck habría arrancado a la vez que Redis, aunque este todavía no aceptase conexiones.
