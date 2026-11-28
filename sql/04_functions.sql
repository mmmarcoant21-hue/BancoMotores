-- Consulta reproduzível por data. O vencimento no próprio dia exige atenção.
CREATE FUNCTION fn_planejamento_manutencao(p_data date DEFAULT CURRENT_DATE)
RETURNS TABLE (plano_id integer, motor_id integer, codigo varchar, descricao text,
    proxima_data date, dias_atraso integer, situacao text)
LANGUAGE plpgsql STABLE AS $$
BEGIN
    IF p_data IS NULL THEN
        RAISE EXCEPTION 'Data de referencia obrigatoria';
    END IF;
    RETURN QUERY
    WITH agenda AS (
        SELECT p.id, p.motor_id, m.codigo, p.descricao,
            COALESCE(max(a.data_fim)::date + p.intervalo_dias, p.primeira_data) AS vencimento,
            EXISTS (SELECT 1 FROM manutencoes aberta
                WHERE aberta.plano_id=p.id AND aberta.data_inicio < p_data+1
                  AND (aberta.data_fim IS NULL OR aberta.data_fim >= p_data+1)) AS em_execucao
        FROM planos_manutencao p
        JOIN motores m ON m.id=p.motor_id
        LEFT JOIN manutencoes a ON a.plano_id=p.id AND a.data_fim < p_data+1
        WHERE p.ativo
        GROUP BY p.id, m.codigo
    )
    SELECT ag.id, ag.motor_id, ag.codigo, ag.descricao, ag.vencimento,
        greatest(p_data-ag.vencimento, 0),
        CASE WHEN ag.em_execucao THEN 'EM_EXECUCAO'
             WHEN ag.vencimento < p_data THEN 'ATRASADA'
             WHEN ag.vencimento = p_data THEN 'VENCE_HOJE'
             WHEN ag.vencimento <= p_data+7 THEN 'PROXIMOS_7_DIAS'
             ELSE 'EM_DIA' END
    FROM agenda ag;
END;
$$;

CREATE FUNCTION fn_calcular_gasto_motor(p_motor integer) RETURNS numeric
LANGUAGE sql STABLE AS $$
    SELECT COALESCE(sum(valor),0) FROM gastos_motores WHERE motor_id=p_motor;
$$;
CREATE FUNCTION fn_total_horas_motor(p_motor integer) RETURNS numeric
LANGUAGE sql STABLE AS $$
    SELECT COALESCE(sum(horas),0) FROM tempo_funcionamento WHERE motor_id=p_motor;
$$;
CREATE FUNCTION fn_total_falhas_motor(p_motor integer) RETURNS bigint
LANGUAGE sql STABLE AS $$
    SELECT count(*) FROM registro_falhas WHERE motor_id=p_motor;
$$;
-- Regra didática: alta = falha grave aberta na data ou >=3 falhas em 30 dias;
-- média = 1 ou 2 falhas no período; baixa = nenhuma. Não é diagnóstico técnico.
CREATE FUNCTION fn_avaliar_risco_motor(p_motor integer, p_data date DEFAULT CURRENT_DATE)
RETURNS text LANGUAGE plpgsql STABLE AS $$
DECLARE v_total bigint; v_grave boolean;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM motores WHERE id=p_motor) OR p_data IS NULL THEN
        RAISE EXCEPTION 'Motor inexistente ou data de referência nula';
    END IF;
    SELECT count(*) INTO v_total FROM registro_falhas
      WHERE motor_id=p_motor AND data_falha >= p_data-29 AND data_falha < p_data+1;
    SELECT EXISTS (SELECT 1 FROM registro_falhas WHERE motor_id=p_motor AND gravidade='ALTA'
      AND data_falha < p_data+1 AND (data_resolucao IS NULL OR data_resolucao >= p_data+1)) INTO v_grave;
    RETURN CASE WHEN v_grave OR v_total>=3 THEN 'ALTO' WHEN v_total>=1 THEN 'MEDIO' ELSE 'BAIXO' END;
END;
$$;

-- Rotina auxiliar utilizada pelos triggers; a manutenção aberta tem prioridade.
CREATE FUNCTION fn_sincronizar_status(p_motor integer) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
    UPDATE motores SET status = CASE
        WHEN EXISTS (SELECT 1 FROM manutencoes WHERE motor_id=p_motor AND data_fim IS NULL) THEN 'EM_MANUTENCAO'
        WHEN EXISTS (SELECT 1 FROM registro_falhas WHERE motor_id=p_motor AND data_resolucao IS NULL) THEN 'COM_FALHA'
        ELSE 'OPERACIONAL' END
    WHERE id=p_motor;
END;
$$;
