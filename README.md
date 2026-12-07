# Practicas de 4º - 1er Cuatrimestre

Repositorio con practicas, entregables, codigo fuente y material auxiliar de varias asignaturas del primer cuatrimestre de cuarto.

## Contenido

El proyecto esta organizado por asignaturas:

- `COMPNU/`: practicas de computacion en la nube sobre AWS: web estatica en S3, balanceo y autoescalado, Lambda, Docker Compose, infraestructura como codigo con OpenTofu, Kubernetes, microservicios con Spring Boot y una aplicacion serverless de procesado de imagenes.
- `ENCO/`: practicas de configuracion de racks y servidores HP, cluster HDFS con Docker, RAID 5, almacenamiento HP EVA y copias de seguridad con Amanda, ademas de boletines.
- `IPO/`: practicas de interaccion persona-ordenador: analisis heuristico, prototipado y evaluacion de la usabilidad, con memorias en Typst y Word y la presentacion de la practica 5.
- `MYAD/`: practicas de almacenes y mineria de datos: modelado dimensional en SQL, ETL con Pentaho (Kettle), cubos y visualizacion con Tableau, y boletines de ETL y machine learning con RapidMiner. En `AlmacenesDatos/` esta la practica grupal completa (almacen de datos de un supermercado: memoria, script SQL, cubo, ETL, libro de Tableau y datos fuente).
- `SISIN/`: practicas de sistemas inteligentes en notebooks de Python: temple simulado, algoritmos geneticos y colonias de hormigas.
- **ENSER**: el proyecto de la asignatura (TapeaCompostela, backend en Spring Boot y clientes web) tiene su propio repositorio: **[github.com/adrianql5/TapeaCompostela](https://github.com/adrianql5/TapeaCompostela)**.

## Estructura rapida

```text
.
|-- COMPNU/
|-- ENCO/
|-- IPO/
|-- MYAD/
|-- SISIN/
|-- .gitignore
`-- README.md
```

## Tecnologias y formatos presentes

- AWS (S3, EC2, ALB, Lambda, SQS), OpenTofu/Terraform, Docker, Kubernetes, LocalStack, Java y Spring Boot con Gradle en `COMPNU/`.
- Docker, Hadoop/HDFS y ficheros de configuracion de servidores HP (`.hpa`) en `ENCO/`.
- SQL, Pentaho (`.ktr`, `.kjb`), Tableau (`.twb`) y RapidMiner (`.rmp`) en `MYAD/`.
- Python y Jupyter notebooks en `SISIN/`.
- Typst y Markdown para las memorias de `IPO/` y de otras asignaturas.
- Documentacion en PDF, DOCX y PPTX, y capturas y material grafico de apoyo en varias carpetas.

## Como navegar el repositorio

1. Entra en la carpeta de la asignatura que te interese.
2. Dentro, cada practica esta en `N_Practica/` (por ejemplo `COMPNU/6_Practica/`).
3. Abre la practica correspondiente para ver codigo, memoria o enunciados.

## Notas

- El repositorio mezcla codigo fuente, entregables finales y ficheros auxiliares generados durante el desarrollo.
- No se incluyen claves, ficheros `.env` ni estados de Terraform/OpenTofu. Para desplegar las practicas de `COMPNU/` hay que usar credenciales propias.
- Tampoco se incluyen entornos virtuales, carpetas `.terraform/`, compilados, datos de HDFS ni ficheros comprimidos grandes (maquinas virtuales, distribuciones de Hadoop o los `.zip` de las entregas).
- Se ha ajustado el `.gitignore` para evitar que caches y artefactos de compilacion nuevos entren por error en futuros commits.
