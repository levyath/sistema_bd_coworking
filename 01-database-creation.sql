-- Criação do banco de dados para sistema de coworking
DROP DATABASE IF EXISTS coworking_db;
CREATE DATABASE coworking_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE coworking_db;

-- Tabela de unidades
CREATE TABLE unidades (
    unidade_id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    endereco VARCHAR(255) NOT NULL,
    cidade VARCHAR(100) NOT NULL,
    estado CHAR(2) NOT NULL,
    cep CHAR(9) NOT NULL,
    capacidade_total INT NOT NULL,
    horario_abertura TIME NOT NULL,
    horario_fechamento TIME NOT NULL,
    telefone VARCHAR(15),
    email VARCHAR(100),
    ativa BOOLEAN DEFAULT TRUE,
    data_inauguracao DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_capacidade CHECK (capacidade_total > 0),
    CONSTRAINT chk_horario CHECK (horario_fechamento > horario_abertura)
);

-- Tabela de clientes (PF e PJ)
CREATE TABLE clientes (
    cliente_id INT AUTO_INCREMENT PRIMARY KEY,
    tipo_pessoa ENUM('PF', 'PJ') NOT NULL,
    nome_completo VARCHAR(200) NOT NULL,
    cpf_cnpj VARCHAR(18) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    telefone VARCHAR(15) NOT NULL,
    data_nascimento DATE,
    endereco VARCHAR(255),
    cidade VARCHAR(100),
    estado CHAR(2),
    cep CHAR(9),
    nome_contato VARCHAR(100),
    ativo BOOLEAN DEFAULT TRUE,
    data_cadastro DATE NOT NULL DEFAULT (CURRENT_DATE),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Tabela de planos
CREATE TABLE planos (
    plano_id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    descricao TEXT,
    tipo_plano ENUM('Day Pass', 'Part-Time', 'Full-Time', 'Sala Privativa', 'Corporativo') NOT NULL,
    valor_mensal DECIMAL(10, 2) NOT NULL,
    horas_incluidas INT,
    acesso_247 BOOLEAN DEFAULT FALSE,
    sala_reuniao_incluida BOOLEAN DEFAULT FALSE,
    horas_sala_reuniao INT DEFAULT 0,
    numero_usuarios_permitidos INT DEFAULT 1,
    ativo BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_valor_mensal CHECK (valor_mensal > 0),
    CONSTRAINT chk_horas CHECK (horas_incluidas IS NULL OR horas_incluidas > 0)
);

-- Tabela de assinaturas
CREATE TABLE assinaturas (
    assinatura_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    plano_id INT NOT NULL,
    unidade_id INT NOT NULL,
    data_inicio DATE NOT NULL,
    data_fim DATE,
    status ENUM('Ativa', 'Suspensa', 'Cancelada', 'Expirada') DEFAULT 'Ativa',
    forma_pagamento ENUM('Boleto', 'Cartão Crédito', 'Cartão Débito', 'PIX', 'Transferência') NOT NULL,
    dia_vencimento INT NOT NULL,
    observacoes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (cliente_id) REFERENCES clientes(cliente_id),
    FOREIGN KEY (plano_id) REFERENCES planos(plano_id),
    FOREIGN KEY (unidade_id) REFERENCES unidades(unidade_id),
    CONSTRAINT chk_data_fim CHECK (data_fim IS NULL OR data_fim >= data_inicio),
    CONSTRAINT chk_dia_vencimento CHECK (dia_vencimento BETWEEN 1 AND 28)
);

-- Tabela de espaços
CREATE TABLE espacos (
    espaco_id INT AUTO_INCREMENT PRIMARY KEY,
    unidade_id INT NOT NULL,
    nome VARCHAR(100) NOT NULL,
    tipo_espaco ENUM('Estação Individual', 'Sala Privativa', 'Sala Reunião', 'Auditório', 'Área Comum') NOT NULL,
    capacidade INT NOT NULL,
    descricao TEXT,
    equipamentos TEXT,
    valor_hora DECIMAL(10, 2),
    disponivel BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (unidade_id) REFERENCES unidades(unidade_id),
    CONSTRAINT chk_capacidade_espaco CHECK (capacidade > 0),
    CONSTRAINT chk_valor_hora CHECK (valor_hora IS NULL OR valor_hora >= 0)
);

-- Tabela de reservas
CREATE TABLE reservas (
    reserva_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    espaco_id INT NOT NULL,
    data_reserva DATE NOT NULL,
    hora_inicio TIME NOT NULL,
    hora_fim TIME NOT NULL,
    status ENUM('Confirmada', 'Cancelada', 'Concluída', 'Pendente') DEFAULT 'Pendente',
    valor_total DECIMAL(10, 2) NOT NULL,
    observacoes TEXT,
    data_cancelamento DATETIME,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (cliente_id) REFERENCES clientes(cliente_id),
    FOREIGN KEY (espaco_id) REFERENCES espacos(espaco_id),
    CONSTRAINT chk_horario_reserva CHECK (hora_fim > hora_inicio),
    CONSTRAINT chk_duracao CHECK (TIMESTAMPDIFF(HOUR, hora_inicio, hora_fim) BETWEEN 1 AND 8),
    CONSTRAINT chk_valor_total_reserva CHECK (valor_total >= 0)
);

-- Tabela de acessos
CREATE TABLE acessos (
    acesso_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    unidade_id INT NOT NULL,
    data_hora_entrada DATETIME NOT NULL,
    data_hora_saida DATETIME,
    tipo_acesso ENUM('QR Code', 'Biometria', 'Cartão', 'Manual') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (cliente_id) REFERENCES clientes(cliente_id),
    FOREIGN KEY (unidade_id) REFERENCES unidades(unidade_id),
    CONSTRAINT chk_saida CHECK (data_hora_saida IS NULL OR data_hora_saida > data_hora_entrada)
);

-- Tabela de serviços adicionais
CREATE TABLE servicos_adicionais (
    servico_id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    descricao TEXT,
    unidade_medida ENUM('Unidade', 'Hora', 'Página', 'Mês', 'Dia') NOT NULL,
    valor_unitario DECIMAL(10, 2) NOT NULL,
    ativo BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_valor_unitario CHECK (valor_unitario > 0)
);

-- Tabela de consumo de serviços
CREATE TABLE consumo_servicos (
    consumo_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    servico_id INT NOT NULL,
    assinatura_id INT NOT NULL,
    quantidade DECIMAL(10, 2) NOT NULL,
    valor_unitario DECIMAL(10, 2) NOT NULL,
    valor_total DECIMAL(10, 2) GENERATED ALWAYS AS (quantidade * valor_unitario) STORED,
    data_consumo DATE NOT NULL,
    observacoes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (cliente_id) REFERENCES clientes(cliente_id),
    FOREIGN KEY (servico_id) REFERENCES servicos_adicionais(servico_id),
    FOREIGN KEY (assinatura_id) REFERENCES assinaturas(assinatura_id),
    CONSTRAINT chk_quantidade CHECK (quantidade > 0),
    CONSTRAINT chk_valor_unitario_consumo CHECK (valor_unitario > 0)
);

-- Tabela de faturas
CREATE TABLE faturas (
    fatura_id INT AUTO_INCREMENT PRIMARY KEY,
    assinatura_id INT NOT NULL,
    numero_fatura VARCHAR(50) UNIQUE NOT NULL,
    data_emissao DATE NOT NULL,
    data_vencimento DATE NOT NULL,
    valor_assinatura DECIMAL(10, 2) NOT NULL,
    valor_servicos DECIMAL(10, 2) DEFAULT 0.00,
    valor_descontos DECIMAL(10, 2) DEFAULT 0.00,
    valor_juros DECIMAL(10, 2) DEFAULT 0.00,
    valor_total DECIMAL(10, 2) NOT NULL,
    status ENUM('Pendente', 'Paga', 'Vencida', 'Cancelada') DEFAULT 'Pendente',
    data_pagamento DATE,
    forma_pagamento VARCHAR(50),
    observacoes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (assinatura_id) REFERENCES assinaturas(assinatura_id),
    CONSTRAINT chk_valores_fatura CHECK (
        valor_assinatura >= 0 AND 
        valor_servicos >= 0 AND 
        valor_descontos >= 0 AND 
        valor_juros >= 0 AND
        valor_total >= 0
    ),
    CONSTRAINT chk_data_vencimento CHECK (data_vencimento >= data_emissao)
);

-- Tabela de pagamentos
CREATE TABLE pagamentos (
    pagamento_id INT AUTO_INCREMENT PRIMARY KEY,
    fatura_id INT NOT NULL,
    valor_pago DECIMAL(10, 2) NOT NULL,
    data_pagamento DATE NOT NULL,
    forma_pagamento ENUM('Boleto', 'Cartão Crédito', 'Cartão Débito', 'PIX', 'Transferência', 'Dinheiro') NOT NULL,
    numero_transacao VARCHAR(100),
    observacoes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (fatura_id) REFERENCES faturas(fatura_id),
    CONSTRAINT chk_valor_pago CHECK (valor_pago > 0)
);

-- Tabela de auditoria
CREATE TABLE auditoria (
    auditoria_id INT AUTO_INCREMENT PRIMARY KEY,
    tabela VARCHAR(50) NOT NULL,
    operacao ENUM('INSERT', 'UPDATE', 'DELETE') NOT NULL,
    registro_id INT NOT NULL,
    usuario VARCHAR(100),
    dados_antigos JSON,
    dados_novos JSON,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);