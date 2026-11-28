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
