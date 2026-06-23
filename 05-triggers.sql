-- ============================================
-- SCRIPT DE TRIGGERS
-- Sistema de Gerenciamento de Rede de Coworkings
-- ============================================
-- ATENÇÃO: No DBeaver, execute CADA trigger INDIVIDUALMENTE
-- ============================================

USE coworking_db;

-- ============================================
-- TRIGGER 1: trg_validar_reserva_antes_insert
-- Valida regras de negócio antes de inserir uma reserva
-- ============================================

DELIMITER $$

DROP TRIGGER IF EXISTS trg_validar_reserva_antes_insert$$

CREATE TRIGGER trg_validar_reserva_antes_insert
BEFORE INSERT ON reservas
FOR EACH ROW
BEGIN
    DECLARE v_conflito INT;
    DECLARE v_assinatura_ativa INT;
    DECLARE v_espaco_disponivel INT;
    DECLARE v_msg VARCHAR(255);
    
    -- Verifica se o cliente tem assinatura ativa
    SELECT COUNT(*) INTO v_assinatura_ativa
    FROM assinaturas
    WHERE cliente_id = NEW.cliente_id AND status = 'Ativa';
    
    IF v_assinatura_ativa = 0 THEN
        SET v_msg = CONCAT('Cliente ID ', NEW.cliente_id, ' não possui assinatura ativa');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
    
    -- Verifica se o espaço está disponível
    SELECT COUNT(*) INTO v_espaco_disponivel
    FROM espacos
    WHERE espaco_id = NEW.espaco_id AND disponivel = TRUE;
    
    IF v_espaco_disponivel = 0 THEN
        SET v_msg = CONCAT('Espaço ID ', NEW.espaco_id, ' não está disponível');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
    
    -- Verifica conflitos de horário
    SELECT COUNT(*) INTO v_conflito
    FROM reservas
    WHERE espaco_id = NEW.espaco_id
        AND data_reserva = NEW.data_reserva
        AND status IN ('Confirmada', 'Pendente')
        AND (
            (NEW.hora_inicio >= hora_inicio AND NEW.hora_inicio < hora_fim) OR
            (NEW.hora_fim > hora_inicio AND NEW.hora_fim <= hora_fim) OR
            (NEW.hora_inicio <= hora_inicio AND NEW.hora_fim >= hora_fim)
        );
    
    IF v_conflito > 0 THEN
        SET v_msg = CONCAT('Conflito de horário para o espaço ID ', NEW.espaco_id, ' na data ', NEW.data_reserva);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
    
    -- Valida que a reserva é para data futura ou atual
    IF NEW.data_reserva < CURRENT_DATE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Não é possível fazer reserva para data passada';
    END IF;
    
    -- Valida que não ultrapassa 60 dias de antecedência
    IF DATEDIFF(NEW.data_reserva, CURRENT_DATE) > 60 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Reservas podem ser feitas com até 60 dias de antecedência';
    END IF;
END$$

DELIMITER ;

-- ============================================
-- TRIGGER 2: trg_atualizar_status_fatura
-- Atualiza automaticamente o status da fatura
-- ============================================

DELIMITER $$

DROP TRIGGER IF EXISTS trg_atualizar_status_fatura$$

CREATE TRIGGER trg_atualizar_status_fatura
BEFORE UPDATE ON faturas
FOR EACH ROW
BEGIN
    -- Se a fatura está pendente e passou da data de vencimento, marca como vencida
    IF OLD.status = 'Pendente' AND NEW.status = 'Pendente' AND OLD.data_vencimento < CURRENT_DATE THEN
        SET NEW.status = 'Vencida';
        SET NEW.valor_juros = calcular_juros_atraso(
            OLD.valor_assinatura + OLD.valor_servicos - OLD.valor_descontos,
            OLD.data_vencimento,
            CURRENT_DATE
        );
        SET NEW.valor_total = NEW.valor_assinatura + NEW.valor_servicos - NEW.valor_descontos + NEW.valor_juros;
    END IF;
    
    -- Se houve pagamento, registra a data
    IF OLD.status IN ('Pendente', 'Vencida') AND NEW.status = 'Paga' THEN
        IF NEW.data_pagamento IS NULL THEN
            SET NEW.data_pagamento = CURRENT_DATE;
        END IF;
    END IF;
END$$

DELIMITER ;

-- ============================================
-- TRIGGER 3: trg_suspender_assinatura_inadimplente
-- Suspende automaticamente assinatura após 15 dias
-- ============================================

DELIMITER $$

DROP TRIGGER IF EXISTS trg_suspender_assinatura_inadimplente$$

CREATE TRIGGER trg_suspender_assinatura_inadimplente
AFTER UPDATE ON faturas
FOR EACH ROW
BEGIN
    DECLARE v_dias_atraso INT;
    DECLARE v_assinatura_id INT;
    
    IF NEW.status = 'Vencida' AND OLD.status != 'Vencida' THEN
        SET v_dias_atraso = DATEDIFF(CURRENT_DATE, NEW.data_vencimento);
        SET v_assinatura_id = NEW.assinatura_id;
        
        IF v_dias_atraso >= 15 THEN
            UPDATE assinaturas
            SET status = 'Suspensa',
                observacoes = CONCAT(COALESCE(observacoes, ''), 
                                    ' [Suspensa automaticamente por inadimplência em ', CURRENT_DATE, ']')
            WHERE assinatura_id = v_assinatura_id AND status = 'Ativa';
        END IF;
    END IF;
END$$

DELIMITER ;

-- ============================================
-- TRIGGER 4A: trg_registrar_auditoria_cliente_update
-- Registra UPDATE em clientes
-- ============================================

DELIMITER $$

DROP TRIGGER IF EXISTS trg_registrar_auditoria_cliente_update$$

CREATE TRIGGER trg_registrar_auditoria_cliente_update
AFTER UPDATE ON clientes
FOR EACH ROW
BEGIN
    INSERT INTO auditoria (tabela, operacao, registro_id, usuario, dados_antigos, dados_novos)
    VALUES (
        'clientes',
        'UPDATE',
        NEW.cliente_id,
        USER(),
        JSON_OBJECT('nome_completo', OLD.nome_completo, 'email', OLD.email, 'telefone', OLD.telefone, 'endereco', OLD.endereco, 'ativo', OLD.ativo),
        JSON_OBJECT('nome_completo', NEW.nome_completo, 'email', NEW.email, 'telefone', NEW.telefone, 'endereco', NEW.endereco, 'ativo', NEW.ativo)
    );
END$$

DELIMITER ;

-- ============================================
-- TRIGGER 4B: trg_registrar_auditoria_cliente_delete
-- Registra DELETE em clientes
-- ============================================

DELIMITER $$

DROP TRIGGER IF EXISTS trg_registrar_auditoria_cliente_delete$$

CREATE TRIGGER trg_registrar_auditoria_cliente_delete
AFTER DELETE ON clientes
FOR EACH ROW
BEGIN
    INSERT INTO auditoria (tabela, operacao, registro_id, usuario, dados_antigos)
    VALUES (
        'clientes',
        'DELETE',
        OLD.cliente_id,
        USER(),
        JSON_OBJECT('nome_completo', OLD.nome_completo, 'cpf_cnpj', OLD.cpf_cnpj, 'email', OLD.email, 'telefone', OLD.telefone)
    );
END$$

DELIMITER ;

-- ============================================
-- TRIGGER 5: trg_atualizar_fatura_ao_pagar
-- Atualiza fatura quando pagamento é registrado
-- ============================================

DELIMITER $$

DROP TRIGGER IF EXISTS trg_atualizar_fatura_ao_pagar$$

CREATE TRIGGER trg_atualizar_fatura_ao_pagar
AFTER INSERT ON pagamentos
FOR EACH ROW
BEGIN
    DECLARE v_valor_total_fatura DECIMAL(10, 2);
    DECLARE v_valor_ja_pago DECIMAL(10, 2);
    
    SELECT valor_total INTO v_valor_total_fatura
    FROM faturas WHERE fatura_id = NEW.fatura_id;
    
    SELECT COALESCE(SUM(valor_pago), 0) INTO v_valor_ja_pago
    FROM pagamentos WHERE fatura_id = NEW.fatura_id;
    
    IF v_valor_ja_pago >= v_valor_total_fatura THEN
        UPDATE faturas
        SET status = 'Paga', data_pagamento = NEW.data_pagamento, forma_pagamento = NEW.forma_pagamento
        WHERE fatura_id = NEW.fatura_id;
        
        UPDATE assinaturas a
        INNER JOIN faturas f ON a.assinatura_id = f.assinatura_id
        SET a.status = 'Ativa',
            a.observacoes = CONCAT(COALESCE(a.observacoes, ''), ' [Reativada após pagamento em ', CURRENT_DATE, ']')
        WHERE f.fatura_id = NEW.fatura_id AND a.status = 'Suspensa';
    END IF;
END$$

DELIMITER ;