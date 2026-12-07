#import "@local/informe:0.1.0": informe

#show: informe.with(
  titulo: "Evaluación heurística de la usabilidad del sitio web de Arriva Galicia",
  asignatura: "Interacción Persona Ordenador",
  autor: "Adrián Quiroga Linares",
  universidad: "Universidade de Santiago de Compostela",
  fecha: datetime.today(),
)

// Las tablas largas pueden partirse entre páginas para no dejar huecos en blanco.
#show figure.where(kind: table): set block(breakable: true)

// Tabla común para el análisis de cada tarea: una fila por principio (H-1 a H-10).
#let tabla-tarea(n, ..filas) = figure(
  {
    set text(size: 0.9em)
    set par(justify: false)
    table(
      columns: (auto, auto, 1fr),
      align: (left, center, left),
      inset: 4pt,
      table.header([*Principio*], [*¿Se cumple?*], [*Observaciones*]),
      ..filas.pos(),
    )
  },
  caption: [Valoración de la tarea #n],
)

// Ficha de error. El nivel sale de la matriz de gravedad a partir de la frecuencia y el impacto.
#let matriz = (
  "Baja": ("Bajo": "Leve", "Medio": "Leve", "Alto": "Moderado"),
  "Media": ("Bajo": "Leve", "Medio": "Moderado", "Alto": "Grave"),
  "Alta": ("Bajo": "Moderado", "Medio": "Grave", "Alto": "Grave"),
)
#let ficha(donde: [], problema: [], principios: [], frec: "", imp: "", motivo: [], solucion: []) = {
  set par(justify: false)
  table(
    columns: (auto, 1fr),
    inset: 5pt,
    stroke: 0.5pt + luma(190),
    fill: (x, y) => if x == 0 { luma(240) },
    [*Dónde*], donde,
    [*Problema*], problema,
    [*Principios*], principios,
    [*Gravedad*], [Frecuencia *#frec* × Impacto *#imp* → *#matriz.at(frec).at(imp)*. #motivo],
    [*Solución*], solucion,
  )
}


= Introducción

Arriva es una multinacional de transporte público fundada en el Reino Unido. En esta práctica hago una evaluación heurística de la usabilidad de la web de su filial en Galicia, siguiendo los 10 principios de Nielsen. Solo uso las páginas de Arriva *Galicia*, partiendo de #link("https://arriva.es/gl/galicia") y con la web en *gallego*.

= Metodología

== Evaluación heurística y principios de Nielsen

Una evaluación heurística consiste en revisar una interfaz siguiendo un conjunto de pautas (heurísticas) para encontrar problemas de diseño. Los 10 principios de Nielsen son:

- *H-1, Visibilidad del estado del sistema:* el sistema tiene que informar siempre de lo que está pasando, con una respuesta adecuada y rápida.
- *H-2, Lenguaje de los usuarios:* usar palabras y conceptos familiares, no técnicos, y presentar la información en un orden lógico.
- *H-3, Control y libertad:* ofrecer «salidas de emergencia» claras para salir de un estado no deseado, y poder deshacer y rehacer.
- *H-4, Consistencia y estándares:* las mismas palabras y acciones tienen que significar siempre lo mismo, siguiendo las convenciones habituales.
- *H-5, Prevención de errores:* es mejor evitar que los errores ocurran que mostrar buenos mensajes de error.
- *H-6, Minimizar la carga de memoria:* mantener visibles las opciones para que el usuario no tenga que recordar información de una pantalla a otra.
- *H-7, Flexibilidad y eficiencia:* ofrecer atajos y personalización para los expertos sin complicarle la vida a los principiantes.
- *H-8, Diseño estético y minimalista:* no mostrar información irrelevante, porque le quita visibilidad a la importante.
- *H-9, Recuperación de errores:* los mensajes de error tienen que ser claros, decir exactamente cuál es el problema y proponer una solución.
- *H-10, Ayuda y documentación:* si hace falta ayuda, tiene que ser fácil de encontrar, centrada en las tareas del usuario, con pasos concretos y breve.

== Escala de severidad

Según Nielsen, la gravedad de un problema depende de su *frecuencia*, de su *impacto* y de su *persistencia*, y se mide en una escala de 0 a 4: 0 (no es un problema de usabilidad), 1 (problema estético, se arregla si sobra tiempo), 2 (problema menor, prioridad baja), 3 (problema importante, prioridad alta) y 4 (catástrofe, hay que arreglarlo antes de publicar).

Yo la resumo en tres niveles cruzando dos factores. En una web, la frecuencia y la persistencia se pueden juntar en uno solo: cuántas veces tiene que lidiar el usuario con el problema. Cada factor puede tomar tres valores:

#figure(
  {
    set text(size: 0.9em)
    set par(justify: false)
    table(
      columns: (auto, 1fr, 1fr),
      inset: 4pt,
      table.header([*Valor*], [*Frecuencia*], [*Impacto*]),
      [Bajo/a], [En una página concreta o en una tarea poco habitual.], [Molesta, pero sigues sin esfuerzo extra.],
      [Medio/a], [En varias páginas, o en una tarea habitual pero no principal.], [Confunde o retrasa: tienes que buscar otra vía, pero acabas la tarea.],
      [Alto/a], [En elementos de toda la web o en las tareas principales (horarios, billetes).], [No te deja acabar la tarea, te da información falsa o te hace abandonar.],
    )
  },
  caption: [Valores de frecuencia e impacto],
)

Cruzándolos como en una matriz de riesgos (probabilidad × impacto) sale el nivel de cada error:

#figure(
  table(
    columns: 4,
    align: center + horizon,
    inset: 5pt,
    table.header([*Frecuencia \\ Impacto*], [*Bajo*], [*Medio*], [*Alto*]),
    [*Baja*], [Leve], [Leve], [Moderado],
    [*Media*], [Leve], [Moderado], [Grave],
    [*Alta*], [Moderado], [Grave], [Grave],
  ),
  caption: [Matriz de gravedad],
)

Así, *Leve* ≈ 1, *Moderado* ≈ 2 y *Grave* ≈ 3–4; el nivel 0 no aparece porque solo recojo problemas reales. Cada error lleva un código según su gravedad, `G-XX`, `M-XX` o `L-XX`, de forma que el propio código ya dice lo grave que es.

== Entorno de evaluación

Hice la evaluación en octubre de 2026 en un MacBook Pro de 14 pulgadas con macOS 26.6.2, usando el navegador Brave 1.98.60 con una resolución de 3024 × 1964 y la web en gallego.

== Tareas evaluadas

Recorrí la web poniéndome en el lugar de un usuario que intenta hacer lo que ofrece Arriva Galicia desde su barra de navegación, revisando también la portada, la cabecera, el menú y el pie. Las tareas son: crear y gestionar una cuenta; consultar horarios, rutas y líneas; comprar un billete y consultar tarifas y tarjetas; contratar un autobús para un evento privado; responder a las encuestas de calidad; comunicar un siniestro o reclamar un objeto perdido; contactar con Arriva y poner una queja, y consultar ofertas de empleo.

= Errores encontrados

== Análisis por tareas

En cada tarea valoro si se cumple cada principio (*Sí*, *Mejorable* o *No*). Cuando algo falla, pongo el código del error, que se explica después en su ficha.

=== Crear y gestionar una cuenta de usuario

Me registré, inicié sesión, revisé mis reservas y compras, edité mis datos e intenté darme de baja. Para reservar hace falta la tarjeta TMG y, como no la tengo, no pude hacer ninguna reserva.

#tabla-tarea(1,
  [H-5, H-7, H-8], [Sí], [Si ya tienes cuenta entras directamente, y cada formulario deja claro lo que pide. El registro marca los campos obligatorios antes de enviarlo.],
  [H-1], [No], [Al registrarte no te avisa de que tienes que activar la cuenta desde el correo (M-02), y si inicias sesión con un campo vacío no reacciona (L-01).],
  [H-2, H-4], [No], [Las tablas vacías dicen «Ningún dato disponible en esta tabla», en castellano (M-01). El registro y el inicio de sesión tratan los campos vacíos de forma distinta (L-01).],
  [H-3, H-10], [No], [No encontré cómo darme de baja; las preguntas frecuentes dicen que se puede «desde tu perfil», pero esa opción no aparece (M-03). Además, al cerrar sesión no te pregunta si estás seguro, y esa parte de las preguntas frecuentes está en castellano.],
  [H-6], [No], [Tienes que saber por tu cuenta que hay que mirar el correo para activar la cuenta (M-02).],
  [H-9], [Mejorable], [Si intentas reservar sin tarjeta TMG te lleva a donde meterla, y al editar los datos los errores se explican bien, pero el inicio de sesión no dice qué campo falta (L-01).],
)

=== Consultar horarios, rutas y líneas

Desde el buscador metes un origen, un destino y una fecha y consultas los resultados. También revisé Liñas e horarios y las paradas de cada línea.

#tabla-tarea(2,
  [H-1, H-3, H-5, H-6, H-8], [Sí], [La búsqueda tarda unos 4 segundos, la ventana de paradas se cierra con un botón bien visible, el formulario deja poco margen para equivocarse y el origen, el destino y la fecha siguen a la vista junto a los resultados.],
  [H-4], [No], [El mensaje sin resultados está en castellano (M-01). El desplegable de paradas arrastra la página de fondo, las paradas no van en orden alfabético y Liñas e horarios busca sola, sin botón, al contrario que la portada (M-08).],
  [H-2, H-7], [No], [Las flechas del desplegable no funcionan y al escribir salen las paradas que contienen el texto, no las que empiezan por él (M-08). Los horarios solo están en PDF, con nombres como `burela-horarios_1_1741288307.pdf`, y tienes que bajarlos y abrirlos aparte, algo incómodo en el móvil. Tampoco guarda búsquedas recientes ni favoritas.],
  [H-9], [No], [Si no existe la ruta, el mensaje no explica el problema ni da alternativas (M-01).],
  [H-10], [Mejorable], [La única ayuda es una frase y un teléfono; las preguntas frecuentes no hablan del buscador y mezclan castellano y gallego.],
)

=== Comprar un billete y consultar tarifas, tarjetas y bonos

Desde la web no se puede pagar: solo puedes reservar plaza si tienes una tarjeta TMG, TXN o +65 asociada a tu cuenta, y pagas en el bus validando la tarjeta. Esto lo descubrí en las preguntas frecuentes. Como no tengo tarjeta, no pude reservar.

#tabla-tarea(3,
  [H-3, H-4, H-5, H-7, H-9], [Sí], [Si intentas reservar sin tarjeta te avisa claramente y te deja salir con «Pechar» o te lleva a tu perfil a meterla.],
  [H-1], [Mejorable], [El buscador no dice que solo se reserva y se paga en el bus, ni si con tarjeta el precio cambia. La validez de los bonos está caducada (M-05).],
  [H-2, H-8], [No], [La tabla de viajes tiene una columna «Ticket» siempre vacía (M-04).],
  [H-6], [Mejorable], [Tienes que acordarte tú de qué tarjeta tienes y calcular el precio final.],
  [H-10], [No], [Cómo conseguir una tarjeta está escondido tras unas flechas y dentro de un PDF (G-01).],
)

=== Contratar un autobús para un evento privado

Los formularios de las tareas 4 a 7 comparten varias cosas que se cumplen: siempre tienes la barra de navegación para salir (H-3), si te equivocas en un campo se conservan los datos (H-6) y no hay atajos, pero tampoco hacen falta (H-7).

Para pedir un autobús hay que ir a Servizos › Servizos discrecionais, un nombre que no se entiende, y desde la portada el enlace lleva a una página que no existe (L-03). Lo rellené con datos absurdos (999 participantes, salida en el año 2000 y regreso en 2006) y, aunque la primera vez dio un error, al reenviarlo se envió.

#tabla-tarea(4,
  [H-3, H-6, H-7], [Sí], [Lo común a todos los formularios.],
  [H-1, H-9], [Mejorable], [Te confirma el envío, pero la primera vez falló con un mensaje genérico (G-02), y no avisa de datos imposibles (M-06).],
  [H-2, H-4], [No], [«Servizos discrecionais» no se entiende y el enlace de la portada está roto (L-03). Además, obliga a poner una «Empresa» aunque lo pida un particular.],
  [H-5], [No], [Acepta 999 participantes, fechas pasadas y un regreso seis años después (M-06).],
  [H-8, H-10], [Mejorable], [El formulario es igual para todos los tipos de servicio y no explica condiciones (precio, antelación, qué incluye…).],
)

=== Responder a las encuestas de calidad

Hay dos encuestas en secciones separadas, una para el servicio regular y otra para el discrecional. No pude enviar ninguna: siempre salía un mensaje genérico de error.

#tabla-tarea(5,
  [H-3, H-6, H-10], [Sí], [Lo común a todos los formularios; tampoco hace falta ayuda.],
  [H-1, H-9], [No], [Al enviar siempre sale el mismo error genérico, sin decir qué pasa (G-02).],
  [H-2, H-8], [Mejorable], [No queda claro qué es «valoración» y qué «importancia», y las dos encuestas podrían ir juntas.],
  [H-4, H-5, H-7], [No], [Las valoraciones se escriben a mano, aceptan negativos y decimales, las flechas paran en 10 pero escribiendo no, y es muy pesado (M-07). La línea y la fecha del servicio también se pueden inventar.],
)

=== Comunicar un siniestro o reclamar un objeto perdido

En Atención ao cliente hay un formulario de objetos perdidos y otro de siniestros. El de objetos perdidos fallaba siempre con el mismo error genérico.

#tabla-tarea(6,
  [H-2, H-3, H-4, H-6, H-7], [Sí], [No hay términos raros y los formularios son estándar.],
  [H-1, H-9], [No], [El formulario de objetos perdidos falla siempre sin explicar por qué (G-02). En cambio, al consultar un objeto con la referencia y el teléfono los campos se validan y te avisa si no lo encuentra.],
  [H-5], [No], [No hay comprobaciones lógicas, igual que en M-06.],
  [H-8, H-10], [Mejorable], [Hay una especie de chat («Añade unha resposta…») sin explicar, y no dice cómo recuperas el objeto ni plazos para los siniestros.],
)

=== Contactar con Arriva y poner una queja

El formulario de Contacto es igual que el resto. Al final hay un enlace «QUEIXAS» a otro formulario de quejas que no aparece en ningún menú.

#tabla-tarea(7,
  [H-3, H-7], [Sí], [Lo común a todos los formularios.],
  [H-1, H-9], [No], [Al enviar pasa lo mismo que en el resto (G-02).],
  [H-2, H-4, H-5], [Mejorable], [Te obliga a poner origen y destino aunque tu duda no sea de un viaje, hay mensajes en castellano («Introduce un email válido») y no hay comprobaciones lógicas.],
  [H-6, H-8], [No], [El formulario de quejas está escondido y duplica al de Contacto (L-04).],
  [H-10], [Mejorable], [No dice en cuánto tiempo responden ni menciona las hojas de reclamación oficiales.],
)

=== Consultar ofertas de empleo

Emprego te saca de Arriva Galicia a «Traballa con nós» de Arriva Spain, con otro menú, y de ahí a #link("https://jobs.arriva.es")[jobs.arriva.es], en castellano y con ofertas de Galicia y Madrid mezcladas (L-02).

#tabla-tarea(8,
  [H-2, H-5, H-9], [Sí], [El lenguaje es claro y hay poco margen para equivocarse.],
  [H-1, H-3, H-4, H-6], [No], [No avisa de que sales de Galicia, el logo te lleva a Arriva Spain y para volver tienes que buscar el selector de ubicación (L-02).],
  [H-7, H-8, H-10], [Mejorable], [Mucho texto genérico, no se filtran las ofertas de Galicia.],
)

== Errores graves

=== G-01 Cómo conseguir una tarjeta está escondido y mal explicado

#ficha(
  donde: [#link("https://arriva.es/gl/galicia/para-viaxar/tarxetas")[Para viaxar › Tarxetas]],
  problema: [En las tarjetas no nominativas no hay forma de pedirlas. En las nominativas, las condiciones están tras unas flechas sin explicación que funcionan como carrusel, y el formulario es un PDF en castellano: los documentos necesarios y dónde entregarlo solo vienen ahí. Y sin tarjeta no puedes reservar.],
  principios: [*H-6*, no está a la vista; *H-10*, la web no explica los pasos; *H-4*, el PDF está en castellano.],
  frec: "Media", imp: "Alto",
  motivo: [Afecta a todos los que quieren un bono o reservar.],
  solucion: [Poner en cada tarjeta dónde pedirla, qué documentos hacen falta y cómo entregarla directamente en la web.],
)

=== G-02 Mensaje genérico de error al enviar formularios

#ficha(
  donde: [#link("https://arriva.es/gl/galicia/servizos-mobilidade/encuesta-satisfaccion")[Encuestas], #link("https://arriva.es/gl/galicia/atencion-cliente/obxectos-perdidos")[Obxectos perdidos] y #link("https://arriva.es/gl/galicia/servizos-mobilidade/servizos-discrecionais")[Servizos discrecionais]],
  problema: [Al enviar sale siempre «Produciuse un error ao procesar a túa solicitude. Desculpa as molestias.». No pude enviar las encuestas ni objetos perdidos, y discrecionales falló la primera vez.],
  principios: [*H-9*, no dice qué falló ni qué hacer; *H-1*, no sabes si el problema es tuyo o de la web.],
  frec: "Media", imp: "Alto",
  motivo: [Aparece en varios formularios y no te deja terminar la tarea.],
  solucion: [Explicar la causa y ofrecer otra vía, como un correo.],
)

== Errores moderados

=== M-01 Mensaje genérico y en castellano en las tablas vacías

#ficha(
  donde: [#link("https://arriva.es/gl/galicia/para-viaxar/buscador")[Buscador] y reservas y compras de #link("https://arriva.es/gl/galicia/profile")[O meu Arriva]],
  problema: [Cuando una tabla no tiene nada (ruta sin servicio, usuario sin reservas) sale «Ningún dato disponible en esta tabla», sin motivo ni alternativas.],
  principios: [*H-9*, no explica el problema; *H-2*, términos del sistema; *H-4*, en castellano.],
  frec: "Media", imp: "Medio",
  motivo: [Sale en varias páginas y no sabes si es un fallo o que no hay resultados.],
  solucion: [Mensajes en gallego para cada caso, como «Aínda non tes reservas».],
)

=== M-02 No se avisa de que hay que confirmar el registro por correo

#ficha(
  donde: [#link("https://arriva.es/gl/galicia/rexistro")[Rexistro]],
  problema: [Al registrarte no sale ningún mensaje ni apareces conectado. La cuenta se activa con un enlace del correo, pero la web no lo dice (el aviso existe en el código, pero no se muestra).],
  principios: [*H-1*, no sabes si funcionó; *H-6*, tienes que saber que hay que mirar el correo.],
  frec: "Media", imp: "Medio",
  motivo: [Puedes pensar que falló y repetirlo.],
  solucion: [Mostrar «Enviámosche un correo para activar a túa conta», con opción de reenviarlo.],
)

=== M-03 No se encuentra la opción para darse de baja

#ficha(
  donde: [#link("https://arriva.es/gl/galicia/profile")[O meu Arriva]],
  problema: [Las preguntas frecuentes dicen que puedes darte de baja «desde tu perfil», pero ahí no aparece; solo queda escribir a calidad\@arriva.es.],
  principios: [*H-3*, no hay salida clara; *H-10*, la ayuda manda a una opción que no existe.],
  frec: "Baja", imp: "Alto",
  motivo: [Poco habitual, pero no se puede hacer desde la web.],
  solucion: [Un botón «Dar de baixa a conta» en el perfil, con confirmación.],
)

=== M-04 Columna «Ticket» sin uso en los resultados de búsqueda

#ficha(
  donde: [#link("https://arriva.es/gl/galicia/para-viaxar/buscador")[Buscador]],
  problema: [La tabla de viajes tiene una columna «Ticket» siempre vacía y no se sabe para qué sirve.],
  principios: [*H-2*, el nombre no dice nada; *H-8*, ocupa sitio sin aportar.],
  frec: "Alta", imp: "Bajo",
  motivo: [Sale en todas las búsquedas, pero no impide seguir.],
  solucion: [Quitarla o rellenarla y explicarla.],
)

=== M-05 Fechas de validez desactualizadas en las tarjetas

#ficha(
  donde: [#link("https://arriva.es/gl/galicia/para-viaxar/tarxetas")[Tarxetas] › Tarxeta estudante y su PDF],
  problema: [La web dice que el bono de estudiante vale «de setembro do 2019 a agosto de 2020» y el PDF (`solicitud_bono_estudiante_22_23.pdf`), «desde septiembre de 2022 hasta agosto de 2023». Las dos están caducadas y no coinciden.],
  principios: [*H-1*, no sabes la validez real; *H-4*, la web y el PDF se contradicen.],
  frec: "Baja", imp: "Alto",
  motivo: [Solo en las tarjetas nominativas, pero es información falsa.],
  solucion: [Actualizar las fechas y tenerlas en un solo sitio.],
)

=== M-06 El formulario de servicios discrecionales acepta datos imposibles

#ficha(
  donde: [#link("https://arriva.es/gl/galicia/servizos-mobilidade/servizos-discrecionais")[Servizos discrecionais]],
  problema: [Lo envié con 999 participantes, salida en el año 2000 y regreso en 2006 sin ningún aviso. Solo valida campos vacíos y el formato del correo y el teléfono.],
  principios: [*H-5*, no evita errores claros; *H-9*, no avisa de ellos.],
  frec: "Baja", imp: "Alto",
  motivo: [La solicitud equivocada llega tal cual a Arriva.],
  solucion: [Comprobar que las fechas sean futuras y coherentes y que los participantes sean razonables.],
)

=== M-07 Las valoraciones de las encuestas se escriben a mano y aceptan cualquier número

#ficha(
  donde: [#link("https://arriva.es/gl/galicia/servizos-mobilidade/encuesta-satisfaccion")[Encuesta del servicio regular] y #link("https://arriva.es/gl/galicia/servizos-mobilidade/enquisa-calidade")[del discrecional]],
  problema: [Cada pregunta se valora escribiendo un número. Con las flechas llegas hasta 10, pero a mano puedes poner ceros delante, «e» o guiones. Los mayores de 10 no te deja enviarlos, pero los negativos y los decimales sí. Y con tantos campos se hace muy pesado.],
  principios: [*H-5*, deja valores sin sentido; *H-4*, flechas y teclado siguen reglas distintas; *H-7*, no hay forma rápida de responder.],
  frec: "Media", imp: "Medio",
  motivo: [Afecta a todas las preguntas de las dos encuestas.],
  solucion: [Una escala del 1 al 10 en la que se pinche, como en los formularios de Google.],
)

=== M-08 El buscador de paradas es incómodo y no funciona igual en toda la web

#ficha(
  donde: [#link("https://arriva.es/gl/galicia/para-viaxar/buscador")[Buscador] de la portada y Liñas e horarios],
  problema: [
    - Al hacer scroll en el desplegable también se mueve la página de fondo, y las flechitas de su barra no funcionan.
    - Las paradas no van en orden alfabético y al escribir salen las que contienen el texto, no las que empiezan por él.
    - Liñas e horarios busca sola, sin botón, mientras que el buscador de la portada sí lo tiene.
  ],
  principios: [*H-4*, no sigue las convenciones ni es igual en toda la web; *H-7*, obliga a un esfuerzo físico innecesario para encontrar una parada.],
  frec: "Alta", imp: "Bajo",
  motivo: [Pasa en todas las búsquedas, aunque acabas encontrando la parada.],
  solucion: [Bloquear el scroll de fondo, arreglar las flechas, ordenar las paradas alfabéticamente y que los dos buscadores funcionen igual.],
)

=== M-09 Novas y avisos desactualizados, en castellano y cortados

#ficha(
  donde: [#link("https://arriva.es/gl/galicia/")[Portada] › Novas y Avisos],
  problema: [No hay ninguna nova actual y sale el icono del reloj sin hora. Los avisos salen en castellano, en mi equipo se cortan y dónde estás solo se indica abajo del todo. Además, las novas tienen imagen y los avisos no.],
  principios: [*H-1*, no sabes de cuándo es la información ni la ves entera; *H-4*, mezcla idiomas y formatos; *H-8*, un icono vacío no aporta nada.],
  frec: "Media", imp: "Medio",
  motivo: [Los avisos informan de cambios en el servicio y, si se cortan, te puedes perder parte.],
  solucion: [Mantener las novas al día con su fecha, traducir los avisos y que se lean enteros.],
)

== Errores leves

=== L-01 El inicio de sesión no avisa de los campos vacíos

#ficha(
  donde: [Cabecera › «Entra en Arriva»],
  problema: [Si dejas vacío el usuario o la contraseña y pulsas para entrar, no pasa nada.],
  principios: [*H-1*, no reacciona; *H-9*, no dice qué falta; *H-4*, el registro sí avisa.],
  frec: "Media", imp: "Bajo",
  motivo: [El campo vacío se ve y se corrige enseguida.],
  solucion: [Marcar el campo con «Este campo é obrigatorio».],
)

=== L-02 La sección de empleo te saca de Arriva Galicia

#ficha(
  donde: [Menú › #link("https://arriva.es/gl/conecenos/traballa-con-nos")[Emprego]],
  problema: [Te lleva sin avisar a Arriva Spain, con otro menú, y de ahí a un portal en castellano. El logo te manda a Arriva Spain, así que para volver tienes que buscar el selector de ubicación.],
  principios: [*H-1*, no avisa del cambio; *H-3*, no hay forma clara de volver; *H-4*, es la única opción del menú que te saca de Galicia.],
  frec: "Baja", imp: "Medio",
  motivo: [Te desorienta, aunque acabas volviendo.],
  solucion: [Avisar del cambio y poner un enlace para volver a Galicia.],
)

=== L-03 Servizos discrecionais: nombre poco claro y enlace roto en la portada

#ficha(
  donde: [Menú y #link("https://arriva.es/gl/galicia/")[portada] › Servizos discrecionais],
  problema: [Para pedir un autobús para un evento hay que entrar ahí, un término del sector que, siendo gallego, no entendí. Además, desde el segundo bloque de la portada el enlace lleva a una página que no existe; desde el menú sí funciona.],
  principios: [*H-2*, término del sistema; *H-4*, el mismo enlace funciona distinto según dónde lo pulses.],
  frec: "Baja", imp: "Medio",
  motivo: [Solo a quien busca el servicio, que tiene que buscar otra vía.],
  solucion: [Llamarlo «Autobuses para grupos e eventos» y arreglar el enlace de la portada.],
)

=== L-04 El formulario de quejas está escondido y duplica al de Contacto

#ficha(
  donde: [#link("https://arriva.es/gl/galicia/contacto")[Contacto] › #link("https://arriva.es/gl/galicia/atencion-cliente/suxerencias-reclamacions")[QUEIXAS]],
  problema: [Solo se llega desde un enlace al final de Contacto, y Contacto ya recoge «dúbidas, suxestións e desacordos», así que no está claro cuál usar.],
  principios: [*H-6*, tienes que saber dónde está; *H-8*, dos formularios para lo mismo.],
  frec: "Baja", imp: "Medio",
  motivo: [Quien quiere quejarse puede no encontrarlo o dudar.],
  solucion: [Juntar los dos formularios o poner Queixas en el menú.],
)

= Resumen de los errores

La tabla agrupa los errores por gravedad y marca los principios que incumple cada uno (F = frecuencia, I = impacto; A, M y B = alta, media y baja). En total hay *15 errores*: 2 graves, 9 moderados y 4 leves.

#figure(
  {
    set text(size: 0.75em)
    set par(justify: false)
    table(
      columns: (auto, 1fr) + (auto,) * 12,
      align: (x, y) => if x < 2 { left } else { center },
      inset: 3pt,
      table.header([*Código*], [*Error*], ..range(1, 11).map(n => [*H#n*]), [*F*], [*I*]),
      [G-01], [Tarjetas escondidas y mal explicadas], [], [], [], [✔], [], [✔], [], [], [], [✔], [M], [A],
      [G-02], [Error genérico al enviar formularios], [✔], [], [], [], [], [], [], [], [✔], [], [M], [A],
      [M-01], [Tablas vacías: mensaje genérico], [], [✔], [], [✔], [], [], [], [], [✔], [], [M], [M],
      [M-02], [Sin aviso de confirmar el registro], [✔], [], [], [], [], [✔], [], [], [], [], [M], [M],
      [M-03], [No se puede dar de baja], [], [], [✔], [], [], [], [], [], [], [✔], [B], [A],
      [M-04], [Columna «Ticket» sin uso], [], [✔], [], [], [], [], [], [✔], [], [], [A], [B],
      [M-05], [Fechas de validez caducadas], [✔], [], [], [✔], [], [], [], [], [], [], [B], [A],
      [M-06], [Discrecionales: datos imposibles], [], [], [], [], [✔], [], [], [], [✔], [], [B], [A],
      [M-07], [Encuestas: valores a mano], [], [], [], [✔], [✔], [], [✔], [], [], [], [M], [M],
      [M-08], [Buscador de paradas incómodo], [], [], [], [✔], [], [], [✔], [], [], [], [A], [B],
      [M-09], [Novas y avisos], [✔], [], [], [✔], [], [], [], [✔], [], [], [M], [M],
      [L-01], [Login sin aviso de campos vacíos], [✔], [], [], [✔], [], [], [], [], [✔], [], [M], [B],
      [L-02], [Empleo te saca de Galicia], [✔], [], [✔], [✔], [], [], [], [], [], [], [B], [M],
      [L-03], [Discrecionales: nombre y enlace roto], [], [✔], [], [✔], [], [], [], [], [], [], [B], [M],
      [L-04], [Quejas escondidas y duplicadas], [], [], [], [], [], [✔], [], [✔], [], [], [B], [M],
      table.cell(colspan: 2)[*Total*], [*6*], [*3*], [*2*], [*9*], [*2*], [*3*], [*2*], [*3*], [*4*], [*2*], [], [],
    )
  },
  caption: [Errores por gravedad y principios afectados],
)

El principio que más se incumple es *H-4* (consistencia, 9 errores), sobre todo por mezclar castellano y gallego y porque partes de la web funcionan distinto al resto. Le sigue *H-1* (visibilidad del estado, 6 errores), porque muchas veces no sabes si lo que hiciste funcionó ni de cuándo es la información.

= Conclusiones

En general, la web de Arriva Galicia cumple para lo básico: el buscador de horarios es claro, la barra de navegación siempre te deja salir y las preguntas frecuentes explican bien las reservas. El problema está en todo lo que va más allá de consultar: los formularios no comprueban si los datos tienen sentido y, cuando fallan, lo hacen con un mensaje genérico (G-02). Además, hay información escondida en carruseles y PDF (G-01), contenido desactualizado y una mezcla constante de castellano y gallego.

Lo primero que arreglaría son los dos errores graves. Después, revisar los textos (idioma, fechas y mensajes como «Ningún dato disponible en esta tabla») y añadir comprobaciones lógicas a los formularios. También vi detalles menores que no recojo como errores: en la portada hay dos tarjetas desalineadas, los iconos solo se pulsan si se oculta la barra de arriba y pone «SPAIN» en inglés.

Me parece buena idea el modo *+ACCESIBLE*, pero no está bien hecho: mirando el código, solo aplica un filtro de escala de grises a toda la página. No aumenta el contraste, no agranda el texto y no se recuerda al cambiar de página, que es lo que promete su declaración de accesibilidad, y justo los horarios y los formularios de las tarjetas solo están en PDF, que la propia declaración reconoce que no son accesibles.

La evaluación tiene sus límites: la hice yo solo, en un único equipo y navegador y solo en escritorio, sin poder reservar ni enviar varios formularios, y usé datos inventados. Con la práctica he aprendido a revisar una web de forma sistemática con los principios de Nielsen y a justificar la gravedad de cada problema.

= Horas dedicadas

No pude asistir a clase por incompatibilidad horaria: *0 horas* en el aula y *10 horas* fuera de clase.

= Bibliografía

- Nielsen, J. (1994). _10 Usability Heuristics for User Interface Design_. Nielsen Norman Group. #link("https://www.nngroup.com/articles/ten-usability-heuristics/")
- Nielsen, J. (1994). _Severity Ratings for Usability Problems_. Nielsen Norman Group. #link("https://www.nngroup.com/articles/how-to-rate-the-severity-of-usability-problems/")
- Nielsen, J. (1994). _How to Conduct a Heuristic Evaluation_. Nielsen Norman Group. #link("https://www.nngroup.com/articles/how-to-conduct-a-heuristic-evaluation/")
- _Guía de evaluación experta web_. Campus virtual de la USC. #link("https://cv.usc.es/pluginfile.php/3258035/mod_resource/content/2/guia%20evaluacion%20experta%20web.pdf")
- Grupo Arriva. _Arriva Galicia_. #link("https://arriva.es/gl/galicia")
