# Roteiro de Apresentação - Banco de Dados Clínica Veterinária
## Duração: 20 minutos

---

## 🎯 Objetivo da Apresentação

Demonstrar o domínio de conceitos teóricos de banco de dados (normalização, foreign keys, ACID, SQL avançado) aplicados em um projeto prático de clínica veterinária.

---

## ⏱️ Estrutura da Apresentação

### 1️⃣ INTRODUÇÃO (2 minutos)

**O que apresentar:**
- Nome do projeto: Sistema de Gestão de Clínica Veterinária
- Contexto: Banco de dados relacional MySQL/InnoDB
- Números gerais: 15 tabelas, 6 módulos funcionais

**Slide/Fala:**
> "Vou apresentar um banco de dados completo para gestão de clínica veterinária, demonstrando a aplicação prática de conceitos como normalização, integridade referencial e propriedades ACID. O sistema possui 15 tabelas organizadas em 6 módulos: Cadastros, Agendamento, Clínico, Internação, Estoque e Financeiro."

**Material de apoio:**
- Diagrama ER (arquivo `Diagrama-txt.sql`)
- Mostrar visão geral dos 6 módulos

---

### 2️⃣ ARQUITETURA E MÓDULOS (3 minutos)

**O que apresentar:**
- Visão dos 6 módulos funcionais
- Explicar separação de responsabilidades
- Destacar principais tabelas de cada módulo

**Slide/Fala:**
> "O sistema segue o princípio de Separation of Concerns com 6 módulos:
> - **Cadastros**: tutores, animais e veterinários
> - **Agendamento**: controle de consultas
> - **Clínico**: prontuários, exames e cirurgias
> - **Internação**: leitos e acompanhamento diário
> - **Estoque**: medicamentos e movimentações
> - **Financeiro**: recibos e itens de cobrança"

**Material de apoio:**
- Mostrar tabela de módulos do relatório resumido
- Destacar interdependência entre módulos

---

### 3️⃣ NORMALIZAÇÃO (4 minutos)

**O que apresentar:**
- Conceito de normalização (1FN → 2FN → 3FN)
- Demonstrar 3FN com exemplo prático
- Explicar desnormalização controlada em `item_recibo`

**Slide/Fala:**
> "O banco está completamente normalizado em Terceira Forma Normal (3FN):
> 
> **1FN**: Todos os valores são atômicos, cada coluna tem tipo definido, todas as tabelas têm PK.
> 
> **2FN**: Não há dependências parciais - como usamos PKs simples (AUTO_INCREMENT), todos os atributos dependem da PK completa.
> 
> **3FN**: Eliminamos dependências transitivas. Por exemplo, a tabela `animal` não armazena dados do tutor (nome, telefone) - apenas a FK `id_tutor`. Isso evita a dependência: id_animal → id_tutor → nome_tutor."

**Exemplo prático:**
```sql
-- CORRETO (3FN)
animal: id_animal, id_tutor (FK), nome, especie
tutor: id_tutor, nome_completo, telefone

-- INCORRETO (violaria 3FN)
animal: id_animal, id_tutor, nome_tutor, telefone_tutor
```

**Desnormalização:**
> "Há uma desnormalização intencional em `item_recibo`, que armazena `valor_unitario` historicamente. Isso é justificado para auditoria fiscal - recibos são documentos imutáveis por lei, e o preço deve refletir o momento da venda, não o preço atual do medicamento."

**Tempo sugerido:**
- 2 min: Explicar 1FN, 2FN, 3FN
- 2 min: Exemplo prático e desnormalização

---

### 4️⃣ FOREIGN KEYS E INTEGRIDADE REFERENCIAL (4 minutos)

**O que apresentar:**
- 17 Foreign Keys no sistema
- Padrão de nomenclatura
- Estratégia de implementação em 2 fases
- Exemplo de relacionamento 1:N

**Slide/Fala:**
> "O sistema possui 17 Foreign Keys garantindo integridade referencial. Seguimos uma nomenclatura consistente: `fk_<tabela>_<referencia>`.
> 
> Exemplo: `fk_animal_tutor` conecta a tabela `animal` à tabela `tutor`.
> 
> **Estratégia de implementação em 2 fases:**
> 1. Criamos todas as tabelas sem FKs
> 2. Depois adicionamos as FKs via ALTER TABLE
> 
> Isso evita problemas de ordem de criação e facilita manutenção."

**Demonstrar código:**
```sql
-- Fase 1: Criação da tabela
CREATE TABLE animal (
    id_animal INT PRIMARY KEY AUTO_INCREMENT,
    id_tutor INT NOT NULL,
    nome VARCHAR(100) NOT NULL
);

-- Fase 2: Adição da FK
ALTER TABLE animal
ADD CONSTRAINT fk_animal_tutor 
FOREIGN KEY (id_tutor) REFERENCES tutor(id_tutor);
```

**Benefício das FKs:**
> "As FKs impedem inconsistências como:
> - Animal sem tutor válido
> - Agendamento para pet inexistente
> - Movimentação de medicamento que não existe"

**Tempo sugerido:**
- 2 min: Conceito e nomenclatura
- 2 min: Código e benefícios

---

### 5️⃣ CONSTRAINTS E VALIDAÇÃO (3 minutos)

**O que apresentar:**
- CHECK constraints (validação de domínio)
- UNIQUE constraints (unicidade de negócio)
- NOT NULL (obrigatoriedade)
- DEFAULT values

**Slide/Fala:**
> "O sistema implementa validação em múltiplas camadas:
> 
> **CHECK Constraints** validam domínios:
> - Sexo só aceita 'M' ou 'F'
> - Status de agendamento: AGENDADO, CONFIRMADO, REALIZADO, CANCELADO
> - Forma de pagamento: DINHEIRO, CARTAO, PIX, BOLETO
> 
> **UNIQUE Constraints** impedem duplicatas:
> - CPF único por tutor
> - CRMV único por veterinário
> - Identificador único por leito
> 
> **NOT NULL** garante dados essenciais em ~40 campos."

**Exemplo prático:**
```sql
sexo CHAR(1) CHECK (sexo IN ('M', 'F'))
cpf VARCHAR(14) NOT NULL UNIQUE
status VARCHAR(20) DEFAULT 'PENDENTE'
```

**Tempo sugerido:**
- 1,5 min: Explicar tipos de constraints
- 1,5 min: Exemplos práticos

---

### 6️⃣ PROPRIEDADES ACID (3 minutos)

**O que apresentar:**
- Atomicidade, Consistência, Isolamento, Durabilidade
- Como cada propriedade é garantida no sistema

**Slide/Fala:**
> "O sistema garante as 4 propriedades ACID:
> 
> **Atomicidade**: Transações são indivisíveis. Exemplo: criar recibo + múltiplos itens deve ser tudo ou nada.
> 
> **Consistência**: Constraints garantem que o banco sempre está em estado válido. Por exemplo, FKs impedem animais órfãos, CHECK constraints bloqueiam valores inválidos.
> 
> **Isolamento**: MySQL InnoDB usa REPEATABLE READ por padrão, prevenindo leituras não repetíveis em transações concorrentes.
> 
> **Durabilidade**: Uma vez confirmada (COMMIT), a transação persiste mesmo com queda de energia, graças aos redo logs do InnoDB."

**Exemplo de uso transacional:**
```sql
START TRANSACTION;
INSERT INTO recibo (...) VALUES (...);
INSERT INTO item_recibo (...) VALUES (...);
INSERT INTO item_recibo (...) VALUES (...);
COMMIT;  -- Tudo ou nada
```

**Tempo sugerido:**
- 2 min: Explicar as 4 propriedades
- 1 min: Exemplo prático

---

### 7️⃣ SQL AVANÇADO (RELATÓRIOS) (2 minutos)

**O que apresentar:**
- Demonstrar técnicas avançadas nos 4 relatórios
- INNER JOIN, UNION ALL, Subqueries, Agregações

**Slide/Fala:**
> "Os relatórios demonstram técnicas avançadas de SQL:
> 
> **INNER JOIN múltiplo** para combinar dados de várias tabelas.
> 
> **UNION ALL** para unificar consultas e cirurgias do mesmo veterinário.
> 
> **Subqueries correlacionadas** para calcular valores pagos e pendentes por internação.
> 
> **Agregações com GROUP BY** para totalizar atendimentos por veterinário."

**Mostrar exemplo de query complexa:**
```sql
-- Relatório: Valores de internação
SELECT 
    i.id_internacao,
    an.nome,
    (SELECT SUM(r.valor_total) 
     FROM recibo r 
     WHERE r.id_tutor = t.id_tutor 
       AND r.status_pagamento = 'PAGO') AS 'Valores Pagos'
FROM internacao i
INNER JOIN animal an ON i.id_animal = an.id_animal
INNER JOIN tutor t ON an.id_tutor = t.id_tutor;
```

**Tempo sugerido:**
- 1 min: Listar técnicas
- 1 min: Mostrar código

---

### 8️⃣ CONCLUSÃO (1 minuto)

**O que apresentar:**
- Resumo dos pontos fortes
- Métricas finais
- Mensagem de encerramento

**Slide/Fala:**
> "Em resumo, o sistema demonstra:
> - ✅ Normalização completa em 3FN
> - ✅ 17 Foreign Keys garantindo integridade
> - ✅ Validação em múltiplas camadas
> - ✅ Propriedades ACID completas
> - ✅ SQL avançado com queries complexas
> 
> Um banco de dados robusto, escalável e preparado para produção, aplicando todos os conceitos teóricos fundamentais de bancos de dados relacionais."

---

## 📊 Slides Recomendados

### Slide 1: Título
- Título do projeto
- Seu nome
- Data

### Slide 2: Visão Geral
- 15 tabelas, 6 módulos
- Diagrama ER resumido

### Slide 3: Módulos Funcionais
- Tabela com os 6 módulos
- Responsabilidades de cada um

### Slide 4: Normalização - Conceitos
- 1FN, 2FN, 3FN explicados

### Slide 5: Normalização - Exemplo Prático
- Código mostrando 3FN em `animal` e `tutor`

### Slide 6: Foreign Keys
- Estratégia de 2 fases
- Código de exemplo

### Slide 7: Constraints
- CHECK, UNIQUE, NOT NULL
- Exemplos de validação

### Slide 8: ACID
- As 4 propriedades explicadas
- Exemplo transacional

### Slide 9: SQL Avançado
- Técnicas utilizadas
- Query complexa de exemplo

### Slide 10: Conclusão
- Métricas finais
- Pontos fortes

---

## 💡 Dicas de Apresentação

### Preparação
- ✅ Ensaie o roteiro pelo menos 2 vezes
- ✅ Tenha o código SQL aberto para demonstrações
- ✅ Prepare o diagrama ER em tamanho legível
- ✅ Teste o tempo de cada seção

### Durante a Apresentação
- 🗣️ Fale com claridade e confiança
- 👁️ Mantenha contato visual com a audiência
- 🎯 Use exemplos práticos e código real
- ⏰ Controle o tempo - use cronômetro
- ❓ Reserve 1-2 minutos para perguntas ao final

### Possíveis Perguntas
1. **"Por que não usar soft delete?"**
   - Resposta: Depende dos requisitos. Não implementamos para simplicidade, mas seria adicionado com campo `deleted_at` se necessário.

2. **"Como garantir que não haja dois agendamentos no mesmo horário?"**
   - Resposta: Poderia adicionar constraint UNIQUE composta em (data_agendamento, hora_agendamento) ou validação na aplicação.

3. **"O banco está preparado para múltiplas clínicas?"**
   - Resposta: Atualmente não (single-tenant). Para multi-tenant, adicionaríamos tabela `clinica` e FK em todas as tabelas principais.

4. **"Por que usar DECIMAL e não FLOAT para valores monetários?"**
   - Resposta: DECIMAL garante precisão exata, sem erros de arredondamento binário do FLOAT.

---

## ✅ Checklist Pré-Apresentação

- [ ] Slides prontos (10 slides)
- [ ] Código SQL acessível
- [ ] Diagrama ER impresso/projetável
- [ ] Cronômetro configurado
- [ ] Ensaio realizado (pelo menos 2x)
- [ ] Possíveis perguntas revisadas
- [ ] Backup dos arquivos em pendrive/nuvem

---

**Boa apresentação! 🎤📊**
