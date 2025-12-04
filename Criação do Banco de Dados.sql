-- ========================================
-- CRIAÇÃO DO BANCO DE DADOS
-- ========================================

CREATE DATABASE clinica_veterinaria;
USE clinica_veterinaria;

-- ========================================
-- CRIAÇÃO DAS TABELAS (SEM FK)
-- ========================================

-- Tabela: TUTOR
CREATE TABLE tutor (
    id_tutor INT PRIMARY KEY AUTO_INCREMENT,
    nome_completo VARCHAR(200) NOT NULL,
    cpf VARCHAR(14) NOT NULL UNIQUE,
    telefone VARCHAR(20) NOT NULL,
    endereco VARCHAR(300)
);

-- Tabela: VETERINARIO
CREATE TABLE veterinario (
    id_veterinario INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(200) NOT NULL,
    crmv VARCHAR(20) NOT NULL UNIQUE,
    especialidade VARCHAR(100),
    telefone VARCHAR(20)
);

-- Tabela: ANIMAL
CREATE TABLE animal (
    id_animal INT PRIMARY KEY AUTO_INCREMENT,
    id_tutor INT NOT NULL,
    nome VARCHAR(100) NOT NULL,
    especie VARCHAR(50) NOT NULL,
    raca VARCHAR(100),
    idade INT,
    sexo CHAR(1) CHECK (sexo IN ('M', 'F')),
    peso DECIMAL(6,2),
    historico_medico TEXT
);

-- Tabela: AGENDAMENTO
CREATE TABLE agendamento (
    id_agendamento INT PRIMARY KEY AUTO_INCREMENT,
    id_tutor INT NOT NULL,
    id_animal INT NOT NULL,
    data_agendamento DATE NOT NULL,
    hora_agendamento TIME NOT NULL,
    motivo_consulta VARCHAR(300),
    status VARCHAR(20) DEFAULT 'AGENDADO' CHECK (status IN ('AGENDADO', 'CONFIRMADO', 'REALIZADO', 'CANCELADO'))
);

-- Tabela: PRONTUARIO
CREATE TABLE prontuario (
    id_prontuario INT PRIMARY KEY AUTO_INCREMENT,
    id_animal INT NOT NULL,
    id_veterinario INT NOT NULL,
    data_hora_atendimento DATETIME NOT NULL,
    sintomas_relatados TEXT,
    exame_fisico TEXT,
    diagnostico TEXT,
    tratamento_prescrito TEXT
);

-- Tabela: SOLICITACAO_EXAME
CREATE TABLE solicitacao_exame (
    id_solicitacao INT PRIMARY KEY AUTO_INCREMENT,
    id_prontuario INT NOT NULL,
    tipo_exame VARCHAR(100) NOT NULL,
    data_solicitacao DATETIME NOT NULL,
    status VARCHAR(20) DEFAULT 'SOLICITADO' CHECK (status IN ('SOLICITADO', 'EM_ANDAMENTO', 'CONCLUIDO'))
);

-- Tabela: RESULTADO_EXAME
CREATE TABLE resultado_exame (
    id_resultado INT PRIMARY KEY AUTO_INCREMENT,
    id_solicitacao INT NOT NULL,
    data_resultado DATETIME NOT NULL,
    resultado TEXT,
    arquivo_anexo VARCHAR(300)
);

-- Tabela: PROCEDIMENTO_CIRURGICO
CREATE TABLE procedimento_cirurgico (
    id_procedimento INT PRIMARY KEY AUTO_INCREMENT,
    id_prontuario INT NOT NULL,
    id_veterinario INT NOT NULL,
    data_hora_procedimento DATETIME NOT NULL,
    tipo_procedimento VARCHAR(200) NOT NULL,
    descricao TEXT,
    termo_consentimento BOOLEAN NOT NULL DEFAULT FALSE
);

-- Tabela: LEITO
CREATE TABLE leito (
    id_leito INT PRIMARY KEY AUTO_INCREMENT,
    identificador VARCHAR(20) NOT NULL UNIQUE,
    status VARCHAR(20) DEFAULT 'DISPONIVEL' CHECK (status IN ('DISPONIVEL', 'OCUPADO', 'MANUTENCAO'))
);

-- Tabela: INTERNACAO
CREATE TABLE internacao (
    id_internacao INT PRIMARY KEY AUTO_INCREMENT,
    id_animal INT NOT NULL,
    id_leito INT NOT NULL,
    data_entrada DATE NOT NULL,
    previsao_alta DATE,
    data_alta DATE,
    motivo VARCHAR(300)
);

-- Tabela: OBSERVACAO_INTERNACAO
CREATE TABLE observacao_internacao (
    id_observacao INT PRIMARY KEY AUTO_INCREMENT,
    id_internacao INT NOT NULL,
    data_hora DATETIME NOT NULL,
    observacao TEXT,
    tratamento_administrado TEXT
);

-- Tabela: MEDICAMENTO
CREATE TABLE medicamento (
    id_medicamento INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(200) NOT NULL,
    descricao TEXT,
    quantidade_estoque INT NOT NULL DEFAULT 0,
    valor_unitario DECIMAL(10,2) NOT NULL
);

-- Tabela: MOVIMENTACAO_ESTOQUE
CREATE TABLE movimentacao_estoque (
    id_movimentacao INT PRIMARY KEY AUTO_INCREMENT,
    id_medicamento INT NOT NULL,
    tipo_movimentacao VARCHAR(20) NOT NULL CHECK (tipo_movimentacao IN ('ENTRADA', 'SAIDA')),
    quantidade INT NOT NULL,
    data_movimentacao DATETIME NOT NULL,
    responsavel VARCHAR(100) NOT NULL
);

-- Tabela: RECIBO
CREATE TABLE recibo (
    id_recibo INT PRIMARY KEY AUTO_INCREMENT,
    id_tutor INT NOT NULL,
    data_emissao DATETIME NOT NULL,
    valor_total DECIMAL(10,2) NOT NULL,
    forma_pagamento VARCHAR(30) CHECK (forma_pagamento IN ('DINHEIRO', 'CARTAO_DEBITO', 'CARTAO_CREDITO', 'PIX', 'BOLETO')),
    status_pagamento VARCHAR(20) DEFAULT 'PENDENTE' CHECK (status_pagamento IN ('PENDENTE', 'PAGO', 'CANCELADO'))
);

-- Tabela: ITEM_RECIBO
CREATE TABLE item_recibo (
    id_item INT PRIMARY KEY AUTO_INCREMENT,
    id_recibo INT NOT NULL,
    descricao_servico VARCHAR(300) NOT NULL,
    id_medicamento INT,
    quantidade INT DEFAULT 1,
    valor_unitario DECIMAL(10,2) NOT NULL,
    valor_total DECIMAL(10,2) NOT NULL
);
