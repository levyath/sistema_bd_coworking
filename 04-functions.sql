-- ============================================
-- SCRIPT DE FUNCTIONS
-- Sistema de Gerenciamento de Rede de Coworkings
-- ============================================
-- ATENÇÃO: No DBeaver, execute CADA function INDIVIDUALMENTE
-- Selecione desde o DELIMITER até o final de cada function
-- ============================================

USE coworking_db;

-- ============================================
-- FUNCTION 1: calcular_total_fatura
-- ============================================

DELIMITER $$

DROP FUNCTION IF EXISTS calcular_total_fatura$$

CREATE FUNCTION calcular_total_fatura(p_fatura_id INT)
RETURNS DECIMAL(10, 2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_valor_assinatura DECIMAL(10, 2);
    DECLARE v_valor_servicos DECIMAL(10, 2);
    DECLARE v_valor_descontos DECIMAL(10, 2);
    DECLARE v_valor_juros DECIMAL(10, 2);
    DECLARE v_total DECIMAL(10, 2);
    
    SELECT valor_assinatura, valor_servicos, valor_descontos, valor_juros
    INTO v_valor_assinatura, v_valor_servicos, v_valor_descontos, v_valor_juros
    FROM faturas
    WHERE fatura_id = p_fatura_id;
    
    SET v_total = v_valor_assinatura + v_valor_servicos - v_valor_descontos + v_valor_juros;
    
    RETURN v_total;
END$$

DELIMITER ;

-- ============================================
-- FUNCTION 2: verificar_disponibilidade_espaco
-- ============================================

DELIMITER $$

DROP FUNCTION IF EXISTS verificar_disponibilidade_espaco$$

CREATE FUNCTION verificar_disponibilidade_espaco(
    p_espaco_id INT,
    p_data_reserva DATE,
    p_hora_inicio TIME,
    p_hora_fim TIME
)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_conflitos INT;
    DECLARE v_disponivel INT;
    
    SELECT COUNT(*) INTO v_conflitos
    FROM reservas
    WHERE espaco_id = p_espaco_id
        AND data_reserva = p_data_reserva
        AND status IN ('Confirmada', 'Pendente')
        AND (
            (p_hora_inicio >= hora_inicio AND p_hora_inicio < hora_fim) OR
            (p_hora_fim > hora_inicio AND p_hora_fim <= hora_fim) OR
            (p_hora_inicio <= hora_inicio AND p_hora_fim >= hora_fim)
        );
    
    IF v_conflitos > 0 THEN
        SET v_disponivel = 0;
    ELSE
        SET v_disponivel = 1;
    END IF;
    
    RETURN v_disponivel;
END$$

DELIMITER ;

-- ============================================
-- FUNCTION 3: calcular_horas_utilizadas
-- ============================================

DELIMITER $$

DROP FUNCTION IF EXISTS calcular_horas_utilizadas$$

CREATE FUNCTION calcular_horas_utilizadas(
    p_cliente_id INT,
    p_mes INT,
    p_ano INT
)
RETURNS DECIMAL(10, 2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total_horas DECIMAL(10, 2);
    
    SELECT COALESCE(SUM(TIMESTAMPDIFF(MINUTE, data_hora_entrada, data_hora_saida) / 60.0), 0)
    INTO v_total_horas
    FROM acessos
    WHERE cliente_id = p_cliente_id
        AND YEAR(data_hora_entrada) = p_ano
        AND MONTH(data_hora_entrada) = p_mes
        AND data_hora_saida IS NOT NULL;
    
    RETURN ROUND(v_total_horas, 2);
END$$

DELIMITER ;

-- ============================================
-- FUNCTION 4: calcular_juros_atraso
-- ============================================

DELIMITER $$

DROP FUNCTION IF EXISTS calcular_juros_atraso$$

CREATE FUNCTION calcular_juros_atraso(
    p_valor_principal DECIMAL(10, 2),
    p_data_vencimento DATE,
    p_data_calculo DATE
)
RETURNS DECIMAL(10, 2)
DETERMINISTIC
BEGIN
    DECLARE v_dias_atraso INT;
    DECLARE v_meses_atraso DECIMAL(10, 2);
    DECLARE v_valor_juros DECIMAL(10, 2);
    DECLARE v_taxa_mensal DECIMAL(5, 4) DEFAULT 0.02;
    
    SET v_dias_atraso = DATEDIFF(p_data_calculo, p_data_vencimento);
    
    IF v_dias_atraso <= 0 THEN
        RETURN 0;
    END IF;
    
    SET v_meses_atraso = v_dias_atraso / 30.0;
    SET v_valor_juros = p_valor_principal * v_taxa_mensal * v_meses_atraso;
    
    RETURN ROUND(v_valor_juros, 2);
END$$

DELIMITER ;

-- ============================================
-- FUNCTION 5: obter_receita_anual_unidade
-- ============================================

DELIMITER $$

DROP FUNCTION IF EXISTS obter_receita_anual_unidade$$

CREATE FUNCTION obter_receita_anual_unidade(
    p_unidade_id INT,
    p_ano INT
)
RETURNS DECIMAL(12, 2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_receita_total DECIMAL(12, 2);
    
    SELECT COALESCE(SUM(f.valor_total), 0)
    INTO v_receita_total
    FROM faturas f
    INNER JOIN assinaturas a ON f.assinatura_id = a.assinatura_id
    WHERE a.unidade_id = p_unidade_id
        AND YEAR(f.data_emissao) = p_ano
        AND f.status = 'Paga';
    
    RETURN v_receita_total;
END$$

DELIMITER ;