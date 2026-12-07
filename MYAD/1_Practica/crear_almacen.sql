DROP TABLE IF EXISTS hechos_participaciones;
DROP TABLE IF EXISTS dim_variables_participacion;
DROP TABLE IF EXISTS dim_variables_judoka;
DROP TABLE IF EXISTS dim_fecha;
DROP TABLE IF EXISTS dim_judoka;
DROP TABLE IF EXISTS dim_campeonato;

CREATE TABLE dim_campeonato (
    campeonato_id   SERIAL       PRIMARY KEY,
    nombre          VARCHAR(120) NOT NULL,
    rango           VARCHAR(50)  NOT NULL,
    categoria_edad  VARCHAR(20)  NOT NULL,
    ciudad          VARCHAR(80)  NOT NULL,
    pais            VARCHAR(80)  NOT NULL,
    continente      VARCHAR(30)  NOT NULL,
    edicion         SMALLINT     NOT NULL,
    CONSTRAINT chk_campeonato_edad
        CHECK (categoria_edad IN ('cadete', 'junior', 'senior'))
);

CREATE TABLE dim_judoka (
    judoka_id       SERIAL       PRIMARY KEY,
    nombre          VARCHAR(80)  NOT NULL,
    apellido1       VARCHAR(80)  NOT NULL,
    apellido2       VARCHAR(80),
    genero          CHAR(1)      NOT NULL,
    anio_nacimiento SMALLINT     NOT NULL,
    mes_nacimiento  SMALLINT     NOT NULL,
    dia_nacimiento  SMALLINT     NOT NULL,
    federacion      VARCHAR(80)  NOT NULL,
    ciudad          VARCHAR(80),
    pais            VARCHAR(80)  NOT NULL,
    continente      VARCHAR(30)  NOT NULL,
    bandera         VARCHAR(255),
    foto            VARCHAR(255),
    region_compite  VARCHAR(30),
    CONSTRAINT chk_judoka_genero CHECK (genero IN ('M', 'F')),
    CONSTRAINT chk_judoka_mes    CHECK (mes_nacimiento BETWEEN 1 AND 12),
    CONSTRAINT chk_judoka_dia    CHECK (dia_nacimiento BETWEEN 1 AND 31)
);

CREATE TABLE dim_fecha (
    fecha_id        INTEGER      PRIMARY KEY,
    fecha           DATE         NOT NULL UNIQUE,
    dia             SMALLINT     NOT NULL,
    dia_semana      VARCHAR(15)  NOT NULL,
    mes             SMALLINT     NOT NULL,
    nombre_mes      VARCHAR(15)  NOT NULL,
    trimestre       SMALLINT     NOT NULL,
    anio            SMALLINT     NOT NULL,
    anio_olimpico   BOOLEAN      NOT NULL DEFAULT FALSE,
    CONSTRAINT chk_fecha_mes       CHECK (mes BETWEEN 1 AND 12),
    CONSTRAINT chk_fecha_trimestre CHECK (trimestre BETWEEN 1 AND 4)
);

CREATE TABLE dim_variables_judoka (
    variables_judoka_id     SERIAL      PRIMARY KEY,
    categoria_edad          VARCHAR(20) NOT NULL,
    categoria_peso          VARCHAR(20) NOT NULL,
    grupo_peso              VARCHAR(20) NOT NULL,
    cinturon                VARCHAR(20) NOT NULL,
    fecha_inicio_cinturon   DATE,
    fecha_fin_cinturon      DATE,
    CONSTRAINT chk_var_judoka_edad
        CHECK (categoria_edad IN ('cadete', 'junior', 'senior')),
    CONSTRAINT chk_var_judoka_fechas
        CHECK (fecha_fin_cinturon IS NULL
               OR fecha_fin_cinturon >= fecha_inicio_cinturon)
);

CREATE TABLE dim_variables_participacion (
    variables_participacion_id  SERIAL   PRIMARY KEY,
    posicion_obtenida           SMALLINT NOT NULL,
    es_oro                      BOOLEAN  NOT NULL DEFAULT FALSE,
    es_plata                    BOOLEAN  NOT NULL DEFAULT FALSE,
    es_bronce                   BOOLEAN  NOT NULL DEFAULT FALSE,
    fuera_categoria             BOOLEAN  NOT NULL DEFAULT FALSE,
    CONSTRAINT chk_posicion CHECK (posicion_obtenida >= 1),
    CONSTRAINT chk_una_medalla
        CHECK (CAST(es_oro AS INTEGER)
             + CAST(es_plata AS INTEGER)
             + CAST(es_bronce AS INTEGER) <= 1)
);

CREATE TABLE hechos_participaciones (
    campeonato_id               INTEGER  NOT NULL,
    judoka_id                   INTEGER  NOT NULL,
    fecha_id                    INTEGER  NOT NULL,
    variables_judoka_id         INTEGER  NOT NULL,
    variables_participacion_id  INTEGER  NOT NULL,
    puntos                      INTEGER  NOT NULL DEFAULT 0,
    combates_disputados         SMALLINT NOT NULL DEFAULT 0,
    combates_ganados            SMALLINT NOT NULL DEFAULT 0,
    combates_perdidos           SMALLINT NOT NULL DEFAULT 0,

    CONSTRAINT pk_participaciones
        PRIMARY KEY (campeonato_id, judoka_id),

    CONSTRAINT fk_part_campeonato FOREIGN KEY (campeonato_id)
        REFERENCES dim_campeonato (campeonato_id),
    CONSTRAINT fk_part_judoka FOREIGN KEY (judoka_id)
        REFERENCES dim_judoka (judoka_id),
    CONSTRAINT fk_part_fecha FOREIGN KEY (fecha_id)
        REFERENCES dim_fecha (fecha_id),
    CONSTRAINT fk_part_var_judoka FOREIGN KEY (variables_judoka_id)
        REFERENCES dim_variables_judoka (variables_judoka_id),
    CONSTRAINT fk_part_var_participacion FOREIGN KEY (variables_participacion_id)
        REFERENCES dim_variables_participacion (variables_participacion_id),

    CONSTRAINT chk_puntos  CHECK (puntos >= 0),
    CONSTRAINT chk_combates
        CHECK (combates_ganados + combates_perdidos = combates_disputados)
);

CREATE INDEX idx_part_campeonato        ON hechos_participaciones (campeonato_id);
CREATE INDEX idx_part_judoka            ON hechos_participaciones (judoka_id);
CREATE INDEX idx_part_fecha             ON hechos_participaciones (fecha_id);
CREATE INDEX idx_part_var_judoka        ON hechos_participaciones (variables_judoka_id);
CREATE INDEX idx_part_var_participacion ON hechos_participaciones (variables_participacion_id);
