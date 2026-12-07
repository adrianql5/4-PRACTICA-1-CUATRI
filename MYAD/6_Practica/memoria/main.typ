// Memoria P6 – Boletín 1 RapidMiner (Almacenes y Minería de Datos, USC)
// Calco de boletin1EjerciciosRapidMineETL_alumnos.docx
// Compilar desde la carpeta memoria/:  typst compile main.typ 6_practica.pdf
// o en vivo:                            typst watch main.typ 6_practica.pdf

#let gris = rgb("#434343")
#let azul = rgb("#1f4e79")

#set document(title: "Boletín 1 – Exploración y preparación de los datos con RapidMiner")
#set text(font: "Arial", size: 11pt, lang: "es")
#set par(justify: true, leading: 0.7em)
#set smartquote(enabled: false)

#set page(
  paper: "a4",
  margin: (top: 4.6cm, bottom: 2.54cm, x: 2.54cm),
  header-ascent: 0.9cm,
  header: table(
    columns: (12.09cm, 3.78cm),
    stroke: 0.75pt,
    inset: 0.18cm,
    align: (left + top, center + horizon),
    text(fill: gris)[ALMACENES Y MINERÍA DE DATOS \ GRADO EN INGENIERÍA INFORMÁTICA],
    image("logo_usc.png", width: 3.36cm),
  ),
  footer: align(right, context counter(page).display()),
)

// ---------- Utilidades (sangrías y viñetas como en el .docx) ----------
#let sangria(n) = (n + 1) * 1.27cm
#let item(nivel, marca, body) = block(above: 0.6em, below: 0.6em, pad(
  left: sangria(nivel) - 0.635cm,
  grid(columns: (0.635cm, 1fr), marca, body),
))
#let ej(n, body) = item(0, strong[#n.], strong(body))   // 1., 2., ... (negrita)
#let b1(body) = item(1, [○], body)
#let b2(body) = item(2, text(size: 8pt)[■], body)
#let b3(body) = item(3, [●], body)
#let b4(body) = item(4, [○], body)
#let p(izq, body) = block(above: 0.6em, below: 0.6em, pad(left: izq, body))
#let seccion(body) = block(above: 1.4em, below: 0.8em, strong(body))

// Respuesta (texto en azul debajo de la pregunta)
#let r(body) = text(fill: azul, body)

// Caja gris "GRÁFICO": sin imágenes muestra el hueco; con imágenes las inserta
#let grafico(alto: 6.6cm, ..imgs) = block(above: 0.8em, below: 0.8em, pad(left: 2.54cm, block(
  width: 13.38cm,
  fill: rgb("#f3f3f3"),
  stroke: 0.75pt,
  inset: 0.18cm,
  if imgs.pos().len() == 0 {
    box(height: alto - 0.36cm, width: 100%, align(center + horizon)[GRÁFICO])
  } else {
    stack(spacing: 0.3cm, ..imgs.pos().map(f => image(f, width: 100%)))
  },
)))

// ---------- Cabecera del boletín ----------
#line(length: 100%, stroke: 0.5pt + gray)
#align(center, text(fill: gris, weight: "bold")[BOLETÍN 1 – Exploración y preparación de los datos con RapidMiner])
#line(length: 100%, stroke: 0.5pt + gray)

#v(0.4em)
Nombre y apellidos: Adrián Quiroga Linares

#box(fill: rgb("#dbe5f1"), inset: (x: 0.1cm, y: 0.15cm))[Grupo (día) de prácticas: Lunes]

#v(0.8em)
*El archivo “estudiantes.csv” contiene información de alumnos de dos colegios secundarios de España con el fin de analizar la adicción al alcohol en el nivel secundario y la forma en que este afecta a los estudiantes tanto en sus relaciones como en sus estudios.*

A continuación, se muestra una descripción de los atributos (columnas) contenidos en el fichero.

#table(
  columns: (4.45cm, 11.43cm),
  stroke: 0.75pt,
  inset: (x: 0.18cm, y: 0.12cm),
  fill: (_, y) => if y == 0 { rgb("#d9d2e9") },
  table.header(align(center)[*Atributo*], align(center)[*Descripción*]),
  [escuela], ["GP" - Gabriel Pérez o "MS" - Marcial Salvador],
  [sexo], [“F” - Femenino o “M” - Masculino],
  [edad], [valor numérico entre 15 y 22],
  [ámbito], ["Rural" o "Urbano"],
  [grupo\_familiar], [Tamaño del grupo familiar (\<=3 o \>3 integrantes)],
  [estado\_padres], [Si viven "juntos" o "separados"],
  [educ\_madre], [Nivel educativo de la madre],
  [educ\_padre], [Nivel educativo del padre],
  [trabajo\_madre], [Tipo de trabajo de la madre],
  [trabajo\_padre], [Tipo de trabajo del padre],
  [razon\_escuela], [Motivos por los cuales eligió esa escuela],
  [tutor], [Indica quien es el tutor legal del estudiante],
  [duracion\_viaje], [Tiempo que tarda en llegar a la escuela],
  [tiempo\_estudio], [Cantidad de horas que estudia por semana],
  [asignaturas\_perdidas], [Cant. de materias suspendidas. Vale N si 0\<=N\<3 sino 3],
  [becas], [Si tiene beca de estudios],
  [apoyo\_familiar], [Si su familia lo ayuda económicamente],
  [clases\_particulares], [Si va a clases particulares],
  [act\_extracurriculares], [Si realiza actividades extracurriculares],
  [fue\_guarderia], [Si fue a guardería],
  [quiere\_educ\_superior], [Si piensa ir a la Universidad],
  [internet\_casa], [Si posee internet en su casa],
  [en\_pareja], [Si vive en pareja],
  [rel\_familia], [Tipo de relación que tiene con sus familiares],
  [tiempo\_libre], [Cantidad de tiempo libre que dispone],
  [sale\_con\_amigos], [Si sale con amigos],
  [alcohol\_diario], [Veces que consume alcohol diariamente],
  [alcohol\_semanal], [Veces que consume alcohol semanalmente],
  [salud], [Estado de salud],
  [ausencias], [Cantidad de ausencias a la escuela],
  [nota\_1er\_parcial], [Calificación del 1er. Parcial],
  [nota\_2do\_parcial], [Calificación del 2do. Parcial],
  [nota\_final], [Nota Final],
)

// =====================================================================
#seccion[EXPLORACIÓN DE LOS DATOS]

#ej(1)[Responde a las siguientes cuestiones:]
#b1[¿Cuántos alumnos se han incluido en el fichero? \ #r[1044]]
#b1[¿Cuántos alumnos han estudiado en el colegio Gabriel Pérez? \ #r[772]]
#b1[¿Cuál es el atributo con mayor cantidad de valores faltantes? \ #r[estado\_padres (175)]]
#b1[¿Cuál es la edad media de los estudiantes? \ #r[16,73 años]]
#b1[¿Cuál es la moda para el atributo edad? \ #r[16 años]]
#b1[¿Cuántas veces se repite? \ #r[281]]
#b1[¿Sin tener en cuenta los datos faltantes, que porcentaje de alumnos tienen a sus padres separados? \ #r[121 / 869 = 13,92 %]]
#b1[¿En cuál de los dos parciales se sacan notas más altas? \ #r[En el 2º (media 11,25 frente a 11,21)]]

#grafico("capturas/1_captura.png")

#ej(2)[Realizad los gráficos que mejor representen las siguientes situaciones:]
#b1[Analizad la distribución de la frecuencia de las notas finales obtenidas (variable notas\_finales). Analizadlas con división y sin división por sexo.]

#grafico("capturas/2a_hist.png", "capturas/2a_hist_sexo.png")

#p(sangria(1))[Empleando los gráficos necesarios, contestad justificando las siguientes preguntas (igual es necesario cambiar el tamaño de los intervalos de cada barra, bins, para responder mejor a las preguntas formuladas).]
#b2[¿Cuál es el valor moda? \ #r[10 (153 alumnos)]]
#b2[¿Cuántos alumnos han alcanzado una nota final entre 2 y 3? \ #r[0]]
#b2[De todos los que han alcanzado una nota final entre 15 y 16. ¿Cuántos son hombres? #h(2em) ¿Y mujeres? \ #r[34 hombres y 48 mujeres]]
#b2[¿Se puede decir que la muestra poblacional de mujeres examinadas es mayor que la de hombres? \ #r[Sí: 591 mujeres frente a 453 hombres; la barra de F supera a la de M en casi todos los intervalos]]

#b1[Analizad la dispersión (scatter plot) de las notas obtenidas por los alumnos en los exámenes parciales (nota\_1er\_parcial, nota\_2do\_parcial) así como su influencia (correlación) en la nota final.]

#grafico("capturas/2a_scatter.png", "capturas/2b_correlacion.png")

#p(sangria(1))[Analizad los gráficos de dispersión generados y contestad las siguientes preguntas sobre la correlación entre los datos (si existiese).]
#b2[¿Existe una correlación positiva, negativa o neutra entre las notas de los dos parciales? \ #r[Positiva]]
#b2[¿La correlación entre las notas de los parciales es una correlación lineal o exponencial? \ #r[Lineal]]
#b2[¿Qué intensidad tiene la correlación entre las notas de los parciales? (requiere el empleo del operador _Correlation Matrix_) \ #r[Muy alta (r = 0,859)]]
#b3[Coeficiente #h(1em) Interpretación]
#b4[0 #h(1em) Nula]
#b4[\>0.0 – 0.2 #h(1em) Muy baja]
#b4[\>0.2 – 0.4 #h(1em) Baja]
#b4[\>0.4 – 0.6 #h(1em) Moderada]
#b4[\>0.6 – 0.8 #h(1em) Alta]
#b4[\>0.8 – \<1.0 #h(1em) Muy alta]
#b4[1.0 #h(1em) Perfecta]

#b1[Obtened una gráfica (boxplot) que muestre la visión general de la simetría de la distribución de la nota\_final obtenida por los alumnos agrupados por la escuela]

#grafico("capturas/2c_boxplot.png")

#p(sangria(1))[Contesta y justifica las siguientes preguntas a la vista del gráfico.]
#b2[¿Si tuvieras que elegir un colegio para llevar a tus hijos a cuál sería? \ #r[Gabriel Pérez (GP): mediana 12 frente a 10 y caja más alta (Q1–Q3: 10–14 frente a 9–13), con dispersión similar]]

// =====================================================================
#seccion[INGENIERÍA DE VARIABLES]

#ej(3)[Se considera que un estudiante es mayor de edad si tiene al menos 18 años. Se pide usar el operador GenerateAttributes para crear un nuevo atributo (mayor\_edad) que tome el valor “true” cuando la edad del estudiante sea mayor o igual a 18 años y “false” en caso contrario. Luego debéis realizar un gráfico con un diagrama de barras mostrando el reparto de los alumnos en base a la nueva variable.]
#p(sangria(0))[#r[Expresión: `edad >= 18` \ false: 752 (72 %) · true: 292 (28 %)]]

#grafico("capturas/3_mayor_edad.png")

#ej(4)[Los atributos “educ\_madre” y “educ\_padre” indican la educación recibida por el padre y por la madre de cada estudiante, respectivamente. Los valores posibles son “ninguna”, “primaria (hasta 4to)”, “primaria (hasta 9no)”, “secundaria” y “universitaria”. Utilice el operador Map para mapear estos valores de la siguiente forma: “ninguna” = 0, “primaria (hasta 4to)” = 1, “primaria (hasta 9no)” = 2, “secundaria” = 4 y “universitaria” = 6. A continuación usar el operador Parse Numbers para convertir los valores de estos atributos en numéricos.]
#p(sangria(0))[Realizad los diagramas y operaciones que consideréis oportunos para responder a las siguientes cuestiones:]
#b2[¿Quién tiene, de media, un mayor nivel de estudios? \ #r[Las madres (media 3,42 frente a 3,04 de los padres)]]
#b2[¿Cuál es el valor moda en los estudios de los hombres? \ #r[2 – primaria (hasta 9no), 324 padres]]
#b2[¿Y en el de las mujeres? \ #r[6 – universitaria, 306 madres]]
#b2[¿Existe una algún tipo de correlación entre el nivel educativo de las madres y de los padres? \ #r[Sí, positiva y alta (r = 0,643)]]

#grafico("capturas/4_hist_educ.png", "capturas/4_correlacion.png")

#ej(5)[Discretizad el atributo “edad” en tres intervalos (bins) de dos formas diferentes: (i) usando una discretización por rango (operador DiscretizeByBinning) y (ii) utilizando discretización por frecuencia (operador DiscretizeByFrecuency).]
#p(1.25cm)[Analizad y comparad los resultados obtenidos. ¿Como quedaría la distribución en grupos para cada una de las operaciones realizadas? ¿Son las dos opciones adecuadas? \ #r[Binning (mismo ancho): range1 [−∞–17,33] = 752, range2 [17,33–19,67] = 278, range3 [19,67–∞] = 14. Muy desequilibrado: el 3er grupo apenas tiene alumnos (1,3 %). \ Frequency (misma frecuencia): range1 [−∞–16,5] = 475, range2 [16,5–17,5] = 277, range3 [17,5–∞] = 292. Más equilibrado, aunque no exacto porque las edades se repiten. \ No son igual de adecuadas: al concentrarse la edad entre 15 y 18, la discretización por frecuencia es la más útil; la de rango deja un grupo casi vacío.]]

#grafico("capturas/5_binning.png", "capturas/5_frecuencia.png")

#ej(6)[Generad un nuevo atributo denominado nota\_final\_texto a partir de los valores del atributo nota\_final que contenga los siguientes valores:]
#p(sangria(1))[(i) suspenso si nota\_final \< 10, (ii) aprobado, si 10 ≤ nota\_final \< 14, (iii) notable, si 14 ≤ nota\_final \< 18, (iii) sobresaliente, si 18 ≤ nota\_final \< 20 y (iv) matrícula de honor si ha obtenido sobresaliente y el número de ausencias es menor que 5.]
#p(sangria(1))[#r[Expresión:]
#text(fill: azul, size: 9pt)[```
if(nota_final<10,"suspenso",
 if(nota_final<14,"aprobado",
  if(nota_final<18,"notable",
   if(ausencias<5,"matricula de honor","sobresaliente"))))
```]]
#item(0, [•])[Cread un gráfico de barras para poder contestar las siguientes preguntas.]
#item(0, [•])[¿Cuántos alumnos han obtenido la calificación de notable? \ #r[259]]
#item(0, [•])[¿Cuál es la nota moda? \ #r[Aprobado (520)]]
#item(0, [•])[¿Cuál de los dos sexos ha sacado mayor número de matrículas de honor? \ #r[Mujeres (15 frente a 10)]]

#grafico("capturas/6_barras.png", "capturas/6_barras_sexo.png")

// =====================================================================
#seccion[GESTIÓN DE VALORES DESCONOCIDOS]

#ej(7)[Existen atributos que contienen en algunos casos valores desconocidos. Estos valores pueden crear (a posteriori) modelos de aprendizaje (Machine Learning) inconsistentes o con un bajo rendimiento. Por tanto, es importante manejar con cuidado estos tipos de atributos. Para ellos se pide realizar las siguientes tareas:]
#item(1, [a.])[Diseñad un proceso que permite eliminar todas las instancias que tengan algún atributo con valor desconocido (usad FilterExamples).]
#p(4.45cm)[¿Cuántas instancias se eliminaron? \ #r[609]]
#p(4.45cm)[¿Cuántas quedan? \ #r[435]]
#item(1, [b.])[Diseñad un proceso que permita eliminar solamente las instancias con valores desconocidos que están relacionadas con el estado civil (estado\_padres) y el trabajo de los padres (trabajo\_madre, trabajo\_padre).]
#p(3.81cm)[¿Cuántas instancias se eliminaron? \ #r[256]]
#p(3.81cm)[¿Cuántas quedan? \ #r[788]]
#p(3.75cm)[Haz un gráfico combinado (un bar plot doble superpuesto empleado add new plot) y responde a las siguientes cuestiones:]
#item(2, [●])[¿Cuántas mujeres se dedican al sector educativo? \ #r[96]]
#item(2, [●])[¿Cuál es el sector predominante en los hombres? \ #r["otro" (413); sin contar "otro", servicios públicos (231)]]
#item(1, [c.])[Modificar el atributo becas para que los valores desconocidos se cambien automáticamente en el valor más común.]
#item(2, [●])[¿Cuál es el valor por el que se ha cambiado? \ #r["no" (moda): becas pasa de 814 no / 119 sí / 111 desconocidos a 925 no / 119 sí]]
#item(2, [●])[¿Qué opináis sobre este proceso? ¿Es justo? \ #r[No del todo: se asume que los 111 alumnos sin dato no tienen beca solo porque es lo más frecuente; el "no" pasa del 78 % al 89 % y se sesga hacia la clase mayoritaria. Sería mejor tratar el desconocido como categoría propia o imputarlo con un modelo a partir de otros atributos.]]

#grafico("capturas/7b_trabajos.png", "capturas/7c_becas.png")
