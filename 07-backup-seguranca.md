# Estratégia de Backup e Segurança

## Introdução

Este documento descreve as estratégias de backup e segurança implementadas para proteger os dados do sistema de coworkings.

## Estratégia de Backup

### Tipos de Backup

**1. Backup Completo (Full Backup)**
- Frequência: Diariamente às 02:00
- Retenção: 30 dias no servidor local
- Destino: Pasta `/backups/coworking/` e nuvem (AWS S3 ou similar)

```bash
#!/bin/bash
# Script de backup completo
DATE=$(date +%Y%m%d)
mysqldump --user=root --password coworking_db > backup_$DATE.sql
gzip backup_$DATE.sql
```

**2. Backup Incremental**
- Frequência: A cada 6 horas
- Retenção: 7 dias
- Método: Binary logs do MySQL

```sql
FLUSH LOGS;
```

### Procedimento de Restauração

**Restaurar backup completo:**
```bash
gunzip < backup_20240622.sql.gz | mysql -u root -p coworking_db
```

**Restaurar até um ponto específico no tempo:**
```bash
mysqlbinlog --stop-datetime="2024-06-22 15:00:00" mysql-bin.* | mysql -u root -p
```

### Testes de Backup

- **Mensal**: Testar restauração completa em ambiente de teste
- **Trimestral**: Simular cenário de disaster recovery

## Estratégia de Segurança

### Controle de Acesso

**Criação de usuários com privilégios específicos:**

```sql
-- Usuário administrador (apenas para DBA)
CREATE USER 'admin_cowork'@'localhost' IDENTIFIED BY 'SenhaForte123!';
GRANT ALL PRIVILEGES ON coworking_db.* TO 'admin_cowork'@'localhost';

-- Usuário da aplicação (leitura e escrita limitada)
CREATE USER 'app_cowork'@'%' IDENTIFIED BY 'AppSenha456!';
GRANT SELECT, INSERT, UPDATE ON coworking_db.* TO 'app_cowork'@'%';

-- Usuário apenas leitura (para relatórios)
CREATE USER 'relatorio_cowork'@'%' IDENTIFIED BY 'RelSenha789!';
GRANT SELECT ON coworking_db.* TO 'relatorio_cowork'@'%';

FLUSH PRIVILEGES;
```

### Tabela de Permissões

| Usuário | SELECT | INSERT | UPDATE | DELETE | Uso |
|---------|--------|--------|--------|--------|-----|
| admin_cowork | ✓ | ✓ | ✓ | ✓ | Administração |
| app_cowork | ✓ | ✓ | ✓ | ✗ | Aplicação |
| relatorio_cowork | ✓ | ✗ | ✗ | ✗ | Relatórios |

### Auditoria

O sistema possui uma tabela de auditoria que registra:
- Alterações em dados de clientes
- Exclusões de registros importantes
- Tentativas de acesso não autorizado

```sql
SELECT * FROM auditoria 
WHERE tabela = 'clientes' 
ORDER BY created_at DESC 
LIMIT 10;
```

### Proteção de Dados (LGPD)

**Anonimização de dados de cliente:**
```sql
-- Procedure para anonimizar dados conforme LGPD
DELIMITER $$
CREATE PROCEDURE anonimizar_cliente(IN p_cliente_id INT)
BEGIN
    UPDATE clientes
    SET nome_completo = CONCAT('Cliente Anonimizado ', p_cliente_id),
        cpf_cnpj = '000.000.000-00',
        email = CONCAT('anonimo', p_cliente_id, '@deleted.com'),
        telefone = '(00) 00000-0000',
        ativo = FALSE
    WHERE cliente_id = p_cliente_id;
END$$
DELIMITER ;
```

**Exportar dados de cliente (portabilidade):**
```sql
-- Exportar todos os dados de um cliente
SELECT 'DADOS CADASTRAIS' AS tipo;
SELECT * FROM clientes WHERE cliente_id = 1;

SELECT 'ASSINATURAS' AS tipo;
SELECT * FROM assinaturas WHERE cliente_id = 1;

SELECT 'FATURAS' AS tipo;
SELECT f.* FROM faturas f
JOIN assinaturas a ON f.assinatura_id = a.assinatura_id
WHERE a.cliente_id = 1;
```

### Prevenção de Ataques

**1. SQL Injection - Usar prepared statements:**
```python
# Correto
cursor.execute("SELECT * FROM clientes WHERE cpf_cnpj = %s", (cpf,))

# Errado - vulnerável
cursor.execute(f"SELECT * FROM clientes WHERE cpf_cnpj = '{cpf}'")
```

**2. Limitar tentativas de acesso:**
- Bloquear IP após 5 tentativas falhas
- Implementar CAPTCHA após 3 tentativas

**3. Criptografia:**
- Usar SSL/TLS para conexões com banco
- Criptografar backups antes de enviar para nuvem

## Plano de Contingência

### Em caso de perda de dados:

1. **Avaliar a extensão do problema**
2. **Restaurar último backup completo**
3. **Aplicar backups incrementais**
4. **Validar integridade dos dados**
5. **Notificar stakeholders**

### Em caso de acesso não autorizado:

1. **Bloquear acesso imediatamente**
2. **Trocar senhas de todos os usuários**
3. **Analisar logs de auditoria**
4. **Identificar dados comprometidos**
5. **Notificar clientes afetados (LGPD)**

## Checklist de Segurança

### Diário
- [ ] Verificar se backups foram executados
- [ ] Revisar logs de erro

### Semanal
- [ ] Analisar tabela de auditoria
- [ ] Verificar usuários ativos

### Mensal
- [ ] Testar restauração de backup
- [ ] Revisar permissões de usuários
- [ ] Atualizar senhas

## Conclusão

A estratégia implementada garante:
- Backups regulares e testados
- Controle de acesso por níveis
- Auditoria de operações críticas
- Conformidade com LGPD
- Plano de resposta a incidentes

O sistema está protegido contra perda de dados e acessos não autorizados.