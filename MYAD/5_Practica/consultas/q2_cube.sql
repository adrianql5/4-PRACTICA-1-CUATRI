select
  case when grouping(estado)   = 1 then 'TODOS' else estado end as estado,
  case when grouping(estacion) = 1 then 'TODAS' else estacion end as estacion,
  sum(tornados) as num_tornados,
  sum(muertos) as muertos,
  round(100.0 * sum(muertos) / sum(tornados), 1) as muertos_cada_100
from (
  select l.estado,
         case when t2.mes in (3, 4, 5)   then '1-Primavera'
              when t2.mes in (6, 7, 8)   then '2-Verano'
              when t2.mes in (9, 10, 11) then '3-Otoño'
              else '4-Invierno' end as estacion,
         f.tornados, f.muertos
  from fenomenos f, tiempo t2, localizacion l
  where f.tiempo = t2.id and f.localizacion = l.id
    and l.codigo_estado in ('TX', 'OK', 'KS', 'AL')
) x
group by cube (estado, estacion)
order by grouping(estado), estado, grouping(estacion), estacion;
