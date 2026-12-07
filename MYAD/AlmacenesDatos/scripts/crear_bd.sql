-- =============================================================================
-- Práctica grupal de Almacenes de Datos: supermercado de productos frescos
-- Script de creación del esquema en estrella (PostgreSQL)
--
-- Uso:
--   1. Crear la base de datos (una sola vez):   CREATE DATABASE supermercado;
--   2. Ejecutar este script conectado a ella:   psql -d supermercado -f crear_bd.sql
--
-- El script es repetible: borra las tablas si ya existen y las vuelve a crear
-- vacías. La carga de datos la hace la ETL de PDI.
--
-- Grano de fact_ventas:
--   una fila = lo vendido de un producto, en un día, en una hora y con un tipo
--   de operación (venta o devolución, con o sin descuento).
--
-- Convención de nombres: minúsculas y snake_case. PostgreSQL pasa a minúsculas
-- los identificadores sin comillas, y así se evita tener que entrecomillarlos
-- en PDI, en el XML del cubo y en Tableau. Equivalencias con el modelo:
--   DimFecha -> dim_fecha, DimFranjaHoraria -> dim_franja_horaria,
--   DimProducto -> dim_producto, DimTipoOperacion -> dim_tipo_operacion,
--   FactVentas -> fact_ventas.
-- =============================================================================

-- Los valores con tilde (Mañana, Otoño…) deben leerse como UTF-8 aunque el
-- script se lance desde una consola de Windows (que usa WIN1252).
SET client_encoding = 'UTF8';

DROP TABLE IF EXISTS fact_ventas CASCADE;
DROP TABLE IF EXISTS dim_fecha CASCADE;
DROP TABLE IF EXISTS dim_franja_horaria CASCADE;
DROP TABLE IF EXISTS dim_producto CASCADE;
DROP TABLE IF EXISTS dim_tipo_operacion CASCADE;


-- -----------------------------------------------------------------------------
-- DimFecha: una fila por día del periodo de ventas (1/7/2020 – 30/6/2023),
-- también los días sin ventas.
-- Jerarquía: dia -> mes -> trimestre -> anio
-- -----------------------------------------------------------------------------
CREATE TABLE dim_fecha (
    id_fecha        INTEGER      PRIMARY KEY,            -- aaaammdd, p. ej. 20200701
    fecha           DATE         NOT NULL UNIQUE,
    dia             SMALLINT     NOT NULL CHECK (dia BETWEEN 1 AND 31),
    dia_semana      SMALLINT     NOT NULL CHECK (dia_semana BETWEEN 1 AND 7),  -- 1 = lunes (ISO); sirve para ordenar nombre_dia
    nombre_dia      VARCHAR(10)  NOT NULL,               -- Lunes … Domingo
    mes             SMALLINT     NOT NULL CHECK (mes BETWEEN 1 AND 12),
    nombre_mes      VARCHAR(10)  NOT NULL,               -- Enero … Diciembre
    trimestre       SMALLINT     NOT NULL CHECK (trimestre BETWEEN 1 AND 4),
    anio            SMALLINT     NOT NULL,
    fin_de_semana   BOOLEAN      NOT NULL,               -- sábado o domingo según el calendario
    estacion        VARCHAR(10)  NOT NULL
                    CHECK (estacion IN ('Primavera', 'Verano', 'Otoño', 'Invierno')),
    tipo_dia        VARCHAR(25)  NOT NULL
                    CHECK (tipo_dia IN ('Laborable', 'Fin de semana', 'Festivo',
                                        'Laborable de recuperación')),
    festivo         BOOLEAN      NOT NULL,
    nombre_festivo  VARCHAR(60),                         -- NULL si no es festivo

    CONSTRAINT ck_fecha_id      CHECK (id_fecha = CAST(TO_CHAR(fecha, 'YYYYMMDD') AS INTEGER)),
    CONSTRAINT ck_fecha_partes  CHECK (dia = EXTRACT(DAY FROM fecha)
                                   AND mes = EXTRACT(MONTH FROM fecha)
                                   AND anio = EXTRACT(YEAR FROM fecha)
                                   AND trimestre = EXTRACT(QUARTER FROM fecha)
                                   AND dia_semana = EXTRACT(ISODOW FROM fecha)),
    CONSTRAINT ck_fin_de_semana CHECK (fin_de_semana = (dia_semana >= 6)),
    CONSTRAINT ck_festivo       CHECK (festivo = (tipo_dia = 'Festivo')),
    CONSTRAINT ck_nombre_fest   CHECK ((festivo AND nombre_festivo IS NOT NULL)
                                    OR (NOT festivo AND nombre_festivo IS NULL)),
    CONSTRAINT ck_recuperacion  CHECK (tipo_dia <> 'Laborable de recuperación' OR fin_de_semana)
);

COMMENT ON TABLE  dim_fecha IS 'Dimensión fecha. Una fila por día del periodo de ventas, aunque no haya ventas.';
COMMENT ON COLUMN dim_fecha.id_fecha IS 'Clave con formato aaaammdd.';
COMMENT ON COLUMN dim_fecha.estacion IS 'Estación meteorológica del hemisferio norte: primavera mar-may, verano jun-ago, otoño sep-nov, invierno dic-feb.';
COMMENT ON COLUMN dim_fecha.tipo_dia IS 'Festivo oficial, laborable de recuperación (fin de semana que se trabaja, 调休), fin de semana o laborable. Festivo tiene prioridad sobre fin de semana.';
COMMENT ON COLUMN dim_fecha.nombre_festivo IS 'Nombre del festivo oficial (datos/fuentes/festivos_china.csv). NULL en los días que no son festivos.';


-- -----------------------------------------------------------------------------
-- DimFranjaHoraria: una fila por hora del día (8 a 23), con su franja.
-- Jerarquía: hora -> franja
-- -----------------------------------------------------------------------------
CREATE TABLE dim_franja_horaria (
    id_franja_horaria  SMALLINT     PRIMARY KEY,         -- igual a la hora (8 … 23)
    hora               SMALLINT     NOT NULL UNIQUE CHECK (hora BETWEEN 0 AND 23),
    franja             VARCHAR(10)  NOT NULL
                       CHECK (franja IN ('Mañana', 'Mediodía', 'Tarde', 'Noche')),
    orden_franja       SMALLINT     NOT NULL CHECK (orden_franja BETWEEN 1 AND 4),  -- para ordenar las franjas en el cubo

    CONSTRAINT ck_franja_id CHECK (id_franja_horaria = hora),
    CONSTRAINT ck_franja    CHECK (
        (franja = 'Mañana'   AND orden_franja = 1 AND hora BETWEEN  8 AND 11) OR
        (franja = 'Mediodía' AND orden_franja = 2 AND hora BETWEEN 12 AND 14) OR
        (franja = 'Tarde'    AND orden_franja = 3 AND hora BETWEEN 15 AND 18) OR
        (franja = 'Noche'    AND orden_franja = 4 AND hora BETWEEN 19 AND 23))
);

COMMENT ON TABLE dim_franja_horaria IS 'Dimensión hora del día. Una fila por hora (8-23) con su franja: mañana 8-11, mediodía 12-14, tarde 15-18, noche 19-23.';


-- -----------------------------------------------------------------------------
-- DimProducto: una fila por producto del catálogo (251), también los que no
-- se venden nunca.
-- Jerarquía: producto -> categoria
-- -----------------------------------------------------------------------------
CREATE TABLE dim_producto (
    id_producto       SERIAL        PRIMARY KEY,         -- clave subrogada
    codigo            VARCHAR(15)   NOT NULL UNIQUE,     -- Item Code (clave natural)
    nombre            VARCHAR(60)   NOT NULL,            -- Item Name (no es único)
    unidad_venta      VARCHAR(6)    NOT NULL CHECK (unidad_venta IN ('kg', 'unidad')),
    tasa_merma        NUMERIC(5,2)  NOT NULL CHECK (tasa_merma BETWEEN 0 AND 100),  -- Loss Rate (%), tal cual
    codigo_categoria  VARCHAR(10)   NOT NULL,            -- Category Code
    categoria         VARCHAR(40)   NOT NULL             -- Category Name
);

COMMENT ON TABLE  dim_producto IS 'Dimensión producto (productos.csv + mermas.csv). Clave natural: codigo.';
COMMENT ON COLUMN dim_producto.unidad_venta IS 'unidad si todas las ventas del producto tienen cantidad entera (bolsas, cajas, manojos, piezas); kg si no. Productos sin ventas: unidad si el nombre lleva (Bag), (Small Bag), (Box), (Bunch), (Ea), (250 G) o Gift Box; kg si no.';
COMMENT ON COLUMN dim_producto.tasa_merma IS 'Tasa de merma reciente (%) de mermas.csv, sin transformar.';


-- -----------------------------------------------------------------------------
-- DimTipoOperacion: dimensión de combinaciones (junk), 4 filas.
-- Valores de origen sin traducir: tipo sale/return, descuento Yes/No.
-- -----------------------------------------------------------------------------
CREATE TABLE dim_tipo_operacion (
    id_tipo_operacion  SERIAL      PRIMARY KEY,
    tipo               VARCHAR(6)  NOT NULL CHECK (tipo IN ('sale', 'return')),
    descuento          VARCHAR(3)  NOT NULL CHECK (descuento IN ('Yes', 'No')),

    CONSTRAINT uq_tipo_operacion UNIQUE (tipo, descuento)
);

COMMENT ON TABLE dim_tipo_operacion IS 'Combinaciones de Sale or Return y Discount (Yes/No) de ventas.csv.';


-- -----------------------------------------------------------------------------
-- FactVentas
-- -----------------------------------------------------------------------------
CREATE TABLE fact_ventas (
    id_fecha           INTEGER        NOT NULL REFERENCES dim_fecha (id_fecha),
    id_franja_horaria  SMALLINT       NOT NULL REFERENCES dim_franja_horaria (id_franja_horaria),
    id_producto        INTEGER        NOT NULL REFERENCES dim_producto (id_producto),
    id_tipo_operacion  INTEGER        NOT NULL REFERENCES dim_tipo_operacion (id_tipo_operacion),

    num_lineas         INTEGER        NOT NULL CHECK (num_lineas > 0),
    kg_vendidos        NUMERIC(12,3)  NOT NULL,          -- solo productos por kg; 0 en los de unidad
    unidades_vendidas  INTEGER        NOT NULL,          -- solo productos por unidad; 0 en los de kg
    importe            NUMERIC(15,5)  NOT NULL,          -- RMB; 5 decimales: cantidad (3) x precio (2)
    coste_mayorista    NUMERIC(15,5)  NOT NULL,          -- RMB, a precio mayorista del día
    margen             NUMERIC(15,5)  NOT NULL,          -- RMB, importe - coste_mayorista

    -- La clave sobre las cuatro FK garantiza el grano.
    CONSTRAINT pk_fact_ventas PRIMARY KEY (id_fecha, id_franja_horaria, id_producto, id_tipo_operacion),
    -- Cada fila es de un solo producto, así que solo puede tener una unidad.
    CONSTRAINT ck_una_unidad CHECK (kg_vendidos = 0 OR unidades_vendidas = 0)
);

-- La PK ya indexa id_fecha (es su primera columna); se indexan las demás FK
-- para las consultas del cubo que filtran por otras dimensiones.
CREATE INDEX ix_fact_franja   ON fact_ventas (id_franja_horaria);
CREATE INDEX ix_fact_producto ON fact_ventas (id_producto);
CREATE INDEX ix_fact_tipo     ON fact_ventas (id_tipo_operacion);

COMMENT ON TABLE  fact_ventas IS 'Ventas agregadas por producto, día, hora y tipo de operación a partir de las líneas de ventas.csv.';
COMMENT ON COLUMN fact_ventas.num_lineas IS 'Número de líneas de ventas.csv agregadas en la fila.';
COMMENT ON COLUMN fact_ventas.kg_vendidos IS 'Suma de Quantity Sold de los productos por kg. Negativo en las devoluciones.';
COMMENT ON COLUMN fact_ventas.unidades_vendidas IS 'Suma de Quantity Sold de los productos que se venden por unidad (siempre entera). Negativo en las devoluciones.';
COMMENT ON COLUMN fact_ventas.importe IS 'Suma por línea de cantidad x precio de venta, calculada antes de agrupar.';
COMMENT ON COLUMN fact_ventas.coste_mayorista IS 'Suma por línea de cantidad x precio mayorista del día. Coste de lo vendido, no lo pagado al mayorista.';
COMMENT ON COLUMN fact_ventas.margen IS 'importe - coste_mayorista. Margen sobre lo vendido, no beneficio real (no incluye la merma).';
