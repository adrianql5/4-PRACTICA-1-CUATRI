-- Consulta 3 (funciones de ventana): top 3 estados más letales de cada
-- década, con su ranking y el porcentaje que suponen sobre los muertos
-- de esa década.
select decada, estado, muertos, ranking, pct_muertos_decada
from (
  select ((t2.ano / 10) * 10)::text || 's'                         as decada,
         l.estado,
         sum(f.muertos)                                            as muertos,
         rank() over (partition by (t2.ano / 10) * 10
                      order by sum(f.muertos) desc)                as ranking,
         round(100.0 * sum(f.muertos)
               / sum(sum(f.muertos)) over (partition by (t2.ano / 10) * 10), 1)
                                                                   as pct_muertos_decada
  from fenomenos f, tiempo t2, localizacion l
  where f.tiempo = t2.id and f.localizacion = l.id
  group by (t2.ano / 10) * 10, l.estado
) r
where ranking <= 3
order by decada, ranking;
