-- Cada inclusão registra os dados originais na mesma transação do cadastro.
CREATE FUNCTION fn_trg_log_cadastro_funcionario() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO log_cadastro_funcionarios(funcionario_id, dados_cadastro)
    VALUES (NEW.id, to_jsonb(NEW));
    RETURN NEW;
END;
$$;
CREATE TRIGGER trg_log_cadastro_funcionario AFTER INSERT ON funcionarios
FOR EACH ROW EXECUTE FUNCTION fn_trg_log_cadastro_funcionario();

CREATE FUNCTION fn_trg_log_cadastro_motor() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO log_cadastro_motores(motor_id, dados_cadastro)
    VALUES (NEW.id, to_jsonb(NEW));
    RETURN NEW;
END;
$$;
CREATE TRIGGER trg_log_cadastro_motor AFTER INSERT ON motores
FOR EACH ROW EXECUTE FUNCTION fn_trg_log_cadastro_motor();

CREATE FUNCTION fn_trg_atualizar_status() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN
        PERFORM fn_sincronizar_status(OLD.motor_id);
        RETURN OLD;
    END IF;
    IF TG_OP = 'UPDATE' THEN
        IF OLD.motor_id IS DISTINCT FROM NEW.motor_id THEN
            PERFORM fn_sincronizar_status(OLD.motor_id);
        END IF;
    END IF;
    PERFORM fn_sincronizar_status(NEW.motor_id);
    RETURN NEW;
END;
$$;
CREATE TRIGGER trg_atualizar_status_motor AFTER INSERT OR UPDATE OR DELETE ON registro_falhas
FOR EACH ROW EXECUTE FUNCTION fn_trg_atualizar_status();
CREATE TRIGGER trg_status_manutencao AFTER INSERT OR UPDATE OR DELETE ON manutencoes
FOR EACH ROW EXECUTE FUNCTION fn_trg_atualizar_status();

-- Um lançamento por manutenção concluída, atualizado sem duplicar custos.
CREATE FUNCTION fn_trg_registrar_gasto() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.data_fim IS NULL THEN
        DELETE FROM gastos_motores WHERE manutencao_id=NEW.id;
    ELSE
        INSERT INTO gastos_motores(motor_id,manutencao_id,data_gasto,categoria,descricao,valor)
        VALUES (NEW.motor_id,NEW.id,NEW.data_fim::date,'MANUTENCAO',NEW.descricao,NEW.custo)
        ON CONFLICT (manutencao_id) DO UPDATE SET
            motor_id=EXCLUDED.motor_id,data_gasto=EXCLUDED.data_gasto,
            descricao=EXCLUDED.descricao,valor=EXCLUDED.valor,categoria=EXCLUDED.categoria;
    END IF;
    RETURN NEW;
END;
$$;
CREATE TRIGGER trg_registrar_gasto_manutencao AFTER INSERT OR UPDATE ON manutencoes
FOR EACH ROW EXECUTE FUNCTION fn_trg_registrar_gasto();

-- Validação com mensagem de domínio; CHECK permanece como proteção declarativa.
CREATE FUNCTION fn_trg_validar_tempo() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.horas < 0 OR NEW.horas > 168 THEN
        RAISE EXCEPTION 'Horas semanais devem estar entre 0 e 168' USING ERRCODE='23514';
    END IF;
    RETURN NEW;
END;
$$;
CREATE TRIGGER trg_validar_tempo_funcionamento BEFORE INSERT OR UPDATE ON tempo_funcionamento
FOR EACH ROW EXECUTE FUNCTION fn_trg_validar_tempo();
CREATE FUNCTION fn_trg_validar_partidas() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.quantidade < 0 THEN
        RAISE EXCEPTION 'Quantidade de partidas nao pode ser negativa' USING ERRCODE='23514';
    END IF;
    RETURN NEW;
END;
$$;
CREATE TRIGGER trg_validar_partidas BEFORE INSERT OR UPDATE ON partidas_semanais
FOR EACH ROW EXECUTE FUNCTION fn_trg_validar_partidas();
