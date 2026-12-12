CREATE TABLE registro (
    id             BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    jornada_id     BIGINT       NOT NULL REFERENCES jornada (id),
    tipo           VARCHAR(20)  NOT NULL CHECK (tipo IN ('RETIRADA', 'CHEGADA_CASA', 'SAIDA_CASA', 'CHEGADA_EMPRESA', 'DEVOLUCAO')),
    km             INTEGER      NOT NULL CHECK (km >= 0),
    latitude       NUMERIC(9, 6),
    longitude      NUMERIC(9, 6),
    registrado_em  TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX registro_por_jornada ON registro (jornada_id);
