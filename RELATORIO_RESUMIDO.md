# Relatório Técnico Resumido - Banco de Dados Clínica Veterinária

## 📋 Visão Geral

Sistema de banco de dados relacional para gestão completa de clínica veterinária, implementado em MySQL/InnoDB com **15 tabelas** organizadas em **6 módulos funcionais**.

---

## 🏗️ Arquitetura

### Módulos do Sistema

| Módulo | Tabelas | Finalidade |
|--------|---------|------------|
| **Cadastros** | `tutor`, `veterinario`, `animal` | Gestão de pessoas e pets |
| **Agendamento** | `agendamento` | Controle de consultas |
| **Clínico** | `prontuario`, `solicitacao_exame`, `resultado_exame`, `procedimento_cirurgico` | Atendimento médico |
| **Internação** | `leito`, `internacao`, `observacao_internacao` | Controle de internações |
| **Estoque** | `medicamento`, `movimentacao_estoque` | Gestão de medicamentos |
| **Financeiro** | `recibo`, `item_recibo` | Faturamento |

### Estatísticas

- **15 tabelas** relacionadas
- **17 Foreign Keys** garantindo integridade
- **35+ índices** para performance
- **7 CHECK constraints** para validação

---

## 📐 Normalização

### ✅ Terceira Forma Normal (3FN)

**Implementação completa** eliminando redundâncias e dependências transitivas:

```sql
-- Dados do tutor centralizados (não duplicados em animal)
tutor: id_tutor, nome_completo, cpf, telefone

-- Animal referencia tutor via FK
animal: id_animal, id_tutor (FK), nome, especie
```

**Benefícios**:
- Sem redundância de dados
- Cada informação tem um único local
- Facilidade de manutenção

### 📊 Desnormalização Controlada

**Tabela `item_recibo`** armazena `valor_unitario` historicamente:

```sql
valor_unitario DECIMAL(10,2) NOT NULL  -- Valor no momento da venda
```

**Justificativa**: Auditoria fiscal e imutabilidade de documentos financeiros.

---

## 🔗 Relacionamentos

### Principais Relacionamentos (1:N)

```
tutor (1) ─────→ animal (N)
tutor (1) ─────→ recibo (N)
animal (1) ────→ prontuario (N)
animal (1) ────→ internacao (N)
veterinario (1) → prontuario (N)
leito (1) ─────→ internacao (N)
medicamento (1) → movimentacao_estoque (N)
recibo (1) ────→ item_recibo (N)
```

### Padrão de Nomenclatura

Todas as FKs seguem: `fk_<tabela>_<referencia>`

```sql
fk_animal_tutor
fk_prontuario_veterinario
fk_internacao_leito
```

---

## 🛡️ Integridade e Validação

### Constraints Implementadas

**CHECK Constraints** (7 validações):
```sql
sexo CHECK (sexo IN ('M', 'F'))
status CHECK (status IN ('AGENDADO', 'CONFIRMADO', 'REALIZADO', 'CANCELADO'))
tipo_movimentacao CHECK (tipo_movimentacao IN ('ENTRADA', 'SAIDA'))
forma_pagamento CHECK (forma_pagamento IN ('DINHEIRO', 'CARTAO_DEBITO', 'CARTAO_CREDITO', 'PIX', 'BOLETO'))
```

**UNIQUE Constraints** (3 unicidades):
```sql
cpf VARCHAR(14) NOT NULL UNIQUE
crmv VARCHAR(20) NOT NULL UNIQUE
identificador VARCHAR(20) NOT NULL UNIQUE
```

**NOT NULL**: ~40 campos essenciais protegidos

**DEFAULT Values**: 8 campos com valores padrão inteligentes

---

## 🔄 Propriedades ACID

| Propriedade | Status | Implementação |
|-------------|--------|---------------|
| **Atomicidade** | ✅ | InnoDB garante transações indivisíveis |
| **Consistência** | ✅ | Constraints + FKs validam regras de negócio |
| **Isolamento** | ✅ | REPEATABLE READ (padrão MySQL) |
| **Durabilidade** | ✅ | Redo logs garantem persistência |

---

## 📊 Técnicas SQL Avançadas

### Queries dos Relatórios

**INNER JOIN múltiplo** (Relatório 1):
```sql
FROM agendamento a
INNER JOIN animal an ON a.id_animal = an.id_animal
INNER JOIN tutor t ON a.id_tutor = t.id_tutor
WHERE a.data_agendamento = CURDATE()
```

**UNION ALL** (Relatório 3):
```sql
SELECT ... FROM prontuario  -- Consultas
UNION ALL
SELECT ... FROM procedimento_cirurgico  -- Cirurgias
```

**Subqueries correlacionadas** (Relatório 4):
```sql
(SELECT SUM(r.valor_total) 
 FROM recibo r 
 WHERE r.id_tutor = t.id_tutor 
   AND r.status_pagamento = 'PAGO'
   AND r.data_emissao >= i.data_entrada) AS 'Valores Pagos'
```

**Agregações com GROUP BY**:
```sql
SELECT v.nome, COUNT(DISTINCT p.id_prontuario) AS 'Total de Consultas'
FROM veterinario v
LEFT JOIN prontuario p ON v.id_veterinario = p.id_veterinario
GROUP BY v.id_veterinario
```

---

## 🎯 Padrões de Design

### ✅ Implementados

**Padrão de Auditoria**:
```sql
data_movimentacao DATETIME NOT NULL
responsavel VARCHAR(100) NOT NULL
```

**Padrão de Workflow**:
```
AGENDADO → CONFIRMADO → REALIZADO
PENDENTE → PAGO
SOLICITADO → EM_ANDAMENTO → CONCLUIDO
```

**Padrão de Histórico**:
- `observacao_internacao`: evolução diária
- `movimentacao_estoque`: rastreamento completo

**Tabela Associativa**:
- `item_recibo`: conecta recibos e medicamentos (N:M)

---

## 📈 Métricas Finais

| Categoria | Valor |
|-----------|-------|
| Tabelas | 15 |
| Foreign Keys | 17 |
| Relacionamentos 1:N | 13 |
| CHECK Constraints | 7 |
| UNIQUE Constraints | 3 |
| Campos NOT NULL | ~40 |
| Índices Automáticos | 35+ |
| Relatórios SQL | 4 |

---

## 🏆 Conclusão

### Pontos Fortes

✅ **Normalização completa** (3FN) com desnormalização justificada  
✅ **Integridade referencial** garantida por 17 FKs  
✅ **Validação em múltiplas camadas** (tipo, CHECK, NOT NULL, UNIQUE)  
✅ **ACID completo** para confiabilidade transacional  
✅ **Queries avançadas** com técnicas otimizadas  
✅ **Modularidade** com separação clara de responsabilidades  
✅ **Auditoria** com rastreamento de movimentações  

### Princípios Aplicados

- **Normalização**: Dados organizados sem redundância
- **Integridade Referencial**: Relacionamentos protegidos
- **Validação de Domínio**: Apenas valores válidos aceitos
- **Single Source of Truth**: Cada dado tem uma tabela mestre
- **Separation of Concerns**: 6 módulos funcionais distintos

---

**Sistema robusto, escalável e preparado para uso em produção.**
