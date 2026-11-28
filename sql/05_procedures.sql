-- Obtém motor e tipo do plano para evitar vinculações incompatíveis.
CREATE PROCEDURE sp_iniciar_manutencao_planejada(p_plano integer, p_funcionario integer,
    p_inicio timestamp)
LANGUAGE plpgsql AS $$
DECLARE v_plano planos_manutencao%ROWTYPE;
BEGIN
    SELECT * INTO v_plano FROM planos_manutencao WHERE id=p_plano FOR UPDATE;
    IF NOT FOUND OR NOT v_plano.ativo THEN
        RAISE EXCEPTION 'Plano inexistente ou inativo';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM funcionarios WHERE id=p_funcionario AND ativo) THEN
        RAISE EXCEPTION 'Funcionario inexistente ou inativo';
    END IF;
    IF EXISTS (SELECT 1 FROM manutencoes WHERE plano_id=p_plano AND data_fim IS NULL) THEN
        RAISE EXCEPTION 'Plano ja possui manutencao em andamento';
    END IF;
    INSERT INTO manutencoes(motor_id, funcionario_id, tipo_id, plano_id, data_inicio, descricao)
    VALUES (v_plano.motor_id,p_funcionario,v_plano.tipo_id,v_plano.id,p_inicio,v_plano.descricao);
END;
$$;

CREATE PROCEDURE sp_registrar_manutencao(p_motor integer, p_funcionario integer, p_tipo integer,
    p_inicio timestamp, p_descricao text)
LANGUAGE plpgsql AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM funcionarios WHERE id=p_funcionario AND ativo) THEN
        RAISE EXCEPTION 'Funcionario inexistente ou inativo';
    END IF;
    INSERT INTO manutencoes(motor_id, funcionario_id, tipo_id, data_inicio, descricao)
    VALUES (p_motor,p_funcionario,p_tipo,p_inicio,p_descricao);
END;
$$;
CREATE PROCEDURE sp_registrar_falha(p_motor integer, p_data timestamp, p_descricao text, p_gravidade varchar)
LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO registro_falhas(motor_id,data_falha,descricao,gravidade)
    VALUES(p_motor,p_data,p_descricao,upper(p_gravidade));
END;
$$;
CREATE PROCEDURE sp_finalizar_manutencao(p_manutencao integer, p_fim timestamp, p_custo numeric)
LANGUAGE plpgsql AS $$
BEGIN
    IF p_fim IS NULL THEN RAISE EXCEPTION 'Data de fim obrigatoria'; END IF;
    UPDATE manutencoes SET data_fim=p_fim,custo=p_custo
    WHERE id=p_manutencao AND data_fim IS NULL;
    IF NOT FOUND THEN RAISE EXCEPTION 'Manutencao inexistente ou ja concluida'; END IF;
END;
$$;
CREATE PROCEDURE sp_resolver_falha(p_falha integer, p_resolucao timestamp)
LANGUAGE plpgsql AS $$
BEGIN
    IF p_resolucao IS NULL THEN RAISE EXCEPTION 'Data de resolucao obrigatoria'; END IF;
    UPDATE registro_falhas SET data_resolucao=p_resolucao
    WHERE id=p_falha AND data_resolucao IS NULL;
    IF NOT FOUND THEN RAISE EXCEPTION 'Falha inexistente ou ja resolvida'; END IF;
END;
$$;


CREATE OR REPLACE PROCEDURE sp_exemplo_cadastrar_funcionario(
    p_nome VARCHAR,
    p_matricula VARCHAR,
    p_cargo VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO funcionarios (nome, matricula, cargo)
    VALUES (p_nome, p_matricula, p_cargo);
END;
$$;
