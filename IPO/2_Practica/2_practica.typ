#import "@local/informe:0.1.0": informe

#show: informe.with(
  titulo: "Prototipado y evaluación de la usabilidad del sitio web de Socalcos",
  asignatura: "Interacción Persona Ordenador",
  autor: "Adrián Quiroga Linares",
  universidad: "Universidade de Santiago de Compostela",
  fecha: datetime.today(),
)


= Introducción

En esta práctica he diseñado con Figma el prototipo de la web de *Socalcos*, una empresa de ocio y tiempo libre situada en Lugar San Miguel, 5, Pesqueiras (Chantada, Lugo). La web tiene que permitir reservar cualquiera de las actividades y contactar con la empresa mediante un formulario, y el prototipo debe poder abrirse por URL, navegarse y funcionar.

Elegí la Ribeira Sacra porque soy de Chantada y conozco bien la zona. Tiene mucho que ofrecer, pero casi toda la oferta turística se concentra en el Sil, mientras que la parte del Miño está bastante menos aprovechada.


= Estudio preliminar

Antes de diseñar nada, en esta sección analizo quién podría usar la web, qué ofrece la empresa, qué la hace atractiva y qué información va a buscar la gente.

== Perfiles de usuario

Para definir los perfiles me fijé en la edad, la condición física, el presupuesto, si van solos o en grupo, el tipo de plan que buscan (aventura o algo más tranquilo), su nivel (si saben nadar o tienen experiencia) y si es probable que repitan. Con eso salen estos seis perfiles:

*Grupo de amigos jóvenes*
- Quiénes son: gente de 18 a 30 años, en forma y con poco presupuesto.
- Qué buscan: un plan de aventura para hacer juntos, con buen ambiente.
- Qué les preocupa: el precio y si hay descuentos para grupos.
- Actividades que encajan: kayak, padelsurf y packs.
- Cómo usan la web: quieren encontrar rápido el precio y la disponibilidad, y reservar en pocos pasos.

*Familia con hijos*
- Quiénes son: padres de 35 a 50 años con niños de 6 a 14.
- Qué buscan: algo seguro con lo que se entretengan los niños.
- Qué les preocupa: la edad mínima, si hay que saber nadar, la seguridad y quién va con ellos.
- Actividades que encajan: catamarán, kayak doble y la ruta de los viñedos.
- Cómo usan la web: miran con calma la ficha de cada actividad antes de decidir. Los niños no usan la web, pero todo lo que buscan los padres depende de ellos.

*Pareja*
- Quiénes son: entre 25 y 45 años, con presupuesto medio o alto.
- Qué buscan: una escapada de fin de semana que combine varias cosas.
- Qué les preocupa: que el plan merezca la pena y tenga algo especial.
- Actividades que encajan: kayak, visita a bodega y packs.
- Cómo usan la web: comparan packs y extras, y también miran las tarjetas regalo.

*Personas mayores*
- Quiénes son: más de 65 años, con una condición física limitada. Suelen ir en grupos organizados o con la familia.
- Qué buscan: planes tranquilos para disfrutar del paisaje.
- Qué les preocupa: el esfuerzo físico, la accesibilidad y cómo llegar.
- Actividades que encajan: catamarán y visita a bodega.
- Cómo usan la web: les cuesta más navegar, así que necesitan textos grandes y claros y un teléfono bien visible. Muchas veces reserva un familiar por ellos.

*Usuario con experiencia o repetidor*
- Quiénes son: gente que ya hizo alguna actividad con nosotros o que practica deportes de agua.
- Qué buscan: algo más exigente que la primera vez.
- Qué les preocupa: la disponibilidad y que no se les trate como principiantes.
- Actividades que encajan: kayak, padelsurf y la variante más dura de la ruta, por Os Codos de Belesar.
- Cómo usan la web: van directos al calendario y a los horarios.

*Empresas y colectivos*
- Quiénes son: empresas, asociaciones o grupos grandes.
- Qué buscan: una actividad adaptada a su grupo.
- Qué les preocupa: el precio por persona y la logística (transporte, comida).
- Actividades que encajan: cualquiera, sobre todo en pack.
- Cómo usan la web: antes de reservar piden presupuesto por el formulario de contacto.

== Oferta de actividades

Socalcos ofrece cinco actividades por la zona de Belesar, el embalse más grande de Galicia. Todas incluyen guía o monitor titulado, el material y seguro de accidentes y de responsabilidad civil. Las actividades de agua se hacen de mayo a octubre.

*Kayak en Belesar*
- Qué es: una ruta guiada en kayak individual o doble por aguas tranquilas, entre viñedos. Cuando el nivel del embalse está muy bajo se puede llegar a ver el Castro de Candaz, que normalmente está bajo el agua.
- Dónde: embalse de Belesar, saliendo de Pesqueiras.
- Duración: 2 horas.
- Requisitos: saber nadar; desde 12 años.
- Precio: desde 30 €.

*Padelsurf en el Miño*
- Qué es: una clase de iniciación con una explicación breve en tierra y luego al agua, en una zona tranquila del embalse.
- Dónde: zona de aguas tranquilas del embalse, cerca de la base.
- Duración: 1,5 horas.
- Requisitos: saber nadar; desde 10 años.
- Precio: desde 30 €.

*Catamarán*
- Qué es: un recorrido por el Miño con explicaciones sobre el paisaje, la historia y el vino. Se hace en colaboración con los catamaranes que ya tienen autorización para navegar.
- Dónde: salida desde el embarcadero de Belesar.
- Duración: 1,5 horas.
- Requisitos: ninguno, apto para todas las edades.
- Precio: desde 20 €.

*Ruta de los viñedos*
- Qué es: la ruta PR-G 183 de los viñedos de Belesar, que baja hasta el Miño entre viñas y bosque. Para los que quieran más esfuerzo hay una variante por _Os Codos de Belesar_, un tramo empedrado en zigzag del Camino de Invierno.
- Dónde: de Belesar a A Veiga.
- Duración: unas 2 horas con paradas (unos 4,6 km).
- Requisitos: calzado adecuado; la variante de Os Codos es más dura.
- Precio: desde 25 €.

*Bodega y cata*
- Qué es: la visita a una bodega de la D.O. Ribeira Sacra, Chantada, con cata comentada de vinos de la zona.
- Dónde: bodegas de los alrededores de Belesar.
- Duración: 1,5 horas.
- Requisitos: la cata, solo para mayores de 18 años.
- Precio: desde 25 €.

== Atractivos y ventajas

Para atraer gente nueva y conseguir que vuelva, la empresa tiene estas ofertas:

- *Descuento de bienvenida:* 20 % en la primera reserva.
- Packs más baratos que las actividades por separado, como el Pack Ribeira (kayak + cata) o el Pack Fin de semana (tres actividades en dos días).
- Extras al reservar: reportaje de fotos, transporte desde Chantada, Lugo o Monforte y aperitivo con productos de la zona.
- Tarjetas regalo para cualquier actividad o pack.
- Un 10 % de descuento a partir de la segunda reserva y precios especiales para grupos.

Además, la empresa tiene ventajas como monitores titulados con formación en socorrismo, seguro incluido, grupos de diez personas como máximo, experiencia desde 2020 y opiniones de clientes visibles en la web.

== Demandas de información

Esta tabla recoge lo que cada perfil quiere saber y dónde lo va a encontrar en la web. Me sirvió de base para organizar los contenidos del prototipo.

#figure(
  table(
    columns: 3,
    align: left,
    table.header([*Qué quieren saber*], [*Quién lo pregunta más*], [*Dónde está en la web*]),
    [En qué consiste la actividad y qué incluye], [Todos], [Ficha de la actividad],
    [Precio y extras], [Jóvenes, familias, parejas], [Tarjeta, ficha y primer paso de la reserva],
    [Fechas libres, horarios y duración], [Todos, sobre todo repetidores], [Ficha y calendario de reserva],
    [Nivel, edad mínima y si hay que saber nadar], [Familias, personas mayores], [Ficha de la actividad],
    [Qué llevar y qué material se incluye], [Jóvenes, familias], [Ficha de la actividad],
    [Normas de seguridad], [Familias, personas mayores], [Ficha y preguntas frecuentes],
    [Experiencia de los monitores], [Familias, parejas], [Sobre nosotros],
    [Seguros], [Familias, empresas], [Ficha y Sobre nosotros],
    [Transporte], [Personas mayores, grupos], [Extras de la reserva y preguntas frecuentes],
    [Aperitivos y comida], [Parejas, grupos], [Extras de la reserva],
    [Packs, ofertas y tarjetas regalo], [Jóvenes, parejas], [Inicio y Packs y ofertas],
    [Opiniones de otros clientes], [Todos], [Inicio],
    [Ubicación y cómo llegar], [Todos], [Contacto (mapa) y pie de página],
    [Presupuesto para grupos], [Empresas], [Formulario de contacto],
    [Uso de fotos y protección de datos], [Todos], [Casillas en la reserva y pie de página],
  ),
  caption: [Qué información busca cada perfil y dónde se encuentra],
)


= Diseño del prototipo inicial

El prototipo está hecho solo para escritorio. En esta sección explico cómo está organizada la web, cómo funcionan la reserva y el contacto, y por qué tomé cada decisión.

== Mapa del sitio

La web se organiza en cuatro niveles. Las páginas salen de la tabla de demandas de información: cada cosa que la gente quiere saber tiene un sitio claro donde encontrarla.

- *Nivel 0, Inicio:* la portada con un buscador, las actividades, los packs, las opiniones y un resumen de quiénes somos.
- *Nivel 1, secciones principales:* Actividades, Packs y ofertas, Sobre nosotros, Preguntas frecuentes y Contacto.
- *Nivel 2, fichas de actividad:* una por actividad, todas con la misma estructura: foto, descripción, qué incluye, requisitos, qué llevar, punto de encuentro, seguridad y una caja con el precio y el botón de reservar.
- *Nivel 3, reserva:* se llega desde las fichas, las tarjetas, los packs y el buscador de la portada.

Ninguna página está a más de tres clics del inicio. Todas comparten la misma cabecera, que se queda fija arriba al hacer scroll, y el mismo pie con el contacto, la dirección, el horario, las redes y los enlaces legales.

== Flujos de reserva y contacto

*Reserva*

La reserva es una solicitud no se paga nada en la web, se paga el día de la actividad. Por eso la dejé en tres pasos.

+ *Fecha y personas:* un calendario con los días libres y completos, las horas disponibles, el número de personas y los extras. Los días completos no se pueden elegir.
+ *Tus datos:* nombre, teléfono, correo, la casilla de privacidad y otra opcional para el uso de fotos en redes. Al lado se ve el resumen con el precio total. Si se intenta enviar sin rellenar los datos obligatorios, aparece un aviso y los campos que faltan se marcan en rojo, igual que en el formulario de contacto.
+ *Solicitud recibida:* confirmación de que la plaza se confirmará por correo.

En los dos primeros pasos hay una barra de progreso, un botón para volver y otro para salir de la reserva.

*Contacto*

Al formulario se llega desde el menú, el pie, las fichas («¿Tienes dudas?») y los packs. Pide nombre, correo, teléfono, motivo y mensaje. Si se envía sin rellenar los campos obligatorios, aparece un aviso arriba y los campos que faltan se marcan en rojo con una explicación debajo. Si está todo bien, sale el mensaje de enviado.

== Estilo visual

Los colores salen del propio paisaje de la zona.

#figure(
  table(
    columns: 3,
    align: left,
    table.header([*Color*], [*Código*], [*Uso*]),
    [Verde], [\#3F6B3A], [Botones, enlaces y elementos elegidos],
    [Verde oscuro], [\#1F3320], [Títulos y fondo del pie],
    [Verde claro], [\#DBE8D4], [Días libres y mensajes de confirmación],
    [Granate], [\#7A1F3D], [Ofertas, descuentos y tarjeta regalo],
    [Crema], [\#F5EFE6], [Fondo de secciones alternas y de la reserva],
    [Blanco], [\#FFFFFF], [Fondo principal y tarjetas],
    [Texto], [\#22262A], [Texto normal],
    [Gris], [\#5F6368], [Texto secundario],
    [Borde], [\#E3DCCF], [Bordes, separadores y días completos],
    [Rojo], [\#B3261E], [Errores],
  ),
  caption: [Paleta de colores],
)


Uso una sola tipografía, Lato, de Google Fonts. Es muy legible en pantalla y con sus distintos pesos basta para marcar la jerarquía, sin necesidad de mezclar fuentes.

#figure(
  table(
    columns: 4,
    align: left,
    table.header([*Estilo*], [*Fuente*], [*Tamaño*], [*Uso*]),
    [Título grande], [Lato Bold], [56], [Portada y título de cada página],
    [Título], [Lato Bold], [36], [Títulos de sección],
    [Subtítulo], [Lato Bold], [22], [Subapartados y nombre de las tarjetas],
    [Cita], [Lato Italic], [20], [Opiniones],
    [Texto], [Lato Regular], [16], [Párrafos y listas],
    [Texto pequeño], [Lato Regular], [14], [Datos de tarjetas, migas y notas],
    [Botón], [Lato Bold], [15], [Botones, menú y etiquetas],
    [Precio], [Lato Bold], [28], [Precios y totales],
  ),
  caption: [Estilos de texto],
)

Las fotos del prototipo están generadas con Nano Banana, el generador de imágenes de Google, a partir de descripciones de cada actividad y de la zona.

Todo lo que se repite está hecho como componente en Figma el botón (principal, secundario y claro), la cabecera, el pie, la tarjeta de actividad, el campo de formulario (vacío, rellenado y con error), la casilla, el día del calendario (libre, completo, elegido) y la hora.

== Justificación del diseño

Las decisiones principales salen del estudio preliminar:

- *Precio y datos clave en las tarjetas:* duración, nivel, edad mínima, ubicación, próxima salida y precio, que es lo primero que miran los jóvenes y las familias.
- *Requisitos y seguridad en cada ficha:* edad mínima, si hay que saber nadar y qué pasa si hace mal tiempo, que es lo que más preocupa a las familias y a las personas mayores.
- *Teléfono siempre visible* en la cabecera, pensando en quien prefiere llamar.
- *Presupuesto para grupos* en el pie y en el formulario de contacto, para las empresas y colectivos.
- *Packs, descuentos y tarjetas regalo* en el inicio, porque son el gancho para parejas y gente nueva.

== Acceso al prototipo

#let url-prototipo-1 = "https://www.figma.com/proto/Pe7dUyirN3cKpOGqA3nDvY/Socalcos?t=Mlx4sWw41oxxcOJK-1&scaling=min-zoom&content-scaling=fixed&page-id=0%3A1&node-id=43-55&starting-point-node-id=43%3A55"

Link al prototipo #link(url-prototipo-1)[Prototipo 1 en Figma]. Empieza en la página de inicio y se navega con clics, como una web normal.

Limitaciones del prototipo:

- En Figma no se puede escribir. En los formularios de contacto y de reserva, al hacer clic sobre el formulario se rellena con datos de ejemplo. Si se pulsa el botón de enviar antes, se ven los avisos de error.
- La reserva es la misma para todas las actividades y usa el kayak como ejemplo.
- En el calendario se pueden marcar varios días a la vez, porque cada día cambia de estado por separado. En una web real solo se podría elegir uno.
- No hay pago, porque la reserva es una solicitud.

= Evaluación con usuarios

== Aspectos evaluados

El cuestionario evalúa cinco aspectos:

- *Navegación:* si es fácil moverse por la web y saber dónde estás.
- *Estructura de los contenidos:* si la información está donde se espera y es suficiente para decidir.
- *Facilidad de uso:* si se pueden completar las tareas principales (reservar y contactar) sin ayuda.
- *Diseño visual:* si el aspecto es agradable y encaja con la empresa.
- *Satisfacción:* la valoración global y si el usuario reservaría en la web.

== Diseño del cuestionario

El objetivo del cuestionario es encontrar problemas de uso en el prototipo. Lo hice en Google Forms y tiene cuatro partes:

+ *Datos del participante:* edad, cada cuánto reserva actividades por internet y si conoce la Ribeira Sacra.
+ *Tareas:* cinco tareas que el usuario hace en el prototipo, indicando si las consiguió sin problemas, con dificultad o no las consiguió.
+ *Valoración:* afirmaciones sobre navegación, contenidos, facilidad de uso y diseño, con una escala de 1 a 4. Usé un número par de opciones para evitar que se conteste siempre la del medio.
+ *Preguntas abiertas:* qué fue lo que más costó y qué cambiarían.

#figure(
  table(
    columns: 2,
    align: left,
    table.header([*Bloque*], [*Preguntas*]),
    [Tareas], [Encontrar el precio y la edad mínima del catamarán · Reservar el kayak para 2 personas el sábado 18 de julio a las 10:00 · Encontrar el descuento de la primera reserva · Averiguar qué hay que llevar a la ruta de los viñedos · Enviar un mensaje desde Contacto, probando primero a enviarlo vacío],
    [Navegación], [Me resultó fácil moverme entre las páginas · El menú tiene las secciones que esperaba · En todo momento sabía en qué parte de la web estaba · Me perdí alguna vez mientras navegaba],
    [Contenidos], [La información de cada actividad es suficiente para decidir · El precio y lo que incluye se ven claros · Los textos se entienden a la primera],
    [Facilidad de uso], [Reservar me pareció rápido · En el calendario se distingue bien qué días están libres · Cuando el formulario tenía errores, entendí qué tenía que corregir],
    [Diseño y satisfacción], [El aspecto de la web me parece agradable · Los colores y las letras encajan con este tipo de empresa · Si fuera a la Ribeira Sacra, reservaría en esta web · Nota global de 1 a 10],
  ),
  caption: [Preguntas del cuestionario],
)

#let url-cuestionario = "https://docs.google.com/forms/d/e/1FAIpQLScsnF17fknRI2NEYKTbWHs5OWXMKKn9z-_EiB7vpeYn-jmYKA/viewform"

El cuestionario está disponible en #link(url-cuestionario)[Google Forms].

== Participantes y procedimiento

Lo respondieron tres personas: dos menores de 25 años y una de entre 45 y 64. Cada una hizo las tareas en su ordenador sin que yo le explicase nada antes, y después respondió al resto de preguntas. 

== Resultados

Las tres primeras tareas (precio del catamarán, reserva del kayak y descuento) las hicieron todos sin problemas. A uno le costó encontrar qué llevar a la ruta, y la tarea de contacto fue la peor: uno la hizo sin problemas, a otro le costó y el tercero no lo consiguió.

En los comentarios señalaron tres cosas al reservar el catamarán la reserva decía kayak; se podían marcar varios días y horas a la vez, y siempre venía elegido el 18 a las 10:00; y al pasar el ratón por la cabecera aparecía la barra de Figma encima y no dejaba pulsar el menú, por lo que uno no pudo entrar en Contacto.

== Análisis de resultados

La web gusta en general todas las medias pasan de 3 sobre 4 y la nota es de 8,33. El contenido y el diseño funcionan, así que no hace falta cambiarlos. Los problemas están en la navegación, que es el aspecto peor valorado por culpa de la barra de Figma, y en la reserva, que no muestra la actividad elegida y deja hacer una reserva imposible con varios días.

Con tres personas los datos no son representativos, pero los fallos coinciden entre ellas, así que sirven para decidir qué cambiar.

= Cambios y prototipo final

== Cambios propuestos

#figure(
  table(
    columns: 4,
    align: left,
    table.header([*Problema*], [*Evidencia*], [*Cambio*], [*Prioridad*]),
    [La barra de Figma tapa el menú], [Comentario de los tres; P3 no llegó a Contacto], [Compartir el prototipo sin la interfaz de Figma], [Alta],
    [La reserva siempre dice kayak], [Comentario de P1], [El resumen muestra la actividad elegida, con su precio y su total], [Alta],
    [Se pueden marcar varios días y horas], [Comentarios de P2 y P3], [Al elegir un día u hora se desmarca el anterior], [Alta],
    [Siempre aparece elegido el 18 a las 10:00], [Comentario de P2], [El calendario empieza sin nada elegido], [Media],
    [«Qué llevar» cuesta de encontrar], [B4: a P3 le costó], [Subir «Qué llevar» y «Requisitos» justo debajo de la descripción], [Baja],
    [Texto algo pequeño], [Revisión del diseño], [Aumentar el tamaño de todos los textos], [Media],
  ), 
  caption: [Cambios para el Prototipo 2],
)

El contenido, los colores y la estructura de las páginas se mantienen, porque fueron lo mejor valorado.

== Comparativa con la versión preliminar

Estos son los cambios que hice en el Prototipo 2:

- *Menú siempre usable:* el enlace se comparte sin la interfaz de Figma, así que la barra ya no tapa la cabecera.
- *Reserva de la actividad elegida:* en el Prototipo 1 el resumen siempre ponía «Kayak en Belesar». Ahora, al pulsar «Reservar» en una ficha, una tarjeta o un pack, el resumen y la confirmación muestran esa actividad, con su descuento y su total. Lo hice con variables de Figma, sin crear pantallas nuevas.
- *Un solo día y una sola hora:* al elegir otro día u otra hora se quita la selección anterior. El calendario empieza sin nada elegido, y la fecha y la hora aparecen en el resumen al elegirlas.
- *«Qué llevar» más arriba:* en las fichas, lo que hay que llevar y los requisitos están ahora justo debajo de la descripción.
- *Letra más grande:* subí el tamaño de todos los textos.
- *Buscador de la portada:* como todavía no se puede elegir la actividad desde ahí, «Ver disponibilidad» lleva a la lista de actividades en vez de a la reserva del kayak.

== Acceso al prototipo final

#let url-prototipo-2 = "https://www.figma.com/proto/Pe7dUyirN3cKpOGqA3nDvY/Socalcos?page-id=123%3A1048&node-id=123-1054&starting-point-node-id=123%3A1054&scaling=min-zoom&content-scaling=fixed&hide-ui=1"

El prototipo final se puede abrir aquí: #link(url-prototipo-2)[Prototipo 2 en Figma]. El enlace se comparte sin la interfaz de Figma, para que no tape la cabecera.

= Conclusiones

La práctica me ha servido para aprender a usar Figma más allá de lo básico: componentes con variantes, auto layout y prototipos con interacciones. Lo que más me ha costado ha sido simular la reserva y los formularios sin poder escribir.

El estudio preliminar fue útil, porque casi todas las decisiones de diseño salen de él, y el cuestionario confirmó que el contenido y la estructura funcionan. Los fallos que encontraron los usuarios no los había visto yo al probarlo, lo que demuestra que evaluar con usuarios reales es necesario aunque sean pocos.

= Horas dedicadas

Por motivos personales solo pude asistir presencialmente a una sesión, así que seguí la asignatura con los materiales del curso virtual. Fuera de clase le dediqué unas 24 horas:

#figure(
  table(
    columns: 2,
    align: (left, center),
    table.header([*Tarea*], [*Horas*]),
    [Repaso de los materiales del curso virtual], [2],
    [Estudio preliminar], [3],
    [Diseño del Prototipo 1 en Figma], [10],
    [Cuestionario y evaluación con usuarios], [3],
    [Análisis de resultados y Prototipo 2], [2],
    [Redacción de la memoria], [4],
    [*Total*], [*24*],
  ),
  caption: [Horas dedicadas fuera de clase],
)

= Bibliografía

- Nielsen, J. (1994). _10 Usability Heuristics for User Interface Design_. Nielsen Norman Group. #link("https://www.nngroup.com/articles/ten-usability-heuristics/")
- W3C (2018). _Web Content Accessibility Guidelines (WCAG) 2.1_. #link("https://www.w3.org/TR/WCAG21/")
- No Solo Usabilidad. _Conocer a los usuarios_. #link("http://www.nosolousabilidad.com/articulos/conocer_usuarios.htm")
- Hipertext.net, n.º 2. _Diseño web_. Universitat Pompeu Fabra. #link("https://arxiu-web.upf.edu/hipertextnet/numero-2/diseno_web.html")
- UI From Mars. _Figma: primeros pasos_. #link("https://uifrommars.com/figma-primeros-pasos/#prototipos-figma")
- _Introduction to Good Usability_. #link("https://www.webdesignblog.gr/wp-content/uploads/2012/03/IntroductionToGoodUsability.pdf")
- _Guía de evaluación experta web_. Campus virtual de la USC. #link("https://cv.usc.es/pluginfile.php/3258035/mod_resource/content/2/guia%20evaluacion%20experta%20web.pdf")
- García Muñoz, T. (2003). _El cuestionario como instrumento de investigación/evaluación_. Campus virtual de la USC. #link("https://cv.usc.es/pluginfile.php/3258037/mod_resource/content/3/El%20Cuestionario.pdf")

