select
  case when grouping((t2.ano / 10) * 10) = 1 then 'TOTAL'
       else ((t2.ano / 10) * 10)::text || 's' end as decada,
  case when grouping((t2.ano / 10) * 10) = 1 then 'Total general'
       when grouping(c.texto_magnitud) = 1   then 'Subtotal década'
       else c.texto_magnitud end as magnitud,
  sum(f.tornados) as num_tornados,
  sum(f.muertos) as muertos,
  sum(f.heridos) as heridos,
  round(sum(f.muertos)::numeric / sum(f.tornados), 2) as muertos_por_tornado
from fenomenos f, tiempo t2, caracteristicas c
where f.tiempo = t2.id and f.caracteristicas = c.id
  and c.magnitud in (4, 5)
group by rollup ((t2.ano / 10) * 10, c.texto_magnitud)
order by (t2.ano / 10) * 10 nulls last, c.texto_magnitud nulls last;
