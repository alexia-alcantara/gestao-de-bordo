CREATE TABLE jornada (
    id               BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    usuario_id       BIGINT       NOT NULL REFERENCES usuario (id),
    veiculo_id       BIGINT       NOT NULL REFERENCES veiculo (id),
    objetivo         VARCHAR(255) NOT NULL,
    termo_aceito_em  TIMESTAMPTZ  NOT NULL,
    status           VARCHAR(20)  NOT NULL DEFAULT 'ABERTA' CHECK (status IN ('ABERTA', 'FECHADA')),
    ocorrencia       TEXT,
    iniciada_em      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    encerrada_em     TIMESTAMPTZ
);

CREATE UNIQUE INDEX jornada_aberta_por_veiculo ON jornada (veiculo_id) WHERE status = 'ABERTA';
CREATE UNIQUE INDEX jornada_aberta_por_usuario ON jornada (usuario_id) WHERE status = 'ABERTA';
