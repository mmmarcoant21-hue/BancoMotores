CREATE TABLE funcionarios (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome varchar(120) NOT NULL,
    matricula varchar(30) NOT NULL UNIQUE,
    cargo varchar(80) NOT NULL,
    ativo boolean NOT NULL DEFAULT true
);

CREATE TABLE motores (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    codigo varchar(30) NOT NULL UNIQUE,
    modelo varchar(100) NOT NULL,
    setor varchar(80) NOT NULL,
    potencia_kw numeric(10,2) NOT NULL CHECK (potencia_kw > 0),
    data_instalacao date NOT NULL,
    status varchar(20) NOT NULL DEFAULT 'OPERACIONAL'
        CHECK (status IN ('OPERACIONAL','EM_MANUTENCAO','COM_FALHA'))
);
-- Sem FK para preservar o cadastro original mesmo se o registro for excluído.
CREATE TABLE log_cadastro_funcionarios (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    funcionario_id integer NOT NULL,
    data_cadastro timestamptz NOT NULL DEFAULT clock_timestamp(),
    usuario_banco text NOT NULL DEFAULT session_user,
    dados_cadastro jsonb NOT NULL
);
CREATE TABLE log_cadastro_motores (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    motor_id integer NOT NULL,
    data_cadastro timestamptz NOT NULL DEFAULT clock_timestamp(),
    usuario_banco text NOT NULL DEFAULT session_user,
    dados_cadastro jsonb NOT NULL
);
CREATE INDEX idx_log_cadastro_funcionarios ON log_cadastro_funcionarios(funcionario_id, data_cadastro);
CREATE INDEX idx_log_cadastro_motores ON log_cadastro_motores(motor_id, data_cadastro);

CREATE TABLE tipos_manutencao (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome varchar(40) NOT NULL UNIQUE,
    descricao text NOT NULL
);
-- Apenas conclusões vinculadas renovam o vencimento inicial do plano.
CREATE TABLE planos_manutencao (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    motor_id integer NOT NULL REFERENCES motores(id),
    tipo_id integer NOT NULL REFERENCES tipos_manutencao(id),
    descricao text NOT NULL CHECK (btrim(descricao) <> ''),
    primeira_data date NOT NULL,
    intervalo_dias integer NOT NULL CHECK (intervalo_dias > 0),
    ativo boolean NOT NULL DEFAULT true,
    UNIQUE (id, motor_id, tipo_id)
);
CREATE TABLE manutencoes (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    motor_id integer NOT NULL REFERENCES motores(id),
    funcionario_id integer NOT NULL REFERENCES funcionarios(id),
    tipo_id integer NOT NULL REFERENCES tipos_manutencao(id),
    data_inicio timestamp NOT NULL,
    plano_id integer,
    data_fim timestamp,
    descricao text NOT NULL,
    custo numeric(12,2) NOT NULL DEFAULT 0 CHECK (custo >= 0),
    CHECK (data_fim IS NULL OR data_fim >= data_inicio),
    UNIQUE (id, motor_id),
    FOREIGN KEY (plano_id, motor_id, tipo_id)
        REFERENCES planos_manutencao(id, motor_id, tipo_id)
);
CREATE TABLE partidas_semanais (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    motor_id integer NOT NULL REFERENCES motores(id),
    semana_inicio date NOT NULL CHECK (EXTRACT(ISODOW FROM semana_inicio) = 1),
    quantidade integer NOT NULL CHECK (quantidade >= 0),
    UNIQUE (motor_id, semana_inicio)
);
CREATE TABLE tempo_funcionamento (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    motor_id integer NOT NULL REFERENCES motores(id),
    semana_inicio date NOT NULL CHECK (EXTRACT(ISODOW FROM semana_inicio) = 1),
    horas numeric(6,2) NOT NULL CHECK (horas BETWEEN 0 AND 168),
    UNIQUE (motor_id, semana_inicio)
);
CREATE TABLE registro_falhas (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    motor_id integer NOT NULL REFERENCES motores(id),
    data_falha timestamp NOT NULL,
    descricao text NOT NULL,
    gravidade varchar(10) NOT NULL CHECK (gravidade IN ('BAIXA','MEDIA','ALTA')),
    data_resolucao timestamp,
    CHECK (data_resolucao IS NULL OR data_resolucao >= data_falha)
);
CREATE TABLE gastos_motores (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    motor_id integer NOT NULL REFERENCES motores(id),
    manutencao_id integer UNIQUE,
    data_gasto date NOT NULL,
    categoria varchar(30) NOT NULL CHECK (categoria IN ('MANUTENCAO','ENERGIA','PECAS','OUTROS')),
    descricao text NOT NULL,
    valor numeric(12,2) NOT NULL CHECK (valor >= 0),
    FOREIGN KEY (manutencao_id, motor_id) REFERENCES manutencoes(id, motor_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CHECK ((categoria = 'MANUTENCAO') = (manutencao_id IS NOT NULL))
);
CREATE INDEX idx_manutencoes_motor_data ON manutencoes(motor_id, data_inicio);
CREATE UNIQUE INDEX uq_manutencao_aberta_plano ON manutencoes(plano_id)
    WHERE plano_id IS NOT NULL AND data_fim IS NULL;
CREATE INDEX idx_manutencoes_plano ON manutencoes(plano_id, data_fim);
CREATE INDEX idx_planos_motor_tipo ON planos_manutencao(motor_id, tipo_id);
CREATE INDEX idx_manutencoes_funcionario ON manutencoes(funcionario_id);
CREATE INDEX idx_manutencoes_tipo ON manutencoes(tipo_id);
CREATE INDEX idx_falhas_motor_data ON registro_falhas(motor_id, data_falha);
CREATE INDEX idx_gastos_motor_data ON gastos_motores(motor_id, data_gasto);
