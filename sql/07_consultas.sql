-- Agenda com data fixa: atrasada, em dia, próximos 7 dias e vence hoje.
SELECT * FROM fn_planejamento_manutencao(DATE '2026-11-22') ORDER BY proxima_data,codigo;
-- Ausência de medição não equivale a zero horas.
SELECT * FROM vw_medicoes_pendentes ORDER BY semana_inicio DESC,codigo LIMIT 40;

-- 1. Situação atual.
SELECT * FROM vw_status_motores ORDER BY codigo;
-- 2. Histórico das manutenções.
SELECT * FROM vw_historico_manutencoes ORDER BY data_inicio DESC;
-- 3. Ranking de falhas.
SELECT * FROM vw_motores_com_mais_falhas ORDER BY total_falhas DESC,codigo;
-- 4. Ranking de despesas.
SELECT * FROM vw_gastos_por_motor ORDER BY gasto_total DESC,codigo;
-- 5. Indicadores de utilização.
SELECT * FROM vw_indicadores_operacionais ORDER BY total_horas DESC,codigo;
-- 6. Priorização de revisão segundo regra didática, com data fixa do exemplo.
SELECT codigo,fn_avaliar_risco_motor(id,DATE '2026-11-22') AS risco
FROM motores ORDER BY CASE fn_avaliar_risco_motor(id,DATE '2026-11-22') WHEN 'ALTO' THEN 1 WHEN 'MEDIO' THEN 2 ELSE 3 END,codigo;
-- 7. Funcionários com mais manutenções concluídas.
SELECT f.nome,count(a.id) AS concluidas FROM funcionarios f LEFT JOIN manutencoes a
ON a.funcionario_id=f.id AND a.data_fim IS NOT NULL GROUP BY f.id,f.nome ORDER BY concluidas DESC,f.nome;
-- 8. Despesas por mês.
SELECT date_trunc('month',data_gasto)::date AS mes,sum(valor) AS total
FROM gastos_motores GROUP BY 1 ORDER BY 1;
-- 9. Partidas, horas e falhas da mesma semana. Ausência de medição permanece NULL.
WITH falhas AS (SELECT motor_id,date_trunc('week',data_falha)::date AS semana_inicio,count(*) AS total
FROM registro_falhas GROUP BY 1,2), semanas AS (
SELECT motor_id,semana_inicio FROM partidas_semanais UNION
SELECT motor_id,semana_inicio FROM tempo_funcionamento UNION
SELECT motor_id,semana_inicio FROM falhas)
SELECT m.codigo,s.semana_inicio,p.quantidade,h.horas,COALESCE(f.total,0) AS falhas
FROM semanas s JOIN motores m ON m.id=s.motor_id
LEFT JOIN partidas_semanais p USING(motor_id,semana_inicio)
LEFT JOIN tempo_funcionamento h USING(motor_id,semana_inicio)
LEFT JOIN falhas f USING(motor_id,semana_inicio)
ORDER BY m.codigo,s.semana_inicio;
-- 10. Custo por tipo de manutenção concluída.
SELECT t.nome,count(a.id) AS quantidade,COALESCE(sum(a.custo),0) AS custo_total
FROM tipos_manutencao t LEFT JOIN manutencoes a ON a.tipo_id=t.id AND a.data_fim IS NOT NULL
GROUP BY t.id,t.nome ORDER BY custo_total DESC;
-- 11. Uso das funções.
SELECT codigo,fn_calcular_gasto_motor(id) AS gastos,fn_total_horas_motor(id) AS horas,
fn_total_falhas_motor(id) AS falhas FROM motores ORDER BY codigo;
-- 12. Motores sem revisão preventiva concluída nos últimos 30 dias do exemplo.
SELECT m.codigo,m.setor FROM motores m WHERE NOT EXISTS (
SELECT 1 FROM manutencoes a JOIN tipos_manutencao t ON t.id=a.tipo_id
WHERE a.motor_id=m.id AND t.nome='Preventiva' AND a.data_fim >= DATE '2026-10-24'
AND a.data_fim < DATE '2026-11-23') ORDER BY m.codigo;

-- 13. Logs dos cadastros de funcionários, incluindo dados originais.
SELECT * FROM log_cadastro_funcionarios ORDER BY data_cadastro DESC,id DESC;
-- 14. Logs dos cadastros de motores, incluindo dados originais.
SELECT * FROM log_cadastro_motores ORDER BY data_cadastro DESC,id DESC;
