CREATE VIEW vw_planejamento_manutencao AS
SELECT * FROM fn_planejamento_manutencao(CURRENT_DATE);

-- Inclui semanas encerradas mesmo quando faltam ambas as medições.
CREATE VIEW vw_medicoes_pendentes AS
SELECT m.id AS motor_id, m.codigo, s.semana::date AS semana_inicio,
       p.id IS NULL AS faltam_partidas, h.id IS NULL AS faltam_horas
FROM motores m
CROSS JOIN LATERAL generate_series(
    date_trunc('week', m.data_instalacao::timestamp),
    date_trunc('week', CURRENT_DATE::timestamp) - interval '1 week', interval '1 week'
) AS s(semana)
LEFT JOIN partidas_semanais p ON p.motor_id=m.id AND p.semana_inicio=s.semana::date
LEFT JOIN tempo_funcionamento h ON h.motor_id=m.id AND h.semana_inicio=s.semana::date
WHERE p.id IS NULL OR h.id IS NULL;

CREATE VIEW vw_status_motores AS
SELECT m.id, m.codigo, m.modelo, m.setor, m.status,
       (SELECT count(*) FROM registro_falhas f WHERE f.motor_id=m.id AND f.data_resolucao IS NULL) AS falhas_abertas,
       (SELECT count(*) FROM manutencoes a WHERE a.motor_id=m.id AND a.data_fim IS NULL) AS manutencoes_abertas
FROM motores m;

CREATE VIEW vw_historico_manutencoes AS
SELECT a.id, m.codigo, f.nome AS funcionario, t.nome AS tipo,
       a.data_inicio, a.data_fim, a.descricao, a.custo,
       CASE WHEN a.data_fim IS NULL THEN 'ABERTA' ELSE 'CONCLUIDA' END AS situacao
FROM manutencoes a JOIN motores m ON m.id=a.motor_id
JOIN funcionarios f ON f.id=a.funcionario_id JOIN tipos_manutencao t ON t.id=a.tipo_id;

CREATE VIEW vw_motores_com_mais_falhas AS
SELECT m.id, m.codigo, m.setor, count(f.id) AS total_falhas,
       count(f.id) FILTER (WHERE f.gravidade='ALTA') AS falhas_graves
FROM motores m LEFT JOIN registro_falhas f ON f.motor_id=m.id
GROUP BY m.id, m.codigo, m.setor;

CREATE VIEW vw_gastos_por_motor AS
SELECT m.id, m.codigo, COALESCE(sum(g.valor),0) AS gasto_total,
       COALESCE(sum(g.valor) FILTER (WHERE g.categoria='MANUTENCAO'),0) AS gasto_manutencao
FROM motores m LEFT JOIN gastos_motores g ON g.motor_id=m.id
GROUP BY m.id, m.codigo;

-- Pré-agregação evita multiplicar linhas ao combinar fatos de granularidades diferentes.
CREATE VIEW vw_indicadores_operacionais AS
WITH p AS (SELECT motor_id, sum(quantidade) AS partidas FROM partidas_semanais GROUP BY motor_id),
     h AS (SELECT motor_id, sum(horas) AS horas FROM tempo_funcionamento GROUP BY motor_id),
     f AS (SELECT motor_id, count(*) AS falhas FROM registro_falhas GROUP BY motor_id)
SELECT m.id, m.codigo, COALESCE(p.partidas,0) AS total_partidas,
       COALESCE(h.horas,0) AS total_horas, COALESCE(f.falhas,0) AS total_falhas
FROM motores m LEFT JOIN p ON p.motor_id=m.id LEFT JOIN h ON h.motor_id=m.id LEFT JOIN f ON f.motor_id=m.id;

CREATE OR REPLACE VIEW vw_total_falhas AS
SELECT
    m.codigo,
    m.modelo,
    COUNT(f.id) AS total_falhas
FROM motores m
LEFT JOIN registro_falhas f
    ON m.id = f.motor_id
GROUP BY m.codigo, m.modelo;
