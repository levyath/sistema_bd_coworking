-- ============================================
-- SCRIPT DE INSERÇÃO DE DADOS
-- Sistema de Gerenciamento de Rede de Coworkings
-- ============================================

USE coworking_db;

-- ============================================
-- INSERÇÃO: unidades
-- ============================================
INSERT INTO unidades (nome, endereco, cidade, estado, cep, capacidade_total, horario_abertura, horario_fechamento, telefone, email, data_inauguracao) VALUES
('CoWork São Paulo Centro', 'Av. Paulista, 1000', 'São Paulo', 'SP', '01310-100', 150, '07:00:00', '22:00:00', '(11) 3000-1000', 'centro@cowork.com.br', '2020-01-15'),
('CoWork São Paulo Vila Madalena', 'Rua Harmonia, 500', 'São Paulo', 'SP', '05435-000', 80, '08:00:00', '20:00:00', '(11) 3000-2000', 'vilamadalena@cowork.com.br', '2021-03-20'),
('CoWork Rio de Janeiro Botafogo', 'Rua Voluntários da Pátria, 300', 'Rio de Janeiro', 'RJ', '22270-000', 120, '07:00:00', '22:00:00', '(21) 3000-3000', 'botafogo@cowork.com.br', '2020-06-10'),
('CoWork Belo Horizonte Savassi', 'Av. Getúlio Vargas, 800', 'Belo Horizonte', 'MG', '30112-020', 100, '07:30:00', '21:00:00', '(31) 3000-4000', 'savassi@cowork.com.br', '2021-09-05'),
('CoWork Curitiba Centro', 'Rua XV de Novembro, 1200', 'Curitiba', 'PR', '80020-310', 90, '07:30:00', '20:30:00', '(41) 3000-5000', 'curitiba@cowork.com.br', '2022-02-14');

-- ============================================
-- INSERÇÃO: clientes (Pessoa Física)
-- ============================================
INSERT INTO clientes (tipo_pessoa, nome_completo, cpf_cnpj, email, telefone, data_nascimento, endereco, cidade, estado, cep, data_cadastro) VALUES
('PF', 'Ana Paula Silva', '123.456.789-01', 'ana.silva@email.com', '(11) 98765-4321', '1990-05-15', 'Rua das Flores, 100', 'São Paulo', 'SP', '01234-000', '2024-01-10'),
('PF', 'Carlos Eduardo Santos', '234.567.890-12', 'carlos.santos@email.com', '(11) 98765-4322', '1985-08-22', 'Av. Brasil, 200', 'São Paulo', 'SP', '01235-000', '2024-01-15'),
('PF', 'Mariana Costa', '345.678.901-23', 'mariana.costa@email.com', '(21) 98765-4323', '1992-11-30', 'Rua São Clemente, 300', 'Rio de Janeiro', 'RJ', '22260-000', '2024-02-01'),
('PF', 'Roberto Lima', '456.789.012-34', 'roberto.lima@email.com', '(31) 98765-4324', '1988-03-10', 'Rua da Bahia, 400', 'Belo Horizonte', 'MG', '30160-010', '2024-02-10'),
('PF', 'Juliana Oliveira', '567.890.123-45', 'juliana.oliveira@email.com', '(41) 98765-4325', '1995-07-25', 'Rua Marechal Deodoro, 500', 'Curitiba', 'PR', '80010-010', '2024-02-15'),
('PF', 'Fernando Alves', '678.901.234-56', 'fernando.alves@email.com', '(11) 98765-4326', '1987-12-05', 'Rua Augusta, 600', 'São Paulo', 'SP', '01305-000', '2024-03-01'),
('PF', 'Patricia Mendes', '789.012.345-67', 'patricia.mendes@email.com', '(21) 98765-4327', '1991-04-18', 'Av. Atlântica, 700', 'Rio de Janeiro', 'RJ', '22021-000', '2024-03-05'),
('PF', 'Ricardo Ferreira', '890.123.456-78', 'ricardo.ferreira@email.com', '(11) 98765-4328', '1989-09-08', 'Rua Pamplona, 800', 'São Paulo', 'SP', '01405-000', '2024-03-10'),
('PF', 'Camila Rodrigues', '901.234.567-89', 'camila.rodrigues@email.com', '(31) 98765-4329', '1993-06-20', 'Av. Afonso Pena, 900', 'Belo Horizonte', 'MG', '30130-001', '2024-03-15'),
('PF', 'Bruno Martins', '012.345.678-90', 'bruno.martins@email.com', '(41) 98765-4330', '1994-02-14', 'Rua Visconde de Guarapuava, 1000', 'Curitiba', 'PR', '80010-100', '2024-03-20');

-- ============================================
-- INSERÇÃO: clientes (Pessoa Jurídica)
-- ============================================
INSERT INTO clientes (tipo_pessoa, nome_completo, cpf_cnpj, email, telefone, endereco, cidade, estado, cep, nome_contato, data_cadastro) VALUES
('PJ', 'Tech Startup Ltda', '12.345.678/0001-90', 'contato@techstartup.com.br', '(11) 3000-1001', 'Av. Faria Lima, 1500', 'São Paulo', 'SP', '01452-000', 'João Silva', '2024-01-05'),
('PJ', 'Design Studio ME', '23.456.789/0001-01', 'contato@designstudio.com.br', '(21) 3000-2002', 'Rua Visconde de Pirajá, 200', 'Rio de Janeiro', 'RJ', '22410-000', 'Maria Santos', '2024-01-20'),
('PJ', 'Consultoria Business Ltda', '34.567.890/0001-12', 'contato@consultoriabiz.com.br', '(11) 3000-3003', 'Rua Haddock Lobo, 300', 'São Paulo', 'SP', '01414-000', 'Pedro Costa', '2024-02-05'),
('PJ', 'Advocacia & Cia', '45.678.901/0001-23', 'contato@advocaciaecia.com.br', '(31) 3000-4004', 'Rua Rio de Janeiro, 400', 'Belo Horizonte', 'MG', '30160-040', 'Ana Paula Lima', '2024-02-20'),
('PJ', 'Marketing Digital SA', '56.789.012/0001-34', 'contato@marketingdigital.com.br', '(21) 3000-5005', 'Av. Rio Branco, 500', 'Rio de Janeiro', 'RJ', '20040-001', 'Carlos Oliveira', '2024-03-01'),
('PJ', 'Software House Inovação', '67.890.123/0001-45', 'contato@softwarehouse.com.br', '(11) 3000-6006', 'Rua Joaquim Floriano, 600', 'São Paulo', 'SP', '04534-000', 'Fernanda Alves', '2024-03-10'),
('PJ', 'Arquitetura Moderna Ltda', '78.901.234/0001-56', 'contato@arquiteturamoderna.com.br', '(41) 3000-7007', 'Av. Sete de Setembro, 700', 'Curitiba', 'PR', '80060-000', 'Roberto Mendes', '2024-03-15'),
('PJ', 'Contabilidade Eficiente', '89.012.345/0001-67', 'contato@contabilidadeef.com.br', '(31) 3000-8008', 'Rua Tupis, 800', 'Belo Horizonte', 'MG', '30190-060', 'Patricia Ferreira', '2024-04-01');

-- ============================================
-- INSERÇÃO: planos
-- ============================================
INSERT INTO planos (nome, descricao, tipo_plano, valor_mensal, horas_incluidas, acesso_247, sala_reuniao_incluida, horas_sala_reuniao, numero_usuarios_permitidos) VALUES
('Day Pass', 'Acesso por 1 dia completo ao coworking', 'Day Pass', 89.90, 8, FALSE, FALSE, 0, 1),
('Part-Time 20h', 'Plano para meio período com 20 horas mensais', 'Part-Time', 299.00, 20, FALSE, FALSE, 0, 1),
('Part-Time 40h', 'Plano para meio período com 40 horas mensais', 'Part-Time', 499.00, 40, FALSE, TRUE, 4, 1),
('Full-Time Standard', 'Acesso ilimitado em horário comercial', 'Full-Time', 799.00, NULL, FALSE, TRUE, 8, 1),
('Full-Time Premium', 'Acesso ilimitado 24/7 com benefícios', 'Full-Time', 1199.00, NULL, TRUE, TRUE, 16, 1),
('Sala Privativa 2 pessoas', 'Sala privativa para até 2 pessoas', 'Sala Privativa', 1899.00, NULL, FALSE, TRUE, 20, 2),
('Sala Privativa 4 pessoas', 'Sala privativa para até 4 pessoas', 'Sala Privativa', 2899.00, NULL, FALSE, TRUE, 30, 4),
('Corporativo 5 usuários', 'Plano corporativo para equipes pequenas', 'Corporativo', 3499.00, NULL, TRUE, TRUE, 40, 5),
('Corporativo 10 usuários', 'Plano corporativo para equipes médias', 'Corporativo', 5999.00, NULL, TRUE, TRUE, 80, 10),
('Corporativo 20 usuários', 'Plano corporativo para equipes grandes', 'Corporativo', 10999.00, NULL, TRUE, TRUE, 160, 20);

-- ============================================
-- INSERÇÃO: assinaturas
-- ============================================
INSERT INTO assinaturas (cliente_id, plano_id, unidade_id, data_inicio, data_fim, status, forma_pagamento, dia_vencimento) VALUES
(1, 4, 1, '2024-03-01', NULL, 'Ativa', 'Cartão Crédito', 10),
(2, 5, 1, '2024-03-15', NULL, 'Ativa', 'PIX', 15),
(3, 3, 3, '2024-04-01', NULL, 'Ativa', 'Boleto', 5),
(4, 4, 4, '2024-04-10', NULL, 'Ativa', 'Cartão Débito', 10),
(5, 2, 5, '2024-04-15', NULL, 'Ativa', 'PIX', 20),
(6, 5, 2, '2024-05-01', NULL, 'Ativa', 'Cartão Crédito', 5),
(7, 3, 3, '2024-05-10', NULL, 'Ativa', 'Transferência', 15),
(8, 4, 1, '2024-05-15', NULL, 'Ativa', 'PIX', 10),
(9, 2, 4, '2024-06-01', NULL, 'Ativa', 'Boleto', 10),
(10, 3, 5, '2024-06-05', NULL, 'Ativa', 'Cartão Crédito', 15),
(11, 6, 1, '2024-03-01', NULL, 'Ativa', 'Boleto', 10),
(12, 7, 3, '2024-03-15', NULL, 'Ativa', 'Transferência', 15),
(13, 8, 1, '2024-04-01', NULL, 'Ativa', 'Boleto', 5),
(14, 6, 4, '2024-04-10', NULL, 'Ativa', 'PIX', 10),
(15, 9, 3, '2024-05-01', NULL, 'Ativa', 'Transferência', 5),
(16, 8, 1, '2024-05-15', NULL, 'Ativa', 'Boleto', 15),
(17, 7, 5, '2024-06-01', NULL, 'Ativa', 'PIX', 10),
(18, 6, 4, '2024-06-10', NULL, 'Ativa', 'Transferência', 20);

-- ============================================
-- INSERÇÃO: espacos
-- ============================================
INSERT INTO espacos (unidade_id, nome, tipo_espaco, capacidade, descricao, equipamentos, valor_hora) VALUES
-- Unidade 1: São Paulo Centro
(1, 'Sala Reunião Alpha', 'Sala Reunião', 8, 'Sala de reunião equipada', 'TV 55", Videoconferência, Quadro branco', 80.00),
(1, 'Sala Reunião Beta', 'Sala Reunião', 6, 'Sala de reunião compacta', 'TV 42", Quadro branco', 60.00),
(1, 'Auditório Principal', 'Auditório', 50, 'Auditório para eventos', 'Projetor, Sistema de som, Palco', 300.00),
(1, 'Sala Privativa 1', 'Sala Privativa', 4, 'Escritório privativo', 'Mesas, Cadeiras, Armário', 200.00),
(1, 'Sala Privativa 2', 'Sala Privativa', 2, 'Escritório privativo pequeno', 'Mesa, Cadeiras, Armário', 150.00),
-- Unidade 2: Vila Madalena
(2, 'Sala Criativa', 'Sala Reunião', 10, 'Espaço para brainstorming', 'TV 65", Quadros brancos, Post-its', 90.00),
(2, 'Sala Privativa 3', 'Sala Privativa', 3, 'Escritório privativo', 'Mesas, Cadeiras', 180.00),
-- Unidade 3: Rio de Janeiro
(3, 'Sala Reunião Copacabana', 'Sala Reunião', 8, 'Sala com vista mar', 'TV 55", Videoconferência', 85.00),
(3, 'Sala Reunião Ipanema', 'Sala Reunião', 6, 'Sala de reunião moderna', 'TV 50", Quadro branco', 70.00),
(3, 'Auditório Zona Sul', 'Auditório', 40, 'Espaço para eventos', 'Projetor, Som', 280.00),
(3, 'Sala Privativa 4', 'Sala Privativa', 4, 'Escritório privativo', 'Mesas, Cadeiras, Armário', 190.00),
-- Unidade 4: Belo Horizonte
(4, 'Sala Reunião Minas', 'Sala Reunião', 8, 'Sala equipada', 'TV 50", Videoconferência', 75.00),
(4, 'Sala Privativa 5', 'Sala Privativa', 4, 'Escritório privativo', 'Mesas, Cadeiras', 170.00),
-- Unidade 5: Curitiba
(5, 'Sala Reunião Paraná', 'Sala Reunião', 6, 'Sala de reunião', 'TV 48", Quadro branco', 65.00),
(5, 'Sala Privativa 6', 'Sala Privativa', 3, 'Escritório privativo', 'Mesas, Cadeiras', 160.00);

-- ============================================
-- INSERÇÃO: reservas
-- ============================================
INSERT INTO reservas (cliente_id, espaco_id, data_reserva, hora_inicio, hora_fim, status, valor_total, observacoes) VALUES
(1, 1, '2024-06-25', '09:00:00', '11:00:00', 'Confirmada', 160.00, 'Reunião com cliente'),
(2, 1, '2024-06-25', '14:00:00', '16:00:00', 'Confirmada', 160.00, 'Apresentação de projeto'),
(3, 8, '2024-06-26', '10:00:00', '12:00:00', 'Confirmada', 170.00, 'Workshop interno'),
(4, 12, '2024-06-27', '13:00:00', '15:00:00', 'Confirmada', 150.00, 'Reunião de planejamento'),
(5, 14, '2024-06-28', '09:00:00', '11:00:00', 'Confirmada', 130.00, 'Entrevistas'),
(11, 3, '2024-06-25', '15:00:00', '18:00:00', 'Confirmada', 900.00, 'Evento de lançamento'),
(13, 1, '2024-06-29', '10:00:00', '12:00:00', 'Pendente', 160.00, 'Treinamento de equipe'),
(15, 10, '2024-06-30', '14:00:00', '17:00:00', 'Confirmada', 840.00, 'Palestra'),
(1, 2, '2024-07-01', '09:00:00', '10:00:00', 'Confirmada', 60.00, 'Reunião rápida'),
(6, 6, '2024-07-02', '11:00:00', '13:00:00', 'Confirmada', 180.00, 'Sessão de criação');

-- ============================================
-- INSERÇÃO: acessos
-- ============================================
INSERT INTO acessos (cliente_id, unidade_id, data_hora_entrada, data_hora_saida, tipo_acesso) VALUES
(1, 1, '2024-06-20 08:30:00', '2024-06-20 18:45:00', 'QR Code'),
(1, 1, '2024-06-21 08:45:00', '2024-06-21 19:00:00', 'QR Code'),
(2, 1, '2024-06-20 09:00:00', '2024-06-20 20:30:00', 'Biometria'),
(2, 1, '2024-06-21 09:15:00', '2024-06-21 21:00:00', 'Biometria'),
(3, 3, '2024-06-20 10:00:00', '2024-06-20 15:00:00', 'Cartão'),
(4, 4, '2024-06-20 08:00:00', '2024-06-20 17:00:00', 'QR Code'),
(5, 5, '2024-06-20 09:30:00', '2024-06-20 13:30:00', 'Cartão'),
(6, 2, '2024-06-21 08:00:00', '2024-06-21 20:00:00', 'Biometria'),
(7, 3, '2024-06-21 11:00:00', '2024-06-21 16:00:00', 'QR Code'),
(8, 1, '2024-06-21 08:30:00', '2024-06-21 18:30:00', 'Cartão'),
(9, 4, '2024-06-21 09:00:00', '2024-06-21 14:00:00', 'QR Code'),
(10, 5, '2024-06-21 10:00:00', '2024-06-21 15:00:00', 'Biometria'),
(1, 1, '2024-06-22 08:30:00', NULL, 'QR Code'),
(2, 1, '2024-06-22 09:00:00', NULL, 'Biometria');

-- ============================================
-- INSERÇÃO: servicos_adicionais
-- ============================================
INSERT INTO servicos_adicionais (nome, descricao, unidade_medida, valor_unitario) VALUES
('Impressão P&B', 'Impressão em preto e branco', 'Página', 0.50),
('Impressão Colorida', 'Impressão em cores', 'Página', 2.00),
('Digitalização', 'Digitalização de documentos', 'Página', 0.30),
('Armário Individual', 'Locação de armário privativo mensal', 'Mês', 80.00),
('Endereço Fiscal', 'Utilização de endereço para correspondências', 'Mês', 150.00),
('Coffee Break Básico', 'Coffee break simples para eventos', 'Unidade', 25.00),
('Coffee Break Premium', 'Coffee break completo para eventos', 'Unidade', 50.00),
('Recepção de Correspondências', 'Serviço de recebimento e gestão de correspondências', 'Mês', 100.00),
('Vaga de Estacionamento', 'Vaga de estacionamento mensal', 'Mês', 300.00),
('Internet Dedicada', 'Conexão de internet dedicada', 'Mês', 200.00);

-- ============================================
-- INSERÇÃO: consumo_servicos
-- ============================================
INSERT INTO consumo_servicos (cliente_id, servico_id, assinatura_id, quantidade, valor_unitario, data_consumo, observacoes) VALUES
(1, 1, 1, 50, 0.50, '2024-06-15', 'Impressões diversas'),
(1, 2, 1, 10, 2.00, '2024-06-16', 'Apresentações'),
(2, 4, 2, 1, 80.00, '2024-06-01', 'Locação mensal armário'),
(3, 1, 3, 30, 0.50, '2024-06-10', 'Documentos'),
(11, 5, 11, 1, 150.00, '2024-06-01', 'Endereço fiscal junho'),
(11, 9, 11, 1, 300.00, '2024-06-01', 'Estacionamento junho'),
(13, 6, 13, 15, 25.00, '2024-06-18', 'Coffee break para reunião'),
(15, 10, 15, 1, 200.00, '2024-06-01', 'Internet dedicada'),
(1, 3, 1, 20, 0.30, '2024-06-20', 'Digitalização de contratos'),
(6, 1, 6, 40, 0.50, '2024-06-18', 'Impressões gerais');

-- ============================================
-- INSERÇÃO: faturas
-- ============================================
INSERT INTO faturas (assinatura_id, numero_fatura, data_emissao, data_vencimento, valor_assinatura, valor_servicos, valor_descontos, valor_juros, valor_total, status, data_pagamento, forma_pagamento) VALUES
(1, 'FAT-2024-000001', '2024-06-01', '2024-06-10', 799.00, 0.00, 0.00, 0.00, 799.00, 'Paga', '2024-06-08', 'Cartão Crédito'),
(2, 'FAT-2024-000002', '2024-06-01', '2024-06-15', 1199.00, 80.00, 0.00, 0.00, 1279.00, 'Paga', '2024-06-14', 'PIX'),
(3, 'FAT-2024-000003', '2024-06-01', '2024-06-05', 499.00, 15.00, 0.00, 0.00, 514.00, 'Paga', '2024-06-04', 'Boleto'),
(4, 'FAT-2024-000004', '2024-06-01', '2024-06-10', 799.00, 0.00, 0.00, 0.00, 799.00, 'Paga', '2024-06-09', 'Cartão Débito'),
(5, 'FAT-2024-000005', '2024-06-01', '2024-06-20', 299.00, 0.00, 0.00, 0.00, 299.00, 'Pendente', NULL, NULL),
(6, 'FAT-2024-000006', '2024-06-01', '2024-06-05', 1199.00, 20.00, 0.00, 0.00, 1219.00, 'Paga', '2024-06-05', 'Cartão Crédito'),
(11, 'FAT-2024-000011', '2024-06-01', '2024-06-10', 1899.00, 450.00, 0.00, 0.00, 2349.00, 'Paga', '2024-06-09', 'Boleto'),
(13, 'FAT-2024-000013', '2024-06-01', '2024-06-05', 3499.00, 375.00, 0.00, 0.00, 3874.00, 'Paga', '2024-06-04', 'Transferência'),
(15, 'FAT-2024-000015', '2024-06-01', '2024-06-05', 5999.00, 200.00, 0.00, 0.00, 6199.00, 'Paga', '2024-06-05', 'Transferência'),
(1, 'FAT-2024-000101', '2024-05-01', '2024-05-10', 799.00, 0.00, 0.00, 0.00, 799.00, 'Paga', '2024-05-07', 'Cartão Crédito'),
(2, 'FAT-2024-000102', '2024-05-01', '2024-05-15', 1199.00, 0.00, 0.00, 0.00, 1199.00, 'Paga', '2024-05-13', 'PIX'),
(11, 'FAT-2024-000111', '2024-05-01', '2024-05-10', 1899.00, 450.00, 0.00, 0.00, 2349.00, 'Paga', '2024-05-08', 'Boleto');

-- ============================================
-- INSERÇÃO: pagamentos
-- ============================================
INSERT INTO pagamentos (fatura_id, valor_pago, data_pagamento, forma_pagamento, numero_transacao) VALUES
(1, 799.00, '2024-06-08', 'Cartão Crédito', 'CC-2024-0001'),
(2, 1279.00, '2024-06-14', 'PIX', 'PIX-2024-0002'),
(3, 514.00, '2024-06-04', 'Boleto', 'BOL-2024-0003'),
(4, 799.00, '2024-06-09', 'Cartão Débito', 'CD-2024-0004'),
(6, 1219.00, '2024-06-05', 'Cartão Crédito', 'CC-2024-0006'),
(7, 2349.00, '2024-06-09', 'Boleto', 'BOL-2024-0011'),
(8, 3874.00, '2024-06-04', 'Transferência', 'TRF-2024-0013'),
(9, 6199.00, '2024-06-05', 'Transferência', 'TRF-2024-0015'),
(10, 799.00, '2024-05-07', 'Cartão Crédito', 'CC-2024-0101'),
(11, 1199.00, '2024-05-13', 'PIX', 'PIX-2024-0102'),
(12, 2349.00, '2024-05-08', 'Boleto', 'BOL-2024-0111');