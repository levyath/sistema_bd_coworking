# Sistema de Gerenciamento de Rede de Coworkings

## Cenário do Projeto

Uma rede de coworkings necessita de um sistema de banco de dados robusto para gerenciar suas operações diárias. O sistema controla múltiplas unidades de coworking distribuídas em diferentes cidades, gerenciando desde o cadastro de clientes até o controle financeiro completo.

### Contexto de Negócio

A rede opera com diversos espaços de coworking, cada um oferecendo diferentes tipos de ambientes de trabalho (estações individuais, salas privativas, salas de reunião). O modelo de negócio inclui:

- **Gestão de Unidades**: Múltiplas unidades físicas em diferentes endereços, cada uma com capacidade específica e horários de funcionamento diferenciados.

- **Cadastro de Clientes**: Sistema completo de cadastro de pessoas físicas e jurídicas, com diferentes perfis (freelancers, startups, empresas consolidadas) e necessidades específicas de espaço.

- **Planos de Assinatura**: Diversos planos mensais e anuais, incluindo:
  - Plano Day Pass (diária)
  - Plano Part-Time (meio período)
  - Plano Full-Time (dedicado)
  - Plano Sala Privativa
  - Planos corporativos customizados

- **Sistema de Reservas**: Controle de reservas para salas de reunião, auditórios e espaços de evento, com sistema de prevenção de conflitos e confirmação automática.

- **Controle de Acesso**: Registro de entrada e saída dos coworkers através de sistema de catracas eletrônicas, QR codes ou biometria, garantindo segurança e controle de ocupação.

- **Serviços Adicionais**: Oferecimento e cobrança de serviços extras como:
  - Impressão e digitalização
  - Armários privativos
  - Endereço fiscal
  - Recepção de correspondências
  - Coffee break premium
  - Organização de eventos

- **Gestão Financeira**: Sistema completo de controle de pagamentos, incluindo:
  - Faturas mensais de assinatura
  - Cobranças de serviços adicionais
  - Controle de inadimplência
  - Relatórios financeiros por unidade
  - Previsão de receita

### Regras de Negócio Identificadas

1. **Cliente e Assinatura**:
   - Um cliente pode ter apenas uma assinatura ativa por vez
   - Clientes pessoa jurídica podem ter múltiplos usuários vinculados
   - Assinaturas possuem período de carência de 30 dias para cancelamento
   - Renovação automática de assinaturas com 15 dias de antecedência

2. **Reservas**:
   - Reservas de salas têm duração mínima de 1 hora e máxima de 8 horas
   - Não pode haver sobreposição de reservas para o mesmo espaço
   - Clientes podem cancelar reservas com até 24h de antecedência sem custo
   - Reservas podem ser feitas com até 60 dias de antecedência

3. **Controle de Acesso**:
   - Registro obrigatório de entrada e saída em todas as unidades
   - Acesso permitido apenas durante horário de funcionamento da unidade
   - Clientes com assinatura inativa não podem acessar as unidades
   - Limite de ocupação de 80% da capacidade por questões de segurança

4. **Pagamentos**:
   - Faturas geradas automaticamente todo dia 1º de cada mês
   - Prazo de vencimento de 10 dias após emissão
   - Juros de 2% ao mês sobre valores em atraso
   - Assinatura suspensa após 15 dias de inadimplência

5. **Serviços Adicionais**:
   - Cobrados separadamente da mensalidade
   - Faturamento consolidado mensal
   - Alguns serviços têm quantidade limitada por plano
   - Serviços podem ter preços diferenciados por unidade

### Objetivos do Sistema

O banco de dados deve suportar:
- Gestão eficiente de múltiplas unidades simultâneas
- Controle preciso de ocupação e disponibilidade
- Geração automatizada de relatórios gerenciais e financeiros
- Histórico completo de todas as transações e acessos
- Escalabilidade para crescimento da rede
- Segurança e integridade dos dados financeiros e pessoais
- Performance otimizada para consultas em tempo real

## Estrutura do Repositório

```
/
├── README.md
├── 01-database-creation.sql
├── 02-data-insertion.sql
├── 03-views.sql
├── 04-functions.sql
├── 05-triggers.sql
├── 06-performance-optimization.md
├── 07-backup-security-strategy.md
└── 08-data-warehouse.md
```

## Componentes do Projeto

### 1. Script de Criação do Banco de Dados (01-database-creation.sql)
Contém a criação de todas as tabelas, chaves primárias, chaves estrangeiras e constraints.

### 2. Script de Inserção de Dados (02-data-insertion.sql)
Popula todas as tabelas com dados de exemplo realistas.

### 3. Views (03-views.sql)
5 views implementadas para consultas específicas do negócio.

### 4. Functions (04-functions.sql)
5 funções reutilizáveis para operações complexas.

### 5. Triggers (05-triggers.sql)
5 triggers para automatização de regras de negócio.

### 6. Estratégia de Otimização de Performance (06-performance-optimization.md)
Documento técnico com estratégias de indexação e otimização.

### 7. Estratégia de Backup e Segurança (07-backup-security-strategy.md)
Plano completo de backup e políticas de segurança.

### 8. Modelagem Data Warehouse (08-data-warehouse.md)
Proposta de DW com 5 tipos de consultas analíticas.

## Como Executar

### Pré-requisitos
- MySQL 8.0 ou superior
- Acesso com privilégios de criação de banco de dados

### Passo a Passo

1. **Criar o banco de dados e tabelas**:
```bash
mysql -u root -p < 01-database-creation.sql
```

2. **Inserir dados de exemplo**:
```bash
mysql -u root -p coworking_db < 02-data-insertion.sql
```

3. **Criar views**:
```bash
mysql -u root -p coworking_db < 03-views.sql
```

4. **Criar functions**:
```bash
mysql -u root -p coworking_db < 04-functions.sql
```

5. **Criar triggers**:
```bash
mysql -u root -p coworking_db < 05-triggers.sql
```

## Consultas de Teste

Após executar todos os scripts, você pode testar o sistema com as seguintes consultas:

```sql
-- Ver todas as assinaturas ativas
SELECT * FROM vw_assinaturas_ativas;

-- Consultar ocupação de uma unidade
SELECT * FROM vw_ocupacao_unidades WHERE unidade_id = 1;

-- Listar próximas reservas
SELECT * FROM vw_reservas_proximas;

-- Verificar receita do mês
SELECT * FROM vw_receita_mensal WHERE mes = MONTH(CURRENT_DATE);

-- Calcular valor total de uma fatura
SELECT calcular_total_fatura(1);
```