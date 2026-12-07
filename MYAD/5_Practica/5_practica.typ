#import "@local/informe:0.1.0": informe

#show: informe.with(
  titulo: "Análisis de datos con OLAP relacional (ROLAP)",
  subtitulo: "Práctica 5",
  asignatura: "Almacenes y Minería de Datos",
  autor: "Adrián Quiroga Linares",
  universidad: "Universidade de Santiago de Compostela",
  fecha: datetime.today(),
)

#show raw.where(block: true): it => block(fill: luma(245), inset: 8pt, radius: 3pt, width: 100%, text(size: 8pt, it))

= Introducción

El objetivo es resolver problemas OLAP directamente con SQL sobre el almacén de datos dwtornados de la práctica anterior, usando las extensiones analíticas de PostgreSQL:
- Operadores de agrupación avanzada (`GROUPING SETS`, `ROLLUP`, `CUBE`, junto con la función `GROUPING()`).
- Funciones de ventana (`OVER`, `PARTITION BY`, `RANK`).

Para ello he definido tres consultas, cada una centrada en uno de los operadores. En cada una se explica qué se quiere analizar y por qué se ha elegido ese operador, junto al correspondiente código SQL y su resultado.



== Esquema del almacén

El almacén sigue un esquema en estrella con una tabla de hechos y tres dimensiones:

- *`fenomenos`* (hechos): medidas `tornados`, `muertos`, `heridos` y claves foráneas
  `tiempo`, `localizacion`, `caracteristicas` (38 874 filas).
- *`tiempo`*: `ano`, `mes`, `dia`, `texto_mes` (años 1950–2021).
- *`localizacion`*: `codigo_estado`, `estado` (53 estados/territorios).
- *`caracteristicas`*: `magnitud` (escala F/EF 0–5, 999 = desconocida) y `texto_magnitud`.

== Entorno

La base de datos se ejecuta en PostgreSQL 16 dentro de un contenedor Docker (`pg-amd`)
definido en `docker-compose.yml`, cargado a partir del volcado `dwtornados.sql`. Las
consultas se ejecutaron con `psql`:

```bash
docker compose up -d
docker exec -i pg-amd psql -U alumno_amd -d dwtornados < consultas/q1_rollup.sql
docker exec -i pg-amd psql -U alumno_amd -d dwtornados < consultas/q2_cube.sql
docker exec -i pg-amd psql -U alumno_amd -d dwtornados < consultas/q3_ventana.sql
```

= Consulta 1 – ROLLUP: evolución de los tornados violentos por década

Analizo cómo evoluciona década a década el número de tornados violentos (los de magnitud 4-5) y su letalidad, obteniendo en una sola consulta el detalle por magnitud, el subtotal de cada década y el total general.

La década y la magnitud forman un análisis jerárquico (década, magnitud dentro de la década), por lo que uso `ROLLUP(decada, magnitud)` que genera los conjuntos `(decada, magnitud)`, `(decada)` y `()`. Un `CUBE` añadiría `(magnitud)` lo cual no aporta nada al análisis temporal. La función `GROUPING` se usa para etiquetar las filas de subtotal y de total en vez de mostrar `NULL`.

#figure(image("consultas/img/q1_codigo.png", width: 80%), caption: [Código SQL de la consulta 1])

#figure(image("consultas/img/q1_rollup.png", width: 58%), caption: [Resultado de la consulta 1])


Entre 1950 y 2021 hubo 640 tornados violentos que causaron 3 833 muertos. Su número cae a partir de los años 80 y la letalidad baja hasta un mínimo de 2.77 muertos/tornado en los 2000, lo que es coherente con la mejora de la sanidad y sistemas de alerta. En los 2010, sin embargo, se rompe la tendencia: solo 7 tornados de daño increíble provocaron 314 muertos (44.9 por tornado). La década de 2020 solo incluye 2020-2021 por lo que no es comparable con las demás.

= Consulta 2 – CUBE: estados del «Tornado Alley» por estación del año

Comparo cuatro estados representativos (Texas, Oklahoma, Kansas y Alabama) según el número de tornados y de muertos en cada estación del año, para saber cuándo y dónde se concentra el riesgo, y también si más tornados implica más víctimas.  

Estado y estación son independientes, no hay jerarquía entre ellas, así que interesan todas las combinaciones posibles, por lo que uso `CUBE(estado,estacion)` que genera los conjuntos `(estado, estacion)`, `(estado)`, `(estacion)` y `()`. La estación se calcula en una subconsulta a partir del mes para no repetir el `CASE`, y `GROUPING` sustituye a los `NULL` por "TODOS/TODAS".

#figure(image("consultas/img/q2_codigo.png", width: 80%), caption: [Código SQL de la consulta 2])

#figure(image("consultas/img/q2_cube.png", width: 62%), caption: [Resultado de la consulta 2])

La primavera concentra la mayoría de tornados (11 570 de 19 974) y el mayor porcentaje de muertos (1 535 de 1 888) de estos cuatro estados. Texas es el estado con más tornados (9 149), pero Alabama, con cuatro veces menos (2 358), tiene más muertos (665 contra 591 de Texas): su tasa es de 28.2 muertos por cada 100 tornados, frente a 6.5 en Texas, y en primavera llega a 47.7. También destaca que en invierno hay pocos tornados pero la letalidad (9.8) es mucho mayor que la de verano (2.6).

= Consulta 3 – Funciones de ventana: estados más letales de cada década


Para cada década, busco los tres estados con más muertos por tornados, su posición en el ranking y qué porcentaje de las muertes de esa década representan, para ver si las zonas de mayor riesgo se han desplazado con el tiempo.


Con un `GROUP BY` obtengo los muertos por década y estado, pero no puedo comparar cada estado con el resto de su década sin perder las filas. Las funciones de ventana sí que lo permiten:

- `rank() over (partition by decada order by sum(muertos) desc)` numera los estados.
- `sum(sum(muertos)) over (partition by decada)` calcula el total de la década en cada fila, el `sum` doble es necesario porque la ventana se aplica sobre un valor ya agregado por el `GROUP BY`.

Como una función de ventana no se puede usar en el `WHERE`, el filtro `ranking <= 3` se aplica en una consulta externa.

#figure(image("consultas/img/q3_codigo.png", width: 100%), caption: [Código SQL de la consulta 3])

#figure(image("consultas/img/q3_ventana.png", width: 70%), caption: [Resultado de la consulta 3])

Hasta los años 80 Texas es el líder de los rankings en 3 de las 4 décadas, pero desde los 90 los primeros puestos los ocupa el sureste (Alabama, Tennessee, Mississippi, Missouri). Alabama aparece en el top 3 en cuatro décadas y en los 2010 concentra casi el 30 % de todas las muertes del país.


= Dashboard en Tableau

El dashboard de la parte de Tableau está publicado en Tableau Public:

#link("https://public.tableau.com/views/TornadosEEUU_17930901731060/DashboardTornados")

= Conclusiones

Las extensiones OLAP de SQL permiten resolver en una sola consulta análisis que de otro modo necesitarían varias consultas unidas con `UNION ALL`. `ROLLUP` es el adecuado para jerarquías, `CUBE` para cruzar dimensiones independientes y las funciones de ventana para comparar cada fila con su grupo (rankings y porcentajes) sin perder el detalle.
