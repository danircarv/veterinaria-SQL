# Relatório Técnico: Análise do Banco de Dados - Clínica Veterinária

## Sumário Executivo

Este relatório apresenta uma análise técnica completa do banco de dados da clínica veterinária, identificando e explicando os padrões, princípios e módulos SQL implementados. O banco de dados foi projetado para gerenciar informações de tutores, animais, agendamentos, prontuários, internações, medicamentos e finanças de uma clínica veterinária, seguindo boas práticas de design de banco de dados relacional.

---

## 1. Visão Geral da Arquitetura

### 1.1 Estrutura do Banco de Dados

O banco de dados `clinica_veterinaria` é composto por **15 tabelas** organizadas em módulos funcionais:

- **Módulo de Cadastros**: `tutor`, `veterinario`, `animal`
- **Módulo de Agendamento**: `agendamento`
- **Módulo Clínico**: `prontuario`, `solicitacao_exame`, `resultado_exame`, `procedimento_cirurgico`
- **Módulo de Internação**: `leito`, `internacao`, `observacao_internacao`
- **Módulo de Estoque**: `medicamento`, `movimentacao_estoque`
- **Módulo Financeiro**: `recibo`, `item_recibo`

### 1.2 Diagrama Entidade-Relacionamento

O banco utiliza um modelo relacional com **17 relacionamentos** principais entre as entidades, onde:

- Tutores possuem múltiplos animais (1:N)
- Animais têm múltiplos prontuários e agendamentos (1:N)
- Veterinários realizam consultas e procedimentos (1:N)
- Internações ocupam leitos e têm observações (1:N)
- Recibos contêm múltiplos itens (1:N)

---

## 2. Análise de Normalização

### 2.1 Primeira Forma Normal (1FN)

✅ **IMPLEMENTADA CORRETAMENTE**

Todas as tabelas atendem aos requisitos da 1FN:

1. **Valores Atômicos**: Cada coluna contém valores indivisíveis
   - Exemplo: `telefone` armazena apenas um número por registro
   - `cpf` armazena valor único por tutor
   
2. **Domínios Consistentes**: Cada coluna tem um tipo de dado definido
   ```sql
   nome_completo VARCHAR(200) NOT NULL
   idade INT
   peso DECIMAL(6,2)
   ```

3. **Chaves Primárias Únicas**: Todas as tabelas possuem `PRIMARY KEY AUTO_INCREMENT`
   ```sql
   id_tutor INT PRIMARY KEY AUTO_INCREMENT
   id_animal INT PRIMARY KEY AUTO_INCREMENT
   ```

4. **Nenhum Grupo Repetitivo**: Não há colunas como `telefone1`, `telefone2`, etc.

### 2.2 Segunda Forma Normal (2FN)

✅ **IMPLEMENTADA CORRETAMENTE**

Todas as tabelas atendem aos requisitos da 2FN:

1. **Dependência Funcional Total**: Todos os atributos não-chave dependem completamente da chave primária

Exemplo na tabela `animal`:
```sql
CREATE TABLE animal (
    id_animal INT PRIMARY KEY AUTO_INCREMENT,  -- Chave primária
    id_tutor INT NOT NULL,                      -- FK, não atributo descritivo
    nome VARCHAR(100) NOT NULL,                 -- Depende de id_animal
    especie VARCHAR(50) NOT NULL,               -- Depende de id_animal
    raca VARCHAR(100),                          -- Depende de id_animal
    peso DECIMAL(6,2)                           -- Depende de id_animal
);
```

2. **Sem Dependências Parciais**: Como todas as chaves primárias são simples (não compostas), não há possibilidade de dependências parciais

### 2.3 Terceira Forma Normal (3FN)

✅ **IMPLEMENTADA CORRETAMENTE**

O banco está em 3FN pois elimina dependências transitivas:

**Exemplo de boa separação**:
- A tabela `animal` **não** armazena dados do tutor (como nome ou telefone)
- Em vez disso, usa `id_tutor` como FK, eliminando redundância
- Dados do tutor estão centralizados na tabela `tutor`

```sql
-- animal NÃO armazena nome_tutor, telefone_tutor
-- Isso evitaria dependência transitiva: id_animal → id_tutor → nome_tutor
CREATE TABLE animal (
    id_animal INT PRIMARY KEY AUTO_INCREMENT,
    id_tutor INT NOT NULL,  -- Apenas a FK
    nome VARCHAR(100) NOT NULL
);

-- Dados do tutor ficam na tabela apropriada
CREATE TABLE tutor (
    id_tutor INT PRIMARY KEY AUTO_INCREMENT,
    nome_completo VARCHAR(200) NOT NULL,
    telefone VARCHAR(20) NOT NULL
);
```

**Outro exemplo**: `procedimento_cirurgico`
- Armazena `id_veterinario` (FK) e `id_prontuario` (FK)
- **Não** armazena `id_animal` diretamente, pois isso seria transitivo via `prontuario`
- A relação `id_procedimento → id_animal` é obtida navegando: `procedimento → prontuario → animal`

### 2.4 Forma Normal de Boyce-Codd (BCNF)

✅ **IMPLEMENTADA CORRETAMENTE**

O banco atende à BCNF pois:
- Todas as dependências funcionais têm superchaves à esquerda
- Não há anomalias de atualização, inserção ou exclusão causadas por dependências

### 2.5 Desnormalização Intencional

📊 **IDENTIFICADA NA TABELA `item_recibo`**

A tabela `item_recibo` apresenta uma desnormalização controlada e justificada:

```sql
CREATE TABLE item_recibo (
    id_item INT PRIMARY KEY AUTO_INCREMENT,
    id_recibo INT NOT NULL,
    descricao_servico VARCHAR(300) NOT NULL,
    id_medicamento INT,                        -- FK opcional
    quantidade INT DEFAULT 1,
    valor_unitario DECIMAL(10,2) NOT NULL,     -- Desnormalizado
    valor_total DECIMAL(10,2) NOT NULL         -- Calculado (qtd × valor_unit)
);
```

**Justificativa técnica**:
1. **Auditoria Financeira**: Preserva o valor histórico do item no momento da venda
2. **Imutabilidade de Recibos**: Mesmo que o preço do medicamento mude na tabela `medicamento`, o recibo mantém o valor correto
3. **Performance de Relatórios**: Evita recalcular valores em queries complexas
4. **Requisitos Fiscais**: Documentos fiscais são imutáveis por lei

**Consequência aceitável**: Redundância controlada entre `valor_unitario` em `item_recibo` e `valor_unitario` em `medicamento`.

---

## 3. Análise de Relacionamentos e Foreign Keys

### 3.1 Estratégia de Implementação

O banco utiliza uma abordagem em **duas fases** para criação:

**Fase 1**: Criação das tabelas sem FKs
```sql
-- Criação do Banco de Dados.sql
CREATE TABLE animal (
    id_animal INT PRIMARY KEY AUTO_INCREMENT,
    id_tutor INT NOT NULL,  -- FK declarada, mas não vinculada ainda
    nome VARCHAR(100) NOT NULL
);
```

**Fase 2**: Adição das FKs após todas as tabelas existirem
```sql
-- Criação das Foreign Keys.sql
ALTER TABLE animal
ADD CONSTRAINT fk_animal_tutor 
FOREIGN KEY (id_tutor) REFERENCES tutor(id_tutor);
```

**Vantagens desta abordagem**:
- Evita problemas de ordem de criação de tabelas
- Permite criar todas as estruturas antes de estabelecer vínculos
- Facilita manutenção e versionamento do schema

### 3.2 Nomenclatura de Constraints

✅ **PADRÃO CONSISTENTE**

Todas as FKs seguem a convenção: `fk_<tabela>_<entidade_referenciada>`

```sql
fk_animal_tutor              -- FK de animal para tutor
fk_agendamento_animal        -- FK de agendamento para animal
fk_prontuario_veterinario    -- FK de prontuario para veterinario
fk_internacao_leito          -- FK de internacao para leito
```

### 3.3 Tipos de Relacionamentos

#### 3.3.1 Relacionamento 1:N (Um para Muitos)

**Padrão mais comum no banco** (13 ocorrências):

```sql
-- TUTOR (1) → ANIMAL (N)
ALTER TABLE animal
ADD CONSTRAINT fk_animal_tutor 
FOREIGN KEY (id_tutor) REFERENCES tutor(id_tutor);

-- ANIMAL (1) → PRONTUARIO (N)
ALTER TABLE prontuario
ADD CONSTRAINT fk_prontuario_animal 
FOREIGN KEY (id_animal) REFERENCES animal(id_animal);

-- LEITO (1) → INTERNACAO (N)
ALTER TABLE internacao
ADD CONSTRAINT fk_internacao_leito 
FOREIGN KEY (id_leito) REFERENCES leito(id_leito);
```

#### 3.3.2 Relacionamento N:M (Muitos para Muitos)

**Identificado implicitamente via tabela associativa**:

A tabela `agendamento` atua como tabela associativa entre `tutor` e `animal`:

```sql
CREATE TABLE agendamento (
    id_agendamento INT PRIMARY KEY AUTO_INCREMENT,
    id_tutor INT NOT NULL,    -- FK para tutor
    id_animal INT NOT NULL,   -- FK para animal
    data_agendamento DATE NOT NULL,
    -- ... outros atributos do agendamento
);

ALTER TABLE agendamento
ADD CONSTRAINT fk_agendamento_tutor 
FOREIGN KEY (id_tutor) REFERENCES tutor(id_tutor);

ALTER TABLE agendamento
ADD CONSTRAINT fk_agendamento_animal 
FOREIGN KEY (id_animal) REFERENCES animal(id_animal);
```

**Observação**: Embora `agendamento` seja tecnicamente uma entidade própria (não apenas uma tabela associativa pura), ela conecta tutores e animais de forma N:M, já que:
- Um tutor pode ter múltiplos agendamentos
- Um animal pode ter múltiplos agendamentos
- Um agendamento pertence a um tutor e um animal

#### 3.3.3 Relacionamento 1:1 (Um para Um)

**Não identificado explicitamente**, mas há relacionamentos que poderiam ser 1:1 com constraints adicionais:

`internacao` e `leito` poderiam ter um relacionamento 1:1 se houvesse uma constraint `UNIQUE` em `id_leito` na tabela `internacao`, mas isso não foi implementado (permitindo histórico de internações no mesmo leito).

### 3.4 Foreign Keys Opcionais

📌 **IDENTIFICADO EM `item_recibo`**

```sql
CREATE TABLE item_recibo (
    id_item INT PRIMARY KEY AUTO_INCREMENT,
    id_recibo INT NOT NULL,
    descricao_servico VARCHAR(300) NOT NULL,
    id_medicamento INT,  -- FK OPCIONAL (permite NULL)
    quantidade INT DEFAULT 1,
    valor_unitario DECIMAL(10,2) NOT NULL,
    valor_total DECIMAL(10,2) NOT NULL
);

ALTER TABLE item_recibo
ADD CONSTRAINT fk_item_medicamento 
FOREIGN KEY (id_medicamento) REFERENCES medicamento(id_medicamento);
```

**Justificativa**:
- Permite itens de recibo que são **serviços** (consultas, cirurgias) e não medicamentos
- Medicamentos terão `id_medicamento` preenchido
- Serviços terão `id_medicamento = NULL`

**Exemplo de dado**:
```sql
-- Item de serviço (sem medicamento)
INSERT INTO item_recibo (id_recibo, descricao_servico, id_medicamento, quantidade, valor_unitario, valor_total) 
VALUES (1, 'Consulta veterinária', NULL, 1, 100.00, 100.00);

-- Item de medicamento
INSERT INTO item_recibo (id_recibo, descricao_servico, id_medicamento, quantidade, valor_unitario, valor_total) 
VALUES (1, 'Vacina V10', 1, 1, 80.00, 80.00);
```

### 3.5 Integridade Referencial

✅ **IMPLEMENTADA EM TODAS AS FKs**

**Total de Foreign Keys**: **17 constraints**

Detalhamento por tabela:

| Tabela | Quantidade de FKs | Referências |
|--------|-------------------|-------------|
| `animal` | 1 | `tutor` |
| `agendamento` | 2 | `tutor`, `animal` |
| `prontuario` | 2 | `animal`, `veterinario` |
| `solicitacao_exame` | 1 | `prontuario` |
| `resultado_exame` | 1 | `solicitacao_exame` |
| `procedimento_cirurgico` | 2 | `prontuario`, `veterinario` |
| `internacao` | 2 | `animal`, `leito` |
| `observacao_internacao` | 1 | `internacao` |
| `movimentacao_estoque` | 1 | `medicamento` |
| `recibo` | 1 | `tutor` |
| `item_recibo` | 2 | `recibo`, `medicamento` |

**Comportamento padrão** (não especificado explicitamente):
- `ON DELETE`: RESTRICT (comportamento padrão do MySQL)
- `ON UPDATE`: RESTRICT (comportamento padrão do MySQL)

Isso significa que o banco **protege contra exclusões e atualizações em cascata**, exigindo que dados dependentes sejam tratados manualmente.

### 3.6 Chaves Únicas (UNIQUE)

✅ **IMPLEMENTADAS PARA GARANTIR UNICIDADE DE DADOS DE NEGÓCIO**

```sql
-- Tabela tutor
cpf VARCHAR(14) NOT NULL UNIQUE  -- Cada CPF é único no sistema

-- Tabela veterinario
crmv VARCHAR(20) NOT NULL UNIQUE  -- Cada CRMV é único

-- Tabela leito
identificador VARCHAR(20) NOT NULL UNIQUE  -- Cada leito tem identificador único
```

**Propósito**: Garantir integridade de dados de negócio além da PK técnica (AUTO_INCREMENT).

---

## 4. Análise de Constraints e Validações

### 4.1 Constraints NOT NULL

✅ **APLICADAS ESTRATEGICAMENTE**

**Campos obrigatórios essenciais**:

```sql
-- Tutor: dados mínimos para cadastro
nome_completo VARCHAR(200) NOT NULL
cpf VARCHAR(14) NOT NULL
telefone VARCHAR(20) NOT NULL

-- Animal: dados mínimos para identificação
id_tutor INT NOT NULL
nome VARCHAR(100) NOT NULL
especie VARCHAR(50) NOT NULL

-- Agendamento: dados essenciais
id_tutor INT NOT NULL
id_animal INT NOT NULL
data_agendamento DATE NOT NULL
hora_agendamento TIME NOT NULL
```

**Campos opcionais** (permitem NULL):
```sql
-- Tutor
endereco VARCHAR(300)  -- Opcional, pode ser preenchido depois

-- Animal
raca VARCHAR(100)      -- Nem sempre conhecido (animais sem raça definida)
idade INT              -- Pode ser desconhecida
peso DECIMAL(6,2)      -- Pode ser medido posteriormente
```

### 4.2 Constraints CHECK

✅ **IMPLEMENTADAS PARA VALIDAÇÃO DE DOMÍNIO**

#### 4.2.1 Validação de Enumerações (ENUM via CHECK)

O banco utiliza `CHECK` constraints para simular tipos enumerados:

**Sexo do animal**:
```sql
sexo CHAR(1) CHECK (sexo IN ('M', 'F'))
```

**Status de agendamento**:
```sql
status VARCHAR(20) DEFAULT 'AGENDADO' 
CHECK (status IN ('AGENDADO', 'CONFIRMADO', 'REALIZADO', 'CANCELADO'))
```

**Status de solicitação de exame**:
```sql
status VARCHAR(20) DEFAULT 'SOLICITADO' 
CHECK (status IN ('SOLICITADO', 'EM_ANDAMENTO', 'CONCLUIDO'))
```

**Status de leito**:
```sql
status VARCHAR(20) DEFAULT 'DISPONIVEL' 
CHECK (status IN ('DISPONIVEL', 'OCUPADO', 'MANUTENCAO'))
```

**Tipo de movimentação de estoque**:
```sql
tipo_movimentacao VARCHAR(20) NOT NULL 
CHECK (tipo_movimentacao IN ('ENTRADA', 'SAIDA'))
```

**Forma de pagamento**:
```sql
forma_pagamento VARCHAR(30) 
CHECK (forma_pagamento IN ('DINHEIRO', 'CARTAO_DEBITO', 'CARTAO_CREDITO', 'PIX', 'BOLETO'))
```

**Status de pagamento**:
```sql
status_pagamento VARCHAR(20) DEFAULT 'PENDENTE' 
CHECK (status_pagamento IN ('PENDENTE', 'PAGO', 'CANCELADO'))
```

**Vantagens desta abordagem**:
- ✅ Validação no nível do banco de dados
- ✅ Garante consistência independente da aplicação
- ✅ Impede valores inválidos

### 4.3 Constraints DEFAULT

✅ **UTILIZADAS PARA VALORES PADRÃO INTELIGENTES**

```sql
-- Auto-atribuição de valores comuns
status VARCHAR(20) DEFAULT 'AGENDADO'
status_pagamento VARCHAR(20) DEFAULT 'PENDENTE'
quantidade_estoque INT NOT NULL DEFAULT 0
quantidade INT DEFAULT 1
termo_consentimento BOOLEAN NOT NULL DEFAULT FALSE

-- Status inicial lógico de entidades
leito.status DEFAULT 'DISPONIVEL'
solicitacao_exame.status DEFAULT 'SOLICITADO'
```

**Benefício**: Reduz erros de inserção e simplifica código da aplicação.

### 4.4 Constraints AUTO_INCREMENT

✅ **APLICADAS EM TODAS AS PKs**

```sql
id_tutor INT PRIMARY KEY AUTO_INCREMENT
id_animal INT PRIMARY KEY AUTO_INCREMENT
id_agendamento INT PRIMARY KEY AUTO_INCREMENT
-- ... todas as 15 tabelas
```

**Vantagens**:
- ✅ Garantia de unicidade automática
- ✅ Não expõe dados de negócio sensíveis (como CPF) em URLs
- ✅ Performance em índices (inteiros sequenciais)

---

## 5. Análise de Propriedades ACID

### 5.1 Atomicidade (Atomicity)

✅ **GARANTIDA PELO MySQL/InnoDB**

**Definição**: Uma transação é uma unidade indivisível de trabalho. Ou todas as operações são executadas, ou nenhuma é.

**Identificação no projeto**:

Embora não haja transações explícitas no código SQL fornecido, o banco está preparado para operações atômicas. Exemplo de uso esperado:

```sql
-- Exemplo hipotético de uso transacional
START TRANSACTION;

-- Inserção de agendamento
INSERT INTO agendamento (id_tutor, id_animal, data_agendamento, hora_agendamento, motivo_consulta)
VALUES (1, 1, '2025-12-05', '10:00:00', 'Consulta de rotina');

-- Atualização de status do animal
UPDATE animal SET historico_medico = 'Agendamento criado em 2025-12-05'
WHERE id_animal = 1;

COMMIT;  -- Se algo falhar, ROLLBACK mantém consistência
```

**Casos que exigem atomicidade no sistema**:

1. **Criação de internação + atualização de status do leito**
   ```sql
   -- Ambas devem ocorrer juntas
   INSERT INTO internacao (...) VALUES (...);
   UPDATE leito SET status = 'OCUPADO' WHERE id_leito = X;
   ```

2. **Criação de recibo + múltiplos itens**
   ```sql
   INSERT INTO recibo (...) VALUES (...);
   INSERT INTO item_recibo (...) VALUES (...);  -- Item 1
   INSERT INTO item_recibo (...) VALUES (...);  -- Item 2
   INSERT INTO item_recibo (...) VALUES (...);  -- Item 3
   ```

3. **Movimentação de estoque + atualização de quantidade**
   ```sql
   INSERT INTO movimentacao_estoque (tipo_movimentacao, quantidade, ...) VALUES ('SAIDA', 10, ...);
   UPDATE medicamento SET quantidade_estoque = quantidade_estoque - 10 WHERE id_medicamento = X;
   ```

### 5.2 Consistência (Consistency)

✅ **GARANTIDA POR MÚLTIPLAS CAMADAS**

**Definição**: O banco deve sempre transicionar de um estado válido para outro estado válido.

**Mecanismos implementados**:

#### 5.2.1 Constraints Declarativas

```sql
-- Impede valores inválidos
CHECK (sexo IN ('M', 'F'))
CHECK (status IN ('AGENDADO', 'CONFIRMADO', 'REALIZADO', 'CANCELADO'))
NOT NULL em campos essenciais
UNIQUE em CPF, CRMV, identificador de leito
```

#### 5.2.2 Foreign Keys

```sql
-- Garante que relacionamentos sejam válidos
ALTER TABLE animal
ADD CONSTRAINT fk_animal_tutor 
FOREIGN KEY (id_tutor) REFERENCES tutor(id_tutor);
-- Impede animal órfão (tutor inexistente)
```

#### 5.2.3 Tipos de Dados

```sql
-- Valida formatos e ranges automaticamente
peso DECIMAL(6,2)           -- Máximo 9999.99
valor_total DECIMAL(10,2)   -- Precisão financeira
data_agendamento DATE       -- Formato YYYY-MM-DD válido
hora_agendamento TIME       -- Formato HH:MM:SS válido
```

#### 5.2.4 Regras de Negócio Implícitas

**Exemplo 1**: Leito ocupado
```sql
-- Para manter consistência:
-- 1. Ao criar internação sem data_alta: leito deve estar DISPONIVEL
-- 2. Ao definir data_alta: leito deve voltar a DISPONIVEL
-- 3. Leito OCUPADO não pode receber nova internação

-- Dados atuais demonstram isso:
INSERT INTO internacao (id_animal, id_leito, data_entrada, previsao_alta, data_alta, motivo) 
VALUES (5, 1, '2025-10-28', '2025-10-31', NULL, '...');
-- Leito 1 está OCUPADO enquanto data_alta = NULL
```

**Exemplo 2**: Valores de recibo
```sql
-- Consistência: valor_total do recibo = SUM(item_recibo.valor_total)
-- Dados demonstram:
INSERT INTO recibo (id_tutor, data_emissao, valor_total, ...) 
VALUES (1, '2025-10-28 09:30:00', 180.00, ...);

INSERT INTO item_recibo (id_recibo, descricao_servico, valor_total) 
VALUES (1, 'Consulta veterinária', 100.00);
INSERT INTO item_recibo (id_recibo, descricao_servico, valor_total) 
VALUES (1, 'Vacina V10', 80.00);
-- 100.00 + 80.00 = 180.00 ✓
```

### 5.3 Isolamento (Isolation)

✅ **CONFIGURÁVEL NO MySQL/InnoDB**

**Definição**: Transações concorrentes não devem interferir umas nas outras.

**Níveis de isolamento disponíveis** (MySQL InnoDB):

1. **READ UNCOMMITTED** - Permite leituras sujas
2. **READ COMMITTED** - Previne leituras sujas
3. **REPEATABLE READ** - Previne leituras não repetíveis (PADRÃO do MySQL)
4. **SERIALIZABLE** - Isolamento total

**Configuração atual** (padrão InnoDB):
```sql
-- Nível padrão: REPEATABLE READ
-- Pode ser verificado com:
SELECT @@transaction_isolation;
```

**Cenários de concorrência no sistema**:

**Cenário 1**: Dois atendentes agendando no mesmo horário
```sql
-- Sessão 1 (Atendente A)
START TRANSACTION;
SELECT * FROM agendamento 
WHERE data_agendamento = '2025-12-05' AND hora_agendamento = '10:00:00';
-- Nenhum resultado

-- Sessão 2 (Atendente B) - concorrente
START TRANSACTION;
SELECT * FROM agendamento 
WHERE data_agendamento = '2025-12-05' AND hora_agendamento = '10:00:00';
-- Nenhum resultado

-- Sessão 1
INSERT INTO agendamento (...) VALUES (..., '2025-12-05', '10:00:00', ...);
COMMIT;

-- Sessão 2
INSERT INTO agendamento (...) VALUES (..., '2025-12-05', '10:00:00', ...);
COMMIT;
-- Resultado: Dois agendamentos no mesmo horário (problema!)
```

**Solução**: Lock otimista ou constraint UNIQUE composta em (data_agendamento, hora_agendamento) se horários forem únicos.

**Cenário 2**: Movimentação de estoque concorrente
```sql
-- Duas saídas simultâneas do mesmo medicamento
-- Com REPEATABLE READ, pode haver condição de corrida
-- Solução: SELECT ... FOR UPDATE
```

### 5.4 Durabilidade (Durability)

✅ **GARANTIDA PELO MySQL/InnoDB**

**Definição**: Uma vez que uma transação é confirmada (COMMIT), seus efeitos são permanentes, mesmo em caso de falha do sistema.

**Mecanismos do InnoDB**:

1. **Redo Log**: Registra todas as alterações antes de aplicá-las
2. **Doublewrite Buffer**: Previne corrupção em caso de falha durante escrita
3. **Checkpoint**: Sincroniza memória com disco periodicamente

**Configuração relevante** (MySQL):
```sql
-- innodb_flush_log_at_trx_commit = 1 (padrão seguro)
-- Garante que log seja escrito em disco a cada COMMIT
```

**Dados salvos persistem após**:
- ✅ Queda de energia
- ✅ Crash do servidor MySQL
- ✅ Reinicialização do servidor
- ✅ Falhas de hardware (com replicação configurada)

---

## 6. Análise de Tipos de Dados

### 6.1 Numéricos

```sql
-- Inteiros
INT                           -- PKs, FKs, idades, quantidades
-- Range: -2.147.483.648 a 2.147.483.647

-- Decimais para valores financeiros e médicos
DECIMAL(6,2)                  -- Peso (até 9999.99 kg)
DECIMAL(10,2)                 -- Valores monetários (até 99.999.999,99)
```

**Escolhas técnicas corretas**:
- ✅ `DECIMAL` para valores financeiros (precisão exata, não arredondamento binário)
- ✅ `INT` para contadores e IDs (performance e economia de espaço)

### 6.2 Texto

```sql
-- Strings de tamanho fixo
CHAR(1)                       -- Sexo ('M' ou 'F')

-- Strings de tamanho variável
VARCHAR(14)                   -- CPF (formatado: 123.456.789-01)
VARCHAR(20)                   -- Telefone, CRMV, identificador
VARCHAR(100)                  -- Nomes curtos (animal, especialidade)
VARCHAR(200)                  -- Nomes completos, descrições curtas
VARCHAR(300)                  -- Endereços, motivos

-- Texto longo
TEXT                          -- Histórico médico, sintomas, observações
```

**Dimensionamento adequado**:
- ✅ `CHAR(1)` para caractere único (eficiente)
- ✅ `VARCHAR` para campos variáveis (economia de espaço)
- ✅ `TEXT` para conteúdo sem limite predefinido

### 6.3 Data e Hora

```sql
DATE                          -- data_agendamento, data_entrada, data_alta
TIME                          -- hora_agendamento
DATETIME                      -- data_hora_atendimento, data_emissao
```

**Uso apropriado**:
- ✅ `DATE` quando apenas a data é relevante (agendamentos, internações)
- ✅ `TIME` quando apenas o horário importa (hora de agendamento)
- ✅ `DATETIME` quando timestamp completo é necessário (atendimentos, emissão de recibo)

### 6.4 Booleanos

```sql
BOOLEAN                       -- termo_consentimento
```

**Implementação**: MySQL armazena como `TINYINT(1)` internamente (0 = FALSE, 1 = TRUE).

---

## 7. Análise de Queries e Relatórios

### 7.1 Técnicas SQL Utilizadas

#### 7.1.1 JOINs

**INNER JOIN** (mais comum):
```sql
SELECT 
    a.data_agendamento,
    an.nome AS 'Nome do Pet',
    t.nome_completo AS 'Nome do Tutor'
FROM agendamento a
INNER JOIN animal an ON a.id_animal = an.id_animal
INNER JOIN tutor t ON a.id_tutor = t.id_tutor;
```

**LEFT JOIN**:
```sql
SELECT 
    v.nome AS 'Veterinário',
    COUNT(DISTINCT p.id_prontuario) AS 'Total de Consultas'
FROM veterinario v
LEFT JOIN prontuario p ON v.id_veterinario = p.id_veterinario
GROUP BY v.id_veterinario;
```
**Propósito**: Incluir veterinários mesmo sem atendimentos.

#### 7.1.2 UNION ALL

```sql
-- Combina consultas e cirurgias do mesmo veterinário
SELECT v.nome, 'CONSULTA' AS tipo, p.data_hora_atendimento
FROM veterinario v
INNER JOIN prontuario p ON v.id_veterinario = p.id_veterinario

UNION ALL

SELECT v.nome, 'CIRURGIA' AS tipo, pc.data_hora_procedimento
FROM veterinario v
INNER JOIN procedimento_cirurgico pc ON v.id_veterinario = pc.id_veterinario;
```

**`UNION ALL` vs `UNION`**: Usa `UNION ALL` (mais eficiente) pois não há duplicatas para remover.

#### 7.1.3 Subqueries Correlacionadas

```sql
-- Cálculo de valores pagos por internação
CONCAT('R$ ', FORMAT(COALESCE(
    (SELECT SUM(r.valor_total) 
     FROM recibo r 
     WHERE r.id_tutor = t.id_tutor 
       AND r.status_pagamento = 'PAGO'
       AND r.data_emissao >= i.data_entrada
       AND (i.data_alta IS NULL OR r.data_emissao <= i.data_alta)
    ), 0), 2, 'pt_BR')
) AS 'Valores Pagos'
```

**Características**:
- Subquery referencia tabela da query externa (`t.id_tutor`, `i.data_entrada`)
- Executada para cada linha da query principal
- Usa `COALESCE` para tratar NULL (retorna 0 se não houver recibo)

#### 7.1.4 Funções de Agregação

```sql
SUM(r.valor_total)                    -- Total financeiro
COUNT(DISTINCT r.id_recibo)           -- Contagem única
AVG(...)                              -- Média (não utilizada, mas disponível)
DATEDIFF(data_final, data_inicial)    -- Diferença em dias
```

#### 7.1.5 Funções de Data

```sql
CURDATE()                             -- Data atual (2025-12-04)
DATE_ADD(CURDATE(), INTERVAL 1 DAY)   -- Data futura
MONTH(r.data_emissao)                 -- Extrai mês
YEAR(r.data_emissao)                  -- Extrai ano
```

**Uso em filtros dinâmicos**:
```sql
WHERE a.data_agendamento = CURDATE()  -- Agendamentos de hoje
WHERE MONTH(r.data_emissao) = MONTH(CURDATE())  -- Recibos do mês atual
```

#### 7.1.6 Funções de Formatação

```sql
FORMAT(valor, 2, 'pt_BR')             -- Formata número: 1234.56 → 1.234,56
CONCAT('R$ ', ...)                    -- Concatena strings
COALESCE(valor, 0)                    -- Substitui NULL por valor padrão
```

#### 7.1.7 CASE Expressions

```sql
CASE 
    WHEN i.data_alta IS NULL THEN 'EM INTERNAÇÃO'
    ELSE 'ALTA REALIZADA'
END AS 'Status'
```

#### 7.1.8 GROUP BY e Agregações

```sql
SELECT 
    v.nome AS 'Veterinário',
    COUNT(DISTINCT p.id_prontuario) AS 'Total de Consultas',
    COUNT(DISTINCT pc.id_procedimento) AS 'Total de Cirurgias'
FROM veterinario v
LEFT JOIN prontuario p ON v.id_veterinario = p.id_veterinario
LEFT JOIN procedimento_cirurgico pc ON v.id_veterinario = pc.id_veterinario
GROUP BY v.id_veterinario, v.nome
ORDER BY 4 DESC;
```

### 7.2 Relatórios Implementados

#### 7.2.1 Relatório 1: Agendamentos do Dia

**Tipo**: Operacional (tempo real)  
**Complexidade**: Baixa  
**Técnicas**: INNER JOIN, filtro por data dinâmica

**Finalidade**:
- Consulta matinal para recepção
- Confirmar agendamentos
- Contatar tutores

#### 7.2.2 Relatório 2: Valores Recebidos no Mês

**Tipo**: Financeiro  
**Complexidade**: Média  
**Técnicas**: INNER JOIN múltiplo, filtros de data, agregação

**Componentes**:
1. **Lista detalhada**: Cada item de cada recibo pago
2. **Resumo**: Total e quantidade de recibos

**Finalidade**:
- Fechamento de caixa mensal
- Auditoria financeira
- Demonstração de resultados

#### 7.2.3 Relatório 3: Atendimentos por Veterinário

**Tipo**: Gerencial  
**Complexidade**: Alta  
**Técnicas**: UNION ALL, LEFT JOIN, GROUP BY, múltiplos níveis de agregação

**Componentes**:
1. **Lista unificada**: Consultas + Cirurgias
2. **Resumo quantitativo**: Total por veterinário

**Finalidade**:
- Avaliação de produtividade
- Distribuição de carga de trabalho
- Planejamento de escalas

#### 7.2.4 Relatório 4: Internações - Valores Pagos e Pendentes

**Tipo**: Operacional-Financeiro  
**Complexidade**: Muito Alta  
**Técnicas**: Subqueries correlacionadas, COALESCE, CASE, cálculos de data

**Componentes**:
1. **Visão geral**: Status de cada internação com valores
2. **Detalhamento**: Itens de recibo relacionados

**Finalidade**:
- Controle financeiro de internações
- Cobranças pendentes
- Previsão de receita

**Destaque técnico**: Query mais complexa do sistema, com 3 subqueries aninhadas calculando valores distintos (pagos, pendentes, total).

---

## 8. Análise de Padrões de Design

### 8.1 Padrão de Auditoria

📊 **IDENTIFICADO EM MÚLTIPLAS TABELAS**

**Campos de auditoria**:
```sql
-- observacao_internacao
data_hora DATETIME NOT NULL

-- movimentacao_estoque
data_movimentacao DATETIME NOT NULL
responsavel VARCHAR(100) NOT NULL

-- recibo
data_emissao DATETIME NOT NULL
```

**Propósito**:
- Rastreabilidade de ações
- Histórico de alterações
- Compliance e auditoria

### 8.2 Padrão de Soft Delete

❌ **NÃO IMPLEMENTADO**

O banco não utiliza soft delete (exclusão lógica):
- Não há campos `deleted_at` ou `ativo`
- Exclusões são físicas (DELETE do registro)

**Implicação**: Dados excluídos são perdidos permanentemente (a menos que haja backup).

### 8.3 Padrão de Versionamento

❌ **NÃO IMPLEMENTADO**

Não há controle de versão de registros:
- Não há campos `version` ou `updated_at`
- Atualizações sobrescrevem dados anteriores

**Implicação**: Não é possível recuperar valores históricos de campos alterados.

### 8.4 Padrão de Status Workflow

✅ **IMPLEMENTADO EM MÚLTIPLAS ENTIDADES**

**Agendamento**:
```sql
AGENDADO → CONFIRMADO → REALIZADO
                      ↘ CANCELADO
```

**Solicitação de Exame**:
```sql
SOLICITADO → EM_ANDAMENTO → CONCLUIDO
```

**Leito**:
```sql
DISPONIVEL ⇄ OCUPADO
DISPONIVEL → MANUTENCAO → DISPONIVEL
```

**Recibo/Pagamento**:
```sql
PENDENTE → PAGO
PENDENTE → CANCELADO
```

### 8.5 Padrão de Tabela de Histórico

✅ **IMPLEMENTADO PARCIALMENTE**

**Histórico de internação** via `observacao_internacao`:
```sql
CREATE TABLE observacao_internacao (
    id_observacao INT PRIMARY KEY AUTO_INCREMENT,
    id_internacao INT NOT NULL,
    data_hora DATETIME NOT NULL,
    observacao TEXT,
    tratamento_administrado TEXT
);
```

- Permite múltiplas entradas por internação
- Registra evolução temporal
- Imutável após criação

**Histórico de estoque** via `movimentacao_estoque`:
```sql
CREATE TABLE movimentacao_estoque (
    id_movimentacao INT PRIMARY KEY AUTO_INCREMENT,
    id_medicamento INT NOT NULL,
    tipo_movimentacao VARCHAR(20) NOT NULL,
    quantidade INT NOT NULL,
    data_movimentacao DATETIME NOT NULL,
    responsavel VARCHAR(100) NOT NULL
);
```

- Rastreia todas entradas e saídas
- Auditável por data e responsável

### 8.6 Padrão de Tabela Associativa

✅ **IDENTIFICADO EM `item_recibo`**

```sql
CREATE TABLE item_recibo (
    id_item INT PRIMARY KEY AUTO_INCREMENT,
    id_recibo INT NOT NULL,           -- FK para recibo
    id_medicamento INT,                -- FK opcional para medicamento
    descricao_servico VARCHAR(300),    -- Atributo adicional
    quantidade INT,                    -- Atributo adicional
    valor_unitario DECIMAL(10,2),      -- Atributo adicional
    valor_total DECIMAL(10,2)          -- Atributo adicional
);
```

**Características**:
- Conecta `recibo` e `medicamento` (N:M)
- Possui atributos próprios (não é tabela pura de associação)
- PK própria (não PK composta)

---

## 9. Análise de Performance e Índices

### 9.1 Índices Automáticos

✅ **CRIADOS AUTOMATICAMENTE PELO MySQL**

**Primary Keys** (15 índices):
- Cada PK cria automaticamente um índice B-Tree único
- Otimiza buscas por ID
- Usado em JOINs

**Unique Keys** (3 índices):
```sql
cpf VARCHAR(14) NOT NULL UNIQUE          -- Índice em tutor.cpf
crmv VARCHAR(20) NOT NULL UNIQUE         -- Índice em veterinario.crmv
identificador VARCHAR(20) NOT NULL UNIQUE -- Índice em leito.identificador
```

**Foreign Keys** (17 índices):
- InnoDB cria índice automaticamente em cada FK
- Otimiza JOINs entre tabelas relacionadas

**Total de índices automáticos**: **35+ índices**

### 9.2 Índices Recomendados (não implementados)

Embora não explicitamente criados, os seguintes índices melhorariam performance:

**Para consultas frequentes por data**:
```sql
CREATE INDEX idx_agendamento_data ON agendamento(data_agendamento);
CREATE INDEX idx_prontuario_data ON prontuario(data_hora_atendimento);
CREATE INDEX idx_recibo_data ON recibo(data_emissao);
```

**Para filtros de status**:
```sql
CREATE INDEX idx_agendamento_status ON agendamento(status);
CREATE INDEX idx_leito_status ON leito(status);
CREATE INDEX idx_recibo_status ON recibo(status_pagamento);
```

**Índices compostos para queries específicas**:
```sql
-- Para busca de agendamentos por tutor e data
CREATE INDEX idx_agendamento_tutor_data ON agendamento(id_tutor, data_agendamento);

-- Para busca de prontuários por animal
CREATE INDEX idx_prontuario_animal_data ON prontuario(id_animal, data_hora_atendimento);
```

### 9.3 Considerações de Performance

**Queries otimizadas**:
- ✅ Uso de INNER JOIN (mais rápido que subconsultas em muitos casos)
- ✅ Filtros aplicados antes de agregações
- ✅ UNION ALL em vez de UNION (sem overhead de remoção de duplicatas)

**Queries que podem ter impacto de performance**:
- ⚠️ Subqueries correlacionadas no Relatório 4 (executadas N vezes)
- ⚠️ Queries com `FORMAT()` e `CONCAT()` em milhares de registros

---

## 10. Análise de Segurança e Integridade

### 10.1 Proteção contra SQL Injection

⚠️ **PREPARADA, MAS DEPENDE DA APLICAÇÃO**

O schema não protege diretamente contra SQL injection (isso é responsabilidade da aplicação), mas segue boas práticas:

**Uso de prepared statements recomendado** (exemplo em PHP):
```php
// BOM (protegido)
$stmt = $pdo->prepare("SELECT * FROM tutor WHERE cpf = ?");
$stmt->execute([$cpf]);

// RUIM (vulnerável)
$query = "SELECT * FROM tutor WHERE cpf = '$cpf'";
```

### 10.2 Validação de Dados

✅ **MÚLTIPLAS CAMADAS**

1. **Tipo de dados**: `DECIMAL`, `INT`, `DATE` rejeitam formatos inválidos
2. **CHECK constraints**: Validam valores permitidos
3. **NOT NULL**: Impede valores ausentes em campos obrigatórios
4. **FOREIGN KEYs**: Garantem referências válidas
5. **UNIQUE**: Impedem duplicatas

### 10.3 Controle de Acesso

❌ **NÃO IMPLEMENTADO NO SCHEMA**

Não há:
- Roles de usuário (administrador, veterinário, recepcionista)
- Views para limitar acesso a dados sensíveis
- Triggers para auditoria de acesso

**Implicação**: Segurança depende de controles em nível de aplicação.

---

## 11. Módulos Funcionais do Sistema

### 11.1 Módulo de Gestão de Tutores e Animais

**Tabelas**: `tutor`, `animal`

**Funcionalidades**:
- Cadastro de tutores com CPF único
- Vínculo 1:N (tutor → animais)
- Histórico médico do animal

### 11.2 Módulo de Agendamento

**Tabelas**: `agendamento`

**Funcionalidades**:
- Agendamento com data e hora
- Vínculo com tutor e animal
- Workflow de status (AGENDADO → CONFIRMADO → REALIZADO)
- Cancelamento de agendamentos

### 11.3 Módulo Clínico

**Tabelas**: `prontuario`, `solicitacao_exame`, `resultado_exame`, `procedimento_cirurgico`

**Funcionalidades**:
- Registro de consultas (prontuário)
- Solicitação e resultado de exames
- Registro de procedimentos cirúrgicos
- Vínculo com veterinário responsável
- Termo de consentimento para cirurgias

### 11.4 Módulo de Internação

**Tabelas**: `leito`, `internacao`, `observacao_internacao`

**Funcionalidades**:
- Gestão de leitos (disponível, ocupado, manutenção)
- Controle de internações com datas
- Observações diárias da internação
- Histórico de tratamento

### 11.5 Módulo de Estoque

**Tabelas**: `medicamento`, `movimentacao_estoque`

**Funcionalidades**:
- Cadastro de medicamentos
- Controle de quantidade em estoque
- Rastreamento de movimentações (entrada/saída)
- Auditoria por responsável

### 11.6 Módulo Financeiro

**Tabelas**: `recibo`, `item_recibo`

**Funcionalidades**:
- Emissão de recibos
- Múltiplos itens por recibo (serviços + medicamentos)
- Formas de pagamento variadas
- Controle de status (pendente, pago, cancelado)
- Valores históricos (auditoria fiscal)

---

## 12. Conclusões

### 12.1 Pontos Fortes do Design

✅ **Normalização adequada**: 3FN com desnormalização justificada  
✅ **Integridade referencial completa**: 17 FKs protegendo relacionamentos  
✅ **Constraints abrangentes**: CHECK, NOT NULL, UNIQUE, DEFAULT  
✅ **Tipos de dados apropriados**: Escolhas corretas para cada domínio  
✅ **Workflow de status**: Estado claro de entidades  
✅ **Auditoria**: Rastreamento de movimentações e responsáveis  
✅ **Relatórios complexos**: Demonstram uso avançado de SQL  
✅ **Modularidade**: Separação clara de responsabilidades  

### 12.2 Características ACID

| Propriedade | Status | Observação |
|-------------|--------|------------|
| **Atomicidade** | ✅ Suportada | InnoDB garante transações atômicas |
| **Consistência** | ✅ Implementada | Constraints validam regras de negócio |
| **Isolamento** | ✅ Configurável | REPEATABLE READ padrão do MySQL |
| **Durabilidade** | ✅ Garantida | Redo logs e checkpoint do InnoDB |

### 12.3 Princípios de Design Aplicados

| Princípio | Aplicação |
|-----------|-----------|
| **Normalização** | 3FN em todas as tabelas principais |
| **DRY (Don't Repeat Yourself)** | Dados centralizados, JOINs para relacionamentos |
| **Single Source of Truth** | Cada dado tem uma tabela mestre |
| **Separation of Concerns** | Módulos funcionais distintos |
| **Referential Integrity** | FKs protegem relacionamentos |
| **Data Validation** | Múltiplas camadas de validação |

### 12.4 Métricas do Banco

| Métrica | Valor |
|---------|-------|
| **Tabelas** | 15 |
| **Foreign Keys** | 17 |
| **CHECK Constraints** | 7 |
| **UNIQUE Constraints** | 3 |
| **Relacionamentos 1:N** | 13 |
| **Relacionamentos N:M** | 1 (via agendamento) |
| **Campos NOT NULL** | ~40 |
| **Campos com DEFAULT** | 8 |
| **Índices (estimados)** | 35+ |

### 12.5 Conformidade com Boas Práticas

✅ **Nomenclatura**: Padrão consistente em português  
✅ **PKs**: AUTO_INCREMENT em todas as tabelas  
✅ **FKs**: Nomenclatura `fk_<tabela>_<referência>`  
✅ **Tipos de dados**: Apropriados para cada domínio  
✅ **Constraints**: Protegem integridade de dados  
✅ **Modularização**: Schema organizado por área funcional  
✅ **Documentação**: Comentários SQL explicativos  

---

## 13. Glossário Técnico

**ACID**: Atomicity, Consistency, Isolation, Durability - Propriedades que garantem confiabilidade de transações

**AUTO_INCREMENT**: Geração automática de valores sequenciais para PKs

**CHECK Constraint**: Regra que valida valores permitidos em uma coluna

**Foreign Key (FK)**: Chave estrangeira que referencia PK de outra tabela

**InnoDB**: Engine de armazenamento do MySQL com suporte a transações e FKs

**JOIN**: Operação que combina registros de múltiplas tabelas

**Normalização**: Processo de organização de dados para reduzir redundância

**Primary Key (PK)**: Identificador único de cada registro

**UNIQUE Constraint**: Garante que valores em uma coluna sejam únicos

**3FN (Terceira Forma Normal)**: Nível de normalização que elimina dependências transitivas

**Subquery Correlacionada**: Query aninhada que referencia tabela da query externa

**Soft Delete**: Exclusão lógica (marcar como inativo) em vez de exclusão física

**Workflow**: Fluxo de estados (status) de uma entidade

---

*Documento gerado em: 2025-12-04*  
*Banco de dados analisado: clinica_veterinaria*  
*Total de arquivos SQL: 5*
