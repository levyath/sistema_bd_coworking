# Modelagem Data Warehouse

## Introdução

Este documento apresenta uma proposta de Data Warehouse (DW) para análises estratégicas do sistema de coworkings, permitindo consultas analíticas que apoiam a tomada de decisão.

## Objetivo do Data Warehouse

O DW consolida dados operacionais para:
- Análise de tendências de receita
- Monitoramento de ocupação das unidades
- Identificação de padrões de uso
- Previsão de demanda
- Análise de comportamento de clientes

## Arquitetura Proposta

```
[Banco Operacional]  →  [ETL]  →  [Data Warehouse]  →  [Relatórios]
   (coworking_db)               (coworking_dw)         (BI Tools)
```

## Modelagem Dimensional (Star Schema)

### Tabelas Dimensão

**1. Dimensão Tempo (dim_tempo)**
```sql
CREATE TABLE dim_tempo (
    tempo_id INT PRIMARY KEY,
    data_completa DATE,
    ano INT,
    mes INT,
    mes_nome VARCHAR(20),
    dia INT,
    dia_semana VARCHAR(20),
    trimestre INT
);
```

**2. Dimensão Cliente (dim_cliente)**
```sql
CREATE TABLE dim_cliente (
    cliente_sk INT PRIMARY KEY,
    cliente_id INT,
    nome_completo VARCHAR(200),
    tipo_pessoa ENUM('PF', 'PJ'),
    cidade VARCHAR(100),
    estado CHAR(2)
);
```

**3. Dimensão Unidade (dim_unidade)**
```sql
CREATE TABLE dim_unidade (
    unidade_sk INT PRIMARY KEY,
    unidade_id INT,
    nome VARCHAR(100),
    cidade VARCHAR(100),
    estado CHAR(2),
    capacidade_total INT
);
```

**4. Dimensão Plano (dim_plano)**
```sql
CREATE TABLE dim_plano (
    plano_sk INT PRIMARY KEY,
    plano_id INT,
    nome VARCHAR(100),
    tipo_plano VARCHAR(50),
    valor_mensal DECIMAL(10,2)
);
```

### Tabelas Fato

**Fato Receita (fato_receita)**
```sql
CREATE TABLE fato_receita (
    receita_id INT PRIMARY KEY,
    tempo_sk INT,
    cliente_sk INT,
    unidade_sk INT,
    plano_sk INT,
    valor_total DECIMAL(10,2),
    valor_servicos DECIMAL(10,2),
    status_pagamento VARCHAR(20),
    FOREIGN KEY (tempo_sk) REFERENCES dim_tempo(tempo_id),
    FOREIGN KEY (cliente_sk) REFERENCES dim_cliente(cliente_sk),
    FOREIGN KEY (unidade_sk) REFERENCES dim_unidade(unidade_sk),
    FOREIGN KEY (plano_sk) REFERENCES dim_plano(plano_sk)
);
```

**Fato Ocupação (fato_ocupacao)**
```sql
CREATE TABLE fato_ocupacao (
    ocupacao_id INT PRIMARY KEY,
    tempo_sk INT,
    unidade_sk INT,
    total_usuarios INT,
    capacidade_total INT,
    taxa_ocupacao DECIMAL(5,2),
    FOREIGN KEY (tempo_sk) REFERENCES dim_tempo(tempo_id),
    FOREIGN KEY (unidade_sk) REFERENCES dim_unidade(unidade_sk)
);
```

## Cinco Consultas Analíticas

### 1. Análise de Receita por Região

**Objetivo:** Identificar quais regiões geram mais receita

```sql
SELECT 
    dt.ano,
    dt.mes,
    du.estado AS regiao,
    COUNT(DISTINCT fr.cliente_sk) AS total_clientes,
    SUM(fr.valor_total) AS receita_total,
    AVG(fr.valor_total) AS ticket_medio
FROM fato_receita fr
JOIN dim_tempo dt ON fr.tempo_sk = dt.tempo_id
JOIN dim_unidade du ON fr.unidade_sk = du.unidade_sk
WHERE dt.ano = 2024
GROUP BY dt.ano, dt.mes, du.estado
ORDER BY receita_total DESC;
```

**Resultado esperado:** Ranking das regiões por receita mensal

### 2. Taxa de Ocupação por Unidade

**Objetivo:** Monitorar a utilização das unidades

```sql
SELECT 
    du.nome AS unidade,
    du.cidade,
    AVG(fo.taxa_ocupacao) AS taxa_ocupacao_media,
    MAX(fo.taxa_ocupacao) AS pico_ocupacao,
    du.capacidade_total,
    AVG(fo.total_usuarios) AS media_usuarios
FROM fato_ocupacao fo
JOIN dim_unidade du ON fo.unidade_sk = du.unidade_sk
JOIN dim_tempo dt ON fo.tempo_sk = dt.tempo_id
WHERE dt.ano = 2024 AND dt.mes = 6
GROUP BY du.nome, du.cidade, du.capacidade_total
ORDER BY taxa_ocupacao_media DESC;
```

**Resultado esperado:** Lista de unidades com suas taxas de ocupação

### 3. Análise de Retenção de Clientes

**Objetivo:** Identificar clientes fiéis e em risco de churn

```sql
SELECT 
    dc.tipo_pessoa,
    dc.cidade,
    COUNT(DISTINCT dc.cliente_sk) AS total_clientes,
    COUNT(DISTINCT fr.tempo_sk) AS meses_ativos,
    SUM(fr.valor_total) AS valor_total_gasto,
    AVG(fr.valor_total) AS ticket_medio
FROM fato_receita fr
JOIN dim_cliente dc ON fr.cliente_sk = dc.cliente_sk
JOIN dim_tempo dt ON fr.tempo_sk = dt.tempo_id
WHERE dt.ano = 2024
GROUP BY dc.tipo_pessoa, dc.cidade
ORDER BY valor_total_gasto DESC;
```

**Resultado esperado:** Perfil dos clientes por valor gasto

### 4. Performance de Planos

**Objetivo:** Avaliar quais planos são mais rentáveis

```sql
SELECT 
    dp.nome AS plano,
    dp.tipo_plano,
    COUNT(DISTINCT fr.cliente_sk) AS total_assinantes,
    SUM(fr.valor_total) AS receita_total,
    AVG(fr.valor_total) AS receita_media,
    SUM(fr.valor_servicos) AS receita_servicos_adicionais
FROM fato_receita fr
JOIN dim_plano dp ON fr.plano_sk = dp.plano_sk
JOIN dim_tempo dt ON fr.tempo_sk = dt.tempo_id
WHERE dt.ano = 2024
GROUP BY dp.nome, dp.tipo_plano
ORDER BY receita_total DESC;
```

**Resultado esperado:** Ranking dos planos por receita

### 5. Sazonalidade de Demanda

**Objetivo:** Identificar períodos de alta e baixa demanda

```sql
SELECT 
    dt.mes,
    dt.mes_nome,
    COUNT(DISTINCT fr.receita_id) AS total_faturas,
    SUM(fr.valor_total) AS receita_mensal,
    AVG(fo.taxa_ocupacao) AS ocupacao_media
FROM fato_receita fr
JOIN dim_tempo dt ON fr.tempo_sk = dt.tempo_id
LEFT JOIN fato_ocupacao fo ON dt.tempo_id = fo.tempo_sk
WHERE dt.ano = 2024
GROUP BY dt.mes, dt.mes_nome
ORDER BY dt.mes;
```

**Resultado esperado:** Gráfico de sazonalidade mensal

## Processo ETL (Extract, Transform, Load)

### Extract - Extração
```sql
-- Extrair dados do banco operacional
SELECT 
    f.fatura_id,
    f.data_emissao,
    a.cliente_id,
    a.unidade_id,
    a.plano_id,
    f.valor_total,
    f.status
FROM faturas f
JOIN assinaturas a ON f.assinatura_id = a.assinatura_id
WHERE f.data_emissao >= DATE_SUB(NOW(), INTERVAL 1 DAY);
```

### Transform - Transformação
```sql
-- Popular dimensão tempo
INSERT INTO dim_tempo (tempo_id, data_completa, ano, mes, mes_nome, dia, dia_semana, trimestre)
SELECT 
    DATE_FORMAT(data, '%Y%m%d'),
    data,
    YEAR(data),
    MONTH(data),
    DATE_FORMAT(data, '%B'),
    DAY(data),
    DATE_FORMAT(data, '%W'),
    QUARTER(data)
FROM (SELECT DISTINCT data_emissao AS data FROM faturas) dates;
```

### Load - Carga
```sql
-- Carregar fato receita
INSERT INTO fato_receita (tempo_sk, cliente_sk, unidade_sk, plano_sk, valor_total, status_pagamento)
SELECT 
    dt.tempo_id,
    dc.cliente_sk,
    du.unidade_sk,
    dp.plano_sk,
    f.valor_total,
    f.status
FROM staging_faturas f
JOIN dim_tempo dt ON DATE(f.data_emissao) = dt.data_completa
JOIN dim_cliente dc ON f.cliente_id = dc.cliente_id
JOIN dim_unidade du ON f.unidade_id = du.unidade_id
JOIN dim_plano dp ON f.plano_id = dp.plano_id;
```

## Benefícios do Data Warehouse

- Consultas analíticas mais rápidas (separadas do banco operacional)
- Histórico consolidado para análise de tendências
- Suporte a ferramentas de BI (Power BI, Tableau)
- Facilita previsões e forecasting
- Não impacta performance do sistema operacional

## Conclusão

O Data Warehouse proposto permite análises estratégicas essenciais para o negócio:
- Identificar regiões mais lucrativas
- Otimizar ocupação das unidades
- Entender comportamento dos clientes
- Avaliar performance dos planos
- Planejar expansão baseada em dados

As 5 consultas apresentadas cobrem os principais KPIs do negócio e podem ser expandidas conforme necessidade.