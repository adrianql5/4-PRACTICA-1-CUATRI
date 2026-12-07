#import "@local/informe:0.1.0": informe

#show: informe.with(
  titulo: "Prototipado y evaluación de una aplicación móvil para un salón de uñas",
  subtitulo: "Práctica 4",
  asignatura: "Interacción Persona Ordenador",
  autor: "Adrián Quiroga Linares",
  universidad: "Universidade de Santiago de Compostela",
  fecha: datetime(year: 2026, month: 11, day: 29),
)

// Las tablas largas pueden partirse entre páginas.
#show figure.where(kind: table): set block(breakable: true)

#let tabla(cols, cabecera, ..filas) = {
  set text(size: 0.9em)
  set par(justify: false)
  table(
    columns: cols,
    inset: 4pt,
    table.header(..cabecera.map(c => [*#c*])),
    ..filas.pos(),
  )
}

// Tabla de cada tarea de la evaluación heurística (como en la P3): una fila por grupo de principios.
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

#let url-prototipo-1 = "https://www.figma.com/proto/PQ4SxFYMvs7fNKA0fzJaBw/IPO-P4---Lacre?node-id=1-2&t=c4ByUx2k69wY9vvi-1"
#let url-prototipo-2 = "https://www.figma.com/proto/PQ4SxFYMvs7fNKA0fzJaBw/IPO-P4---Lacre?node-id=1-3&p=f&t=PCLBN9faVb4ifLI9-0&scaling=min-zoom&content-scaling=fixed&page-id=1%3A3&starting-point-node-id=89%3A818"

= Introducción

En esta práctica he diseñado con Figma el prototipo de una app móvil para *Lacre*, un estudio de uñas de Santiago. La app permite reservar servicios y comprar productos con cuenta o sin ella, y anima a registrarse con un descuento.

Sobre la primera versión (v1) hice una evaluación heurística y una prueba con usuarios, y con lo que salió de las dos preparé una segunda versión (v2). Es el ciclo del diseño centrado en el usuario: prototipar, evaluar y volver a diseñar.

Los dos prototipos se pueden abrir y probar desde estos enlaces, así que la memoria no incluye capturas de las pantallas:

- #link(url-prototipo-1)[Prototipo v1]: flujo _App Lacre_, desde _Inicio_.
- #link(url-prototipo-2)[Prototipo v2]: flujo _App Lacre v2_, desde _Inicio_.

= Propuesta y contexto

*Lacre, estudio de uñas* está en la Rúa Nova 14, en el casco histórico de Santiago, y abre de 10:00 a 20:00 de lunes a sábado. El lacre es la cera con la que se sellaban las cartas: un color intenso, un acabado brillante y un sello, que es justo lo que se espera de un esmalte. Casi todas las apps de salones de uñas usan rosa empolvado y fotos de stock; aquí todo lo visual sale del propio oficio: el color del esmalte, la forma de la uña y el sello.

Elegí pocos servicios y productos, porque lo que interesa evaluar son los flujos y no el catálogo. Los productos son los que se usan en el salón para que la manicura dure en casa.

#figure(
  tabla((1fr, auto, auto, 1fr, auto), ("Servicio", "Duración", "Precio", "Producto", "Precio"),
    [Manicura semipermanente], [45 min], [25 €], [Aceite de cutículas], [9 €],
    [Uñas esculpidas en gel], [75 min], [38 €], [Crema de manos], [12 €],
    [Pedicura spa], [50 min], [30 €], [Esmalte «Lacre»], [8 €],
  ),
  caption: [Servicios y productos],
)

*Incentivo al registro.* Crear una cuenta da un *15 % de descuento en la primera cita* y guarda la tarjeta y la dirección para la próxima vez. Se anuncia en el inicio, en el formulario de reserva («Con cuenta te sale por…», justo antes de pagar) y en los precios, que con sesión aparecen tachados junto al precio con descuento.

= Decisiones de diseño

== Identidad visual

La paleta tiene siete colores. El fondo es un blanco frío (Acetona), que deslumbra menos que el blanco puro y deja destacar las tarjetas sin sombras. El Lacre se reserva para la acción principal, así que lo rojo siempre es lo que hace avanzar.

#figure(
  tabla((auto, auto, 1fr), ("Nombre", "Hex", "Uso"),
    [Acetona], [`#ECEEF2`], [Fondo general],
    [Berenjena], [`#2A1B3D`], [Texto principal y superficies oscuras],
    [Lacre], [`#B0123F`], [Acción principal],
    [Malva], [`#CDBDE6`], [Superficies secundarias e indicador de sesión],
    [Salvia], [`#4F7D5C`], [Estados de éxito],
    [Nácar], [`#FFFFFF`], [Tarjetas y campos],
    [Gris piedra], [`#6B6577`], [Texto secundario y bordes de campos],
  ),
  caption: [Paleta de color],
)

Uso dos tipografías: *Unbounded* para los titulares, geométrica y redondeada como la punta de una uña, y *Figtree* para el resto, porque se lee bien en tamaños pequeños. Todo lo que se repite (botones, campos, casillas, cabecera, opciones de pago, precios…) es un componente con variantes, y los objetivos táctiles miden al menos 44 px de alto, como recomienda Apple.

== Estructura y navegación

La pantalla de inicio es una *mano*: cuatro bloques con forma de uña que llevan a _Reservar cita_, _Tienda_, _Mi cita_ y _Perfil_, y debajo un «pulgar» con el acceso a la cuenta y el descuento. Así cada apartado está a un toque del inicio, las uñas son objetivos grandes al alcance del pulgar y la forma de uña solo aparece en la navegación, para que el resto de pantallas sean sobrias. Todas las pantallas tienen la misma cabecera con el botón atrás, y las finales llevan a _Volver al inicio_.

== Usuario registrado frente a invitado

El chip de arriba a la derecha dice siempre si hay sesión («Invitado» o las iniciales del usuario). No dupliqué pantallas: una variable, `sesion`, decide qué se muestra en cada una.

#figure(
  tabla((auto, 1fr, 1fr), ("Pantalla", "Invitado", "Registrado"),
    [Inicio], [Franja con el −15 % y los botones _Crear cuenta_ y _Entrar_], [Saludo con su nombre y aviso de que el descuento está activo],
    [Servicios], [Precio normal], [Precio tachado y precio con el 15 %],
    [Reserva], [Pide nombre, correo y teléfono, y muestra el aviso de descuento], [Usa los datos de la cuenta],
    [Pago y dirección], [Tarjeta o Bizum; dirección vacía], [Además, la tarjeta y la dirección guardadas],
    [Perfil y Mi cita], [Busca la cita con el código; la uña _Perfil_ lleva a _Entrar_], [Además, abre la cita desde _Mi perfil_],
  ),
  caption: [Diferencias entre usuario invitado y registrado],
)

El registro pide lo mínimo: nombre, correo, contraseña (dos veces, porque no se ve al escribirla) y teléfono, y debajo del correo y del teléfono se explica para qué se usan. Al invitado se le piden nombre, correo y teléfono porque, sin cuenta, es la única forma de mandarle el código de la cita y avisarle de cambios.

== Variables y lógica del prototipo

La lógica va en variables de Figma: `sesion`, `pagoHabitual` y `direccionHabitual` (booleanas), el servicio, la fecha, la hora y los precios (texto) y las cantidades y el total del carrito (números). Las decisiones más importantes:

- *Precios como texto:* una variable numérica enlazada a un texto no muestra el «€» y usa punto decimal, así que los precios que se ven son variables de texto.
- *Carrito:* cada + o − cambia la cantidad, actualiza el total y lo pasa a texto con una expresión (`total + " €"`).
- *Un solo pago para dos flujos:* reserva y compra comparten la pantalla de pago, y una condición sobre la variable `origen` decide a qué confirmación se vuelve.
- *Componentes con dos variantes* (`false` y `true`) enlazadas a una variable, para mostrar una cosa u otra según el estado.

= Prototipo v1

#link(url-prototipo-1)[Enlace al prototipo v1]. Tiene 29 pantallas, que cubren todo lo que pide el enunciado:

#figure(
  tabla((auto, 1fr), ("Flujo", "Pantallas y detalles"),
    [Cuenta], [_Entrar_, _Registro_ (lleva a _Bienvenida_), _Recuperar contraseña_ y _Enlace enviado_.],
    [Reserva], [_Servicios_ › detalle › _Reserva_ (calendario de diciembre y selector de hora con las ocupadas tachadas) › pago › _Confirmar reserva_ › _Reserva hecha_, donde el código LCR-4821 aparece como un sello de lacre. Es la única animación de la app.],
    [Mi cita], [Se busca la cita con el código (o desde el perfil) y en _Detalle de cita_ se puede cambiar la fecha u hora o cancelarla. _Cita cancelada_ dice cuánto se devuelve y cuándo.],
    [Tienda], [Cuadrícula 2×2 con los tres productos y un resumen del pedido que se actualiza con cada toque › _Dirección_ › pago › _Confirmar compra_ › _Pedido hecho_.],
    [Pago], [Tarjeta (en _Datos tarjeta_), Bizum o, con sesión, el método habitual, que se guarda con una casilla.],
    [Perfil], [Datos de la cuenta (editables), próxima cita, último pedido, pago y dirección guardados y _Cerrar sesión_.],
  ),
  caption: [Flujos del prototipo v1],
)

Limitaciones: en Figma no se puede escribir, así que los campos aparecen rellenos; el calendario está simulado (al cambiar la cita siempre se pasa al jueves 10), y en el navegador del móvil el marco del iPhone no cabe entero y hay que hacer scroll. En la app de Figma para móvil se ve a pantalla completa.

= Evaluación heurística

== Metodología

Sigo el método de la práctica 3: recorro el prototipo tarea por tarea, como invitado y con sesión, y valoro en cada una los 10 principios de Nielsen (H-1 a H-10) con *Sí*, *Mejorable* o *No*. Cada problema recibe una gravedad según la matriz de frecuencia × impacto. La frecuencia es *baja* si afecta a una pantalla o tarea poco habitual, *media* si es una tarea habitual y *alta* si afecta a la reserva, a la compra o a toda la app. El impacto es *bajo* si molesta, *medio* si confunde o retrasa y *alto* si impide acabar o no se puede deshacer.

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

== Análisis por tareas

#tabla-tarea([1, crear una cuenta, entrar y recuperar la contraseña],
  [H-1 a H-4, H-6 a H-8], [Sí], [Campos con etiqueta y explicación, el chip de sesión cambia al momento y todas las pantallas tienen atrás.],
  [H-5, H-9], [No], [El registro no tiene estado de error: con las contraseñas distintas avanza igual (M-02).],
  [H-10], [Mejorable], [No se dice qué hacer si no llega el correo de recuperación.],
)

#tabla-tarea([2, reservar un servicio],
  [H-2, H-6 a H-8], [Sí], [Servicio y precio siempre arriba, horas ocupadas tachadas y, con sesión, sin datos que rellenar.],
  [H-1], [No], [No se sabe en qué paso estás (M-01) y la hora elegida no se marca en el selector (L-03).],
  [H-3, H-4], [Mejorable], [Registrarse desde el aviso de descuento hace perder la reserva (M-08), y el botón de avanzar cambia de nombre (M-04).],
)

#tabla-tarea([3, pagar],
  [H-2, H-5 a H-8], [Sí], [La tarjeta sigue el formato real, la confirmación evita pagar por error y el método habitual ahorra el formulario.],
  [H-3], [No], [_Datos tarjeta_ no tiene botón atrás (M-09).],
  [H-4], [No], [Cuatro nombres para avanzar (M-04), y las opciones de pago parecen de selección pero navegan (M-07).],
)

#tabla-tarea([4, cambiar o cancelar una cita],
  [H-2, H-9], [Sí], [Al cancelar se explica cuánto se devuelve, cómo y cuándo.],
  [H-3, H-5], [No], [_Cancelar cita_ cancela sin pedir confirmación (G-01).],
  [H-1, H-6], [Mejorable], [El código no se puede copiar ni aparece en el perfil (L-01), y el selector de hora no cambia de día (L-04).],
)

#tabla-tarea([5, comprar productos],
  [H-1, H-6, H-7], [Sí], [El resumen cambia con cada toque y la dirección habitual aparece rellena.],
  [H-5], [No], [El − baja de 0 y se puede continuar con la cesta vacía (M-03).],
  [H-8], [Mejorable], [Los resúmenes muestran productos con 0 unidades (L-02).],
)

#tabla-tarea([6, consultar y editar el perfil],
  [H-2, H-3, H-6, H-8], [Sí], [Todo lo de la cuenta en una pantalla y _Cerrar sesión_ separado del resto.],
  [H-1], [Mejorable], [_Guardar cambios_ no confirma nada (L-05).],
  [H-10], [No], [No hay ayuda ni forma de contactar con el salón en toda la app (M-06).],
)

En el inicio, además, el texto blanco de la uña _Mi cita_ tiene poco contraste (M-05).

== Problemas encontrados

Hay *15 problemas*: 1 grave, 9 moderados y 5 leves (F = frecuencia, I = impacto; A, M y B = alta, media y baja).

#figure(
  tabla((auto, 1fr, auto, auto, 1fr), ("", "Problema", "Principios", "F × I", "Solución propuesta"),
    [G-01], [La cita se cancela sin pedir confirmación], [H-3, H-5], [M × A], [Diálogo de confirmación con la devolución],
    [M-01], [La reserva y la compra no indican en qué paso estás], [H-1], [A × B], [Barra de tres pasos],
    [M-02], [El registro no tiene mensajes de error], [H-1, H-5, H-9], [M × M], [Estado de error en el campo],
    [M-03], [Cantidades negativas y cesta vacía], [H-5], [M × M], [Desactivar el − en 0 y _Continuar_ con la cesta vacía],
    [M-04], [El botón de avanzar tiene cuatro nombres], [H-4], [A × B], [Siempre «Continuar» y, al final, «Pagar 25 €»],
    [M-05], [Texto blanco sobre Malva en _Mi cita_ (1,75:1)], [H-8], [A × B], [Texto en Berenjena],
    [M-06], [No hay ayuda ni contacto], [H-10], [B × A], [Apartado «Ayuda y contacto»],
    [M-07], [Las opciones de pago parecen de selección pero navegan], [H-4], [A × B], [Que se marquen y avanzar con _Continuar_],
    [M-08], [Registrarse desde la reserva hace perder la reserva], [H-3, H-7], [M × M], [Volver a la reserva con el descuento],
    [M-09], [_Datos tarjeta_ no tiene botón atrás], [H-3, H-4], [M × M], [Cabecera con atrás],
    [L-01], [El código no se puede copiar ni aparece en el perfil], [H-6], [B × M], [Botón _Copiar código_ y código en el perfil],
    [L-02], [Los resúmenes muestran productos con 0 unidades], [H-8], [M × B], [Ocultar esas líneas],
    [L-03], [El selector no marca la hora elegida], [H-1], [M × B], [Resaltarla],
    [L-04], [El selector de hora no cambia de día], [H-1, H-4], [B × M], [Mostrar el día elegido],
    [L-05], [_Guardar cambios_ no confirma nada], [H-1], [B × B], [Aviso «Datos guardados»],
  ),
  caption: [Problemas de la evaluación heurística],
)

== Valoración global

La app permite hacer todas las tareas y lo principal funciona bien: el precio siempre a la vista, la diferencia entre invitado y registrado y el resumen de la tienda en tiempo real. Lo más incumplido es *H-1* (5 problemas), porque falta decir en qué punto está el usuario y qué ha pasado tras algunas acciones, seguido de *H-4* (4 problemas).

#figure(
  tabla((auto, 1fr, auto, 1fr), ("", "Principio", "Cumplimiento", "Justificación"),
    [H-1], [Visibilidad del estado], [Mejorable], [Sin indicador de pasos y faltan avisos (M-01, L-03, L-04, L-05)],
    [H-2], [Lenguaje de los usuarios], [Sí], [Textos del día a día, calendario y tarjeta como los reales],
    [H-3], [Control y libertad], [Mejorable], [Se cancela sin confirmar y _Datos tarjeta_ no tiene atrás (G-01, M-08, M-09)],
    [H-4], [Consistencia y estándares], [Mejorable], [Botones con distintos nombres y opciones de pago que navegan (M-04, M-07)],
    [H-5], [Prevención de errores], [Mejorable], [Cantidades negativas y registro sin validar (M-02, M-03)],
    [H-6], [Carga de memoria], [Sí], [Resúmenes a la vista y datos guardados; solo falla el código (L-01)],
    [H-7], [Flexibilidad y eficiencia], [Sí], [Pago y dirección habituales; todo a un toque del inicio],
    [H-8], [Diseño minimalista], [Mejorable], [Un contraste insuficiente y líneas que sobran (M-05, L-02)],
    [H-9], [Recuperación de errores], [No], [Ningún mensaje de error en el registro (M-02)],
    [H-10], [Ayuda y documentación], [Mejorable], [Ayuda en los campos, pero ningún apartado de ayuda (M-06)],
  ),
  caption: [Grado de cumplimiento de cada principio en la v1],
)

La evaluación la hice yo solo y conozco el prototipo porque lo diseñé, así que es fácil que se me escapen problemas que un usuario nuevo vería enseguida. Por eso hace falta también la prueba con usuarios.

= Evaluación con usuarios

== Técnica y participantes

Hice una *prueba con tareas, a distancia y sin moderador*. Mandé a cada participante por WhatsApp el enlace del prototipo y un mensaje con tres partes: su perfil, cuatro tareas (en cada una debía decir si le salió bien, si le costó o si no le salió, y qué le pareció raro) y unas preguntas finales con una nota del 1 al 10. Es cómoda para los participantes, pero no pude ver dónde tocaban ni medir tiempos: los resultados se basan en lo que contaron.

#figure(
  tabla((auto, auto, 1fr, 1fr), ("", "Edad", "Uso del móvil", "¿Ha reservado cita por internet?"),
    [P1], [21], [Mucho], [Sí, en la peluquería y en el fisio],
    [P2], [14], [Todo el día (redes sociales y juegos)], [No],
    [P3], [56], [Lo normal: WhatsApp y el banco], [Alguna vez, para el médico],
  ),
  caption: [Participantes],
)

#figure(
  tabla((auto, 1fr, auto, auto, auto), ("", "Tarea", "P1", "P2", "P3"),
    [T1], [Reservar una manicura sin cuenta y pagar con Bizum], [Bien], [Bien], [Le costó],
    [T2], [Cancelar esa cita con el código], [Bien], [Bien], [Bien, pero se asustó],
    [T3], [Crear una cuenta y comprar 2 aceites y 1 crema], [Le costó un poco], [Le costó], [Le costó bastante],
    [T4], [Cambiar la hora de la próxima cita desde el perfil], [Bien, pero desconfió], [Bien], [No se fía],
  ),
  caption: [Tareas y resultado de cada participante],
)

== Resultados

Los tres completaron las cuatro tareas, pero la de crear la cuenta (T3) les costó a todos:

- *T1:* a P1 el aviso de descuento le pareció casi un botón, y vio que el 15 % de 25 € no da 21 €. P2 no sabía qué es Bizum. A P3 las uñas del inicio no le parecieron botones.
- *T2:* a los tres les sorprendió que la cita se cancelase sin preguntar; P2 la canceló «casi sin querer».
- *T3:* el botón _Crear cuenta_ del inicio no hacía nada, y P2 casi se rinde. P3 vio que la dirección dejaba pagar con los campos vacíos y que la confirmación mostraba otra dirección.
- *T4:* P1 y P3 vieron que la cita pasaba también al jueves 10 sin pedirlo, y que el perfil seguía mostrando la cita cancelada con un importe de 30 €.

Al final, P3 pidió letra más grande y P2, que las uñas dijeran mejor qué es cada una. El descuento solo le quedó claro a P1. Las notas fueron 7, 7 y 5 (media *6,3*), y P1 resumió que la app «falla en la coherencia de los datos».

== Problemas observados

Uso la misma matriz, pero la frecuencia es cuántos participantes se toparon con el problema: *baja* uno, *media* dos y *alta* los tres.

#figure(
  tabla((auto, 1fr, auto, auto, auto, auto), ("", "Problema", "Quién", "F × I", "Gravedad", "Heurística"),
    [U-01], [_Crear cuenta_ del inicio y del aviso de la reserva no hacen nada], [P1, P2, P3], [A × A], [Grave], [Nuevo],
    [U-02], [La cita se cancela sin pedir confirmación], [P1, P2, P3], [A × A], [Grave], [G-01],
    [U-03], [El perfil muestra la cita cancelada y 30 € en vez de 25 €], [P1, P3], [M × M], [Moderado], [Nuevo],
    [U-04], [Al cambiar la hora también cambia el día], [P1, P3], [M × M], [Moderado], [L-04],
    [U-05], [21 € no es el 15 % de 25 €], [P1, P3], [M × M], [Moderado], [Nuevo],
    [U-06], [Las uñas del inicio no parecen botones], [P2, P3], [M × M], [Moderado], [Nuevo],
    [U-07], [La dirección deja pagar vacía y la confirmación muestra otra], [P3], [B × A], [Moderado], [Nuevo],
    [U-08], [«Mi cita» en Malva se lee mal], [P2], [B × M], [Leve], [M-05],
    [U-09], [Los textos grises pequeños cuestan de leer], [P3], [B × M], [Leve], [Nuevo],
    [U-10], [El aviso de descuento se confunde con el botón], [P1], [B × B], [Leve], [Nuevo],
    [U-11], [No se explica qué es Bizum], [P2], [B × B], [Leve], [Nuevo],
  ),
  caption: [Problemas de la prueba con usuarios],
)

La prueba confirma el problema grave de la evaluación heurística (G-01), pero sobre todo encuentra problemas que esta no vio: un enlace roto justo donde se anuncia el descuento (los botones perdieron la interacción al preparar el mapa de pantallas, después de revisar las conexiones) y datos incoherentes que hacen desconfiar de la app. En cambio, nadie mencionó el indicador de pasos ni los nombres de los botones. Con tres participantes los datos no son representativos, pero los problemas graves los encontraron los tres.

= Prototipo v2

#link(url-prototipo-2)[Enlace al prototipo v2].

Copié las pantallas de la v1 en una página nueva y apliqué ahí las mejoras, dejando la v1 tal cual la probaron los participantes. Como las dos versiones comparten componentes y variables, los cambios van en componentes y variables nuevos que solo usa la v2. Corregí primero los problemas graves y moderados y después los leves, y al final revisé otra vez todas las conexiones.

#figure(
  tabla((auto, auto, 1fr), ("", "Origen", "Cambio en la v2"),
    [1], [U-01, M-08], [_Crear cuenta_ y _Entrar_ vuelven a funcionar. Si el registro empieza en la reserva, se vuelve a ella con el descuento aplicado.],
    [2], [G-01, U-02], [_Cancelar cita_ pide confirmación: «¿Cancelar la cita del 4 de diciembre a las 17:00? Te devolveremos 25 €».],
    [3], [U-03], [Tras cancelar, el perfil dice «No tienes citas próximas». El importe de la cita ya no se mezcla con el de la compra.],
    [4], [U-04, L-04], [El día nuevo se elige tocándolo en el calendario y el selector de hora muestra ese día.],
    [5], [U-05], [Precios con cuenta exactos: 21,25 €, 32,30 € y 25,50 €.],
    [6], [U-06, M-05, U-08], [Cada uña lleva una flecha; _Mi cita_ tiene texto Berenjena y un subtítulo que dice para qué sirve.],
    [7], [U-07], [La dirección se rellena al tocar los campos, _Continuar_ está desactivado hasta entonces y la confirmación muestra la dirección escrita.],
    [8], [M-01], [Barra de tres pasos en la reserva y en la compra.],
    [9], [M-02], [El registro marca en Lacre el campo con error y dice qué hacer.],
    [10], [M-03], [El − se desactiva en 0 y _Continuar_ con la cesta vacía.],
    [11], [M-04], [Todos los botones para avanzar dicen _Continuar_; el final, _Pagar 25 €_.],
    [12], [M-06], [Pantalla _Ayuda y contacto_ (teléfono, horario y preguntas frecuentes), desde _Mi perfil_ y _Mi cita_.],
    [13], [M-07], [Las opciones de pago se marcan y se avanza con _Continuar_.],
    [14], [M-09], [_Datos tarjeta_ tiene botón atrás.],
    [15], [L-01], [Botón _Copiar código_ con el aviso «Código copiado», y el código en la próxima cita del perfil.],
    [16], [L-02], [Los resúmenes de la compra ocultan los productos con 0 unidades.],
    [17], [L-03], [La hora elegida aparece resaltada en el selector.],
    [18], [L-05], [Aviso «Datos guardados» al volver al perfil.],
    [19], [U-09], [Ningún texto por debajo de 14 px y un gris secundario más oscuro (contraste de 4,8:1 a 7,1:1).],
    [20], [U-10], [El aviso de descuento es una nota con icono y fondo claro, sin forma de botón.],
    [21], [U-11], [Debajo de Bizum: «Pagas con tu número de móvil desde la app de tu banco».],
    [22], [H-8], [Espaciados en múltiplos de 8 y botones principales que se oscurecen al pulsarlos.],
  ),
  caption: [Mejoras de la v2],
)

No repetí la prueba con usuarios sobre la v2, así que solo he comprobado que cada cambio funciona, no que resuelva el problema para los usuarios.

= Conclusiones

La base del diseño funcionó: los tres participantes acabaron todas las tareas y les gustó el aspecto de la app. Lo que bajó la nota no fue el diseño, sino un botón roto y datos incoherentes, cosas que yo no veía porque conocía el prototipo. Por eso la evaluación heurística y la prueba con usuarios se complementan: cada una encontró problemas que la otra no vio.

Las limitaciones de Figma (no se puede escribir, el calendario es simulado y las condiciones son sencillas) obligan a simular parte del comportamiento. En una v3 repetiría la prueba con usuarios sobre la v2 y explicaría mejor el descuento, que solo entendió uno de los tres participantes.

= Horas dedicadas

No pude asistir a las sesiones de clase por incompatibilidad de horarios, así que todo el trabajo lo hice por mi cuenta. Son horas aproximadas, porque no las fui apuntando.

#figure(
  tabla((1fr, auto), ("Tarea", "Horas"),
    [Prototipo v1 en Figma], [13],
    [Evaluación heurística], [4],
    [Evaluación con usuarios], [1],
    [Prototipo v2], [6],
    [Redacción de la memoria], [4],
    [*Total*], [*28*],
  ),
  caption: [Horas dedicadas (aproximadas)],
)

= Bibliografía

- Nielsen, J. (1994). _10 Usability Heuristics for User Interface Design_. Nielsen Norman Group. #link("https://www.nngroup.com/articles/ten-usability-heuristics/")
- Nielsen, J. (2000). _Why You Only Need to Test with 5 Users_. Nielsen Norman Group. #link("https://www.nngroup.com/articles/why-you-only-need-to-test-with-5-users/")
- W3C (2018). _Web Content Accessibility Guidelines (WCAG) 2.1_. #link("https://www.w3.org/TR/WCAG21/")
- Apple. _Human Interface Guidelines: Accessibility_. #link("https://developer.apple.com/design/human-interface-guidelines/accessibility")
- Figma. _Guide to variables in Figma_. #link("https://help.figma.com/hc/en-us/articles/15339657135383")
- Apuntes de la asignatura, temas 3 (Prototipado y evaluación), 4 (Diseño centrado en el usuario) y 5 (Diseño gráfico).
