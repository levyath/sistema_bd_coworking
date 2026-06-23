-- ============================================
-- SCRIPT DE VIEWS
-- Sistema de Gerenciamento de Rede de Coworkings
-- ============================================

USE coworking_db;

-- ============================================
-- VIEW 1: vw_assinaturas_ativas
-- Visualiza todas as assinaturas ativas com informações completas
-- ============================================
CREATE OR REPLACE VIEW vw_assinaturas_ativas AS
SELECT 
    a.assinatura_id,
    c.cliente_id,
    c.nome_completo AS cliente_nome,
    c.tipo_pessoa,
    c.email AS cliente_email,
    c.telefone AS cliente_telefone,
    p.plano_id,
    p.nome AS plano_nome,
    p.tipo_plano,
    p.valor_mensal AS plano_valor,
    u.unidade_id,
    u.nome AS unidade_nome,
    u.cidade AS unidade_cidade,
    u.estado AS unidade_estado,
    a.data_inicio,
    a.data_fim,
    a.status,
    a.forma_pagamento,
    a.dia_vencimento,
    DATEDIFF(CURRENT_DATE, a.data_inicio) AS dias_ativo,
    CASE 
        WHEN a.data_fim IS NULL THEN 'Vigente'
        WHEN a.data_fim >= CURRENT_DATE THEN 'Vigente'
        ELSE 'Encerrado'
    END AS situacao_vigencia
FROM assinaturas a
INNER JOIN clientes c ON a.cliente_id = c.cliente_id
INNER JOIN planos p ON a.plano_id = p.plano_id
INNER JOIN unidades u ON a.unidade_id = u.unidade_id
WHERE a.status = 'Ativa'
ORDER BY a.data_inicio DESC;

-- Exemplo de utilização:
-- SELECT * FROM vw_assinaturas_ativas WHERE unidade_cidade = 'São Paulo';

-- ============================================
-- VIEW 2: vw_ocupacao_unidades
-- Calcula a taxa de ocupação atual de cada unidade
-- ============================================
CREATE OR REPLACE VIEW vw_ocupacao_unidades AS
SELECT 
    u.unidade_id,
    u.nome AS unidade_nome,
    u.cidade,
    u.estado,
    u.capacidade_total,
    COUNT(DISTINCT a.assinatura_id) AS assinaturas_ativas,
    COALESCE(SUM(p.numero_usuarios_permitidos), 0) AS total_usuarios,
    ROUND((COALESCE(SUM(p.numero_usuarios_permitidos), 0) / u.capacidade_total) * 100, 2) AS taxa_ocupacao_percentual,
    u.capacidade_total - COALESCE(SUM(p.numero_usuarios_permitidos), 0) AS vagas_disponiveis,
    CASE 
        WHEN (COALESCE(SUM(p.numero_usuarios_permitidos), 0) / u.capacidade_total) >= 0.8 THEN 'Crítico'
        WHEN (COALESCE(SUM(p.numero_usuarios_permitidos), 0) / u.capacidade_total) >= 0.6 THEN 'Alto'
        WHEN (COALESCE(SUM(p.numero_usuarios_permitidos), 0) / u.capacidade_total) >= 0.4 THEN 'Médio'
        ELSE 'Baixo'
    END AS nivel_ocupacao,
    COUNT(DISTINCT CASE WHEN ac.data_hora_saida IS NULL THEN ac.acesso_id END) AS pessoas_presentes_agora
FROM unidades u
LEFT JOIN assinaturas a ON u.unidade_id = a.unidade_id AND a.status = 'Ativa'
LEFT JOIN planos p ON a.plano_id = p.plano_id
LEFT JOIN acessos ac ON u.unidade_id = ac.unidade_id AND DATE(ac.data_hora_entrada) = CURRENT_DATE
WHERE u.ativa = TRUE
GROUP BY u.unidade_id, u.nome, u.cidade, u.estado, u.capacidade_total
ORDER BY taxa_ocupacao_percentual DESC;

-- Exemplo de utilização:
-- SELECT * FROM vw_ocupacao_unidades WHERE nivel_ocupacao = 'Crítico';

-- ============================================
-- VIEW 3: vw_reservas_proximas
-- Lista todas as reservas futuras e do dia atual
-- ============================================
CREATE OR REPLACE VIEW vw_reservas_proximas AS
SELECT 
    r.reserva_id,
    r.data_reserva,
    r.hora_inicio,
    r.hora_fim,
    TIMEDIFF(r.hora_fim, r.hora_inicio) AS duracao,
    r.status,
    r.valor_total,
    c.cliente_id,
    c.nome_completo AS cliente_nome,
    c.email AS cliente_email,
    c.telefone AS cliente_telefone,
    e.espaco_id,
    e.nome AS espaco_nome,
    e.tipo_espaco,
    e.capacidade AS espaco_capacidade,
    u.unidade_id,
    u.nome AS unidade_nome,
    u.cidade AS unidade_cidade,
    u.endereco AS unidade_endereco,
    DATEDIFF(r.data_reserva, CURRENT_DATE) AS dias_ate_reserva,
    CASE 
        WHEN r.data_reserva = CURRENT_DATE THEN 'Hoje'
        WHEN r.data_reserva = DATE_ADD(CURRENT_DATE, INTERVAL 1 DAY) THEN 'Amanhã'
        WHEN DATEDIFF(r.data_reserva, CURRENT_DATE) <= 7 THEN 'Esta Semana'
        WHEN DATEDIFF(r.data_reserva, CURRENT_DATE) <= 30 THEN 'Este Mês'
        ELSE 'Futuro'
    END AS periodo,
    r.observacoes
FROM reservas r
INNER JOIN clientes c ON r.cliente_id = c.cliente_id
INNER JOIN espacos e ON r.espaco_id = e.espaco_id
INNER JOIN unidades u ON e.unidade_id = u.unidade_id
WHERE r.data_reserva >= CURRENT_DATE 
    AND r.status IN ('Confirmada', 'Pendente')
ORDER BY r.data_reserva, r.hora_inicio;

-- Exemplo de utilização:
-- SELECT * FROM vw_reservas_proximas WHERE periodo = 'Hoje' AND unidade_cidade = 'São Paulo';

-- ============================================
-- VIEW 4: vw_receita_mensal
-- Consolida a receita mensal por unidade
-- ============================================
CREATE OR REPLACE VIEW vw_receita_mensal AS
SELECT 
    YEAR(f.data_emissao) AS ano,
    MONTH(f.data_emissao) AS mes,
    DATE_FORMAT(f.data_emissao, '%Y-%m') AS periodo,
    u.unidade_id,
    u.nome AS unidade_nome,
    u.cidade AS unidade_cidade,
    COUNT(DISTINCT f.fatura_id) AS total_faturas,
    COUNT(DISTINCT CASE WHEN f.status = 'Paga' THEN f.fatura_id END) AS faturas_pagas,
    COUNT(DISTINCT CASE WHEN f.status = 'Pendente' THEN f.fatura_id END) AS faturas_pendentes,
    COUNT(DISTINCT CASE WHEN f.status = 'Vencida' THEN f.fatura_id END) AS faturas_vencidas,
    SUM(f.valor_assinatura) AS receita_assinaturas,
    SUM(f.valor_servicos) AS receita_servicos,
    SUM(f.valor_total) AS receita_total,
    SUM(CASE WHEN f.status = 'Paga' THEN f.valor_total ELSE 0 END) AS receita_recebida,
    SUM(CASE WHEN f.status IN ('Pendente', 'Vencida') THEN f.valor_total ELSE 0 END) AS receita_pendente,
    ROUND((SUM(CASE WHEN f.status = 'Paga' THEN f.valor_total ELSE 0 END) / 
           NULLIF(SUM(f.valor_total), 0)) * 100, 2) AS taxa_recebimento_percentual,
    SUM(f.valor_juros) AS total_juros,
    SUM(f.valor_descontos) AS total_descontos
FROM faturas f
INNER JOIN assinaturas a ON f.assinatura_id = a.assinatura_id
INNER JOIN unidades u ON a.unidade_id = u.unidade_id
GROUP BY YEAR(f.data_emissao), MONTH(f.data_emissao), DATE_FORMAT(f.data_emissao, '%Y-%m'), u.unidade_id, u.nome, u.cidade
ORDER BY ano DESC, mes DESC, u.nome;

-- Exemplo de utilização:
-- SELECT * FROM vw_receita_mensal WHERE ano = 2024 AND mes = 6;

-- ============================================
-- VIEW 5: vw_clientes_inadimplentes
-- Lista clientes com faturas vencidas e em atraso
-- ============================================
CREATE OR REPLACE VIEW vw_clientes_inadimplentes AS
SELECT 
    c.cliente_id,
    c.nome_completo AS cliente_nome,
    c.tipo_pessoa,
    c.cpf_cnpj,
    c.email,
    c.telefone,
    a.assinatura_id,
    a.status AS status_assinatura,
    p.nome AS plano_nome,
    u.nome AS unidade_nome,
    f.fatura_id,
    f.numero_fatura,
    f.data_vencimento,
    DATEDIFF(CURRENT_DATE, f.data_vencimento) AS dias_atraso,
    f.valor_total AS valor_devido,
    f.valor_juros,
    (f.valor_total + f.valor_juros) AS valor_total_com_juros,
    CASE 
        WHEN DATEDIFF(CURRENT_DATE, f.data_vencimento) <= 7 THEN 'Recente'
        WHEN DATEDIFF(CURRENT_DATE, f.data_vencimento) <= 15 THEN 'Atenção'
        WHEN DATEDIFF(CURRENT_DATE, f.data_vencimento) <= 30 THEN 'Crítico'
        ELSE 'Gravíssimo'
    END AS nivel_criticidade,
    COUNT(f.fatura_id) OVER (PARTITION BY c.cliente_id) AS total_faturas_vencidas,
    SUM(f.valor_total) OVER (PARTITION BY c.cliente_id) AS divida_total_cliente
FROM clientes c
INNER JOIN assinaturas a ON c.cliente_id = a.cliente_id
INNER JOIN faturas f ON a.assinatura_id = f.assinatura_id
INNER JOIN planos p ON a.plano_id = p.plano_id
INNER JOIN unidades u ON a.unidade_id = u.unidade_id
WHERE f.status = 'Vencida' 
    AND f.data_vencimento < CURRENT_DATE
ORDER BY dias_atraso DESC, valor_devido DESC;