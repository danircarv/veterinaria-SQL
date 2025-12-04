-- ========================================
-- CARGA DE DADOS
-- ========================================

USE clinica_veterinaria;

-- Inserindo TUTORES
INSERT INTO tutor (nome_completo, cpf, telefone, endereco) VALUES
('Maria Silva Santos', '123.456.789-01', '(85) 98765-4321', 'Rua das Flores, 123, Centro, Fortaleza-CE'),
('João Pedro Oliveira', '234.567.890-12', '(85) 99876-5432', 'Av. Beira Mar, 456, Meireles, Fortaleza-CE'),
('Ana Paula Costa', '345.678.901-23', '(85) 98123-4567', 'Rua José Vilar, 789, Aldeota, Fortaleza-CE'),
('Carlos Eduardo Lima', '456.789.012-34', '(85) 97654-3210', 'Av. Washington Soares, 1500, Edson Queiroz, Fortaleza-CE'),
('Fernanda Almeida', '567.890.123-45', '(85) 96543-2109', 'Rua Padre Valdevino, 321, Centro, Fortaleza-CE');

-- Inserindo VETERINÁRIOS
INSERT INTO veterinario (nome, crmv, especialidade, telefone) VALUES
('Dr. Carlos Alberto Mendes', 'CRMV-CE 1234', 'Clínico Geral', '(85) 99111-2233'),
('Dra. Juliana Ferreira', 'CRMV-CE 2345', 'Cirurgiã', '(85) 99222-3344'),
('Dr. Roberto Santos', 'CRMV-CE 3456', 'Ortopedista', '(85) 99333-4455'),
('Dra. Patricia Lima', 'CRMV-CE 4567', 'Dermatologista', '(85) 99444-5566');

-- Inserindo ANIMAIS
INSERT INTO animal (id_tutor, nome, especie, raca, idade, sexo, peso, historico_medico) VALUES
(1, 'Rex', 'Cão', 'Labrador', 5, 'M', 30.5, 'Vacinação em dia. Histórico de displasia coxofemoral.'),
(1, 'Mimi', 'Gato', 'Persa', 3, 'F', 4.2, 'Castrada. Alérgica a frango.'),
(2, 'Thor', 'Cão', 'Pastor Alemão', 7, 'M', 35.0, 'Tratamento para artrite em andamento.'),
(3, 'Luna', 'Gato', 'Siamês', 2, 'F', 3.8, 'Saudável. Vacinação completa.'),
(4, 'Bob', 'Cão', 'Bulldog', 4, 'M', 25.0, 'Problemas respiratórios típicos da raça.'),
(5, 'Mel', 'Cão', 'Golden Retriever', 6, 'F', 28.5, 'Histórico de otite recorrente.');

-- Inserindo AGENDAMENTOS (para hoje e próximos dias)
INSERT INTO agendamento (id_tutor, id_animal, data_agendamento, hora_agendamento, motivo_consulta, status) VALUES
(1, 1, CURDATE(), '09:00:00', 'Consulta de rotina e vacinação', 'CONFIRMADO'),
(1, 2, CURDATE(), '10:30:00', 'Verificação de alergia alimentar', 'CONFIRMADO'),
(2, 3, CURDATE(), '14:00:00', 'Avaliação ortopédica', 'AGENDADO'),
(3, 4, CURDATE(), '15:30:00', 'Consulta de rotina', 'CONFIRMADO'),
(4, 5, DATE_ADD(CURDATE(), INTERVAL 1 DAY), '09:00:00', 'Dificuldade respiratória', 'AGENDADO'),
(5, 6, DATE_ADD(CURDATE(), INTERVAL 2 DAY), '11:00:00', 'Tratamento de otite', 'AGENDADO');

-- Inserindo PRONTUÁRIOS
INSERT INTO prontuario (id_animal, id_veterinario, data_hora_atendimento, sintomas_relatados, exame_fisico, diagnostico, tratamento_prescrito) VALUES
(1, 1, '2025-10-28 09:15:00', 'Animal apresenta comportamento normal', 'Exame físico normal. FC: 80bpm, FR: 20mpm', 'Animal saudável', 'Aplicada vacina V10. Retorno em 1 ano.'),
(3, 3, '2025-10-27 14:30:00', 'Dificuldade para subir escadas, claudicação', 'Dor à palpação da articulação coxofemoral', 'Artrite degenerativa', 'Prescrito anti-inflamatório (Meloxicam 1mg/kg 1x ao dia por 10 dias) e suplemento articular'),
(2, 4, '2025-10-25 10:00:00', 'Coceira excessiva e perda de pelos', 'Lesões cutâneas, eritema generalizado', 'Dermatite alérgica', 'Dieta hipoalergênica, anti-histamínico (Hidroxizina 2mg/kg 2x ao dia)'),
(6, 1, '2025-10-20 11:00:00', 'Secreção auricular e mau cheiro', 'Otoscopia: presença de cerúmen e inflamação', 'Otite externa bacteriana', 'Limpeza auricular e antibiótico tópico (Gentamicina) por 14 dias'),
(5, 1, '2025-10-15 09:30:00', 'Respiração ofegante, cansaço fácil', 'Ausculta: estertores, dispneia leve', 'Síndrome braquicefálica moderada', 'Evitar exercícios intensos, controle de peso, considerar cirurgia corretiva');

-- Inserindo LEITOS
INSERT INTO leito (identificador, status) VALUES
('LEITO-01', 'OCUPADO'),
('LEITO-02', 'OCUPADO'),
('LEITO-03', 'DISPONIVEL'),
('LEITO-04', 'DISPONIVEL'),
('LEITO-05', 'MANUTENCAO');

-- Inserindo INTERNAÇÕES
INSERT INTO internacao (id_animal, id_leito, data_entrada, previsao_alta, data_alta, motivo) VALUES
(5, 1, '2025-10-28', '2025-10-31', NULL, 'Cirurgia de correção de palato mole - pós-operatório'),
(2, 2, '2025-10-29', '2025-11-01', NULL, 'Tratamento intensivo de dermatite - necessita medicação EV');

-- Inserindo OBSERVAÇÕES DE INTERNAÇÃO
INSERT INTO observacao_internacao (id_internacao, data_hora, observacao, tratamento_administrado) VALUES
(1, '2025-10-28 08:00:00', 'Animal estável, sem sinais de dor. Alimentação rejeitada.', 'Dipirona 25mg/kg EV, Tramadol 2mg/kg SC'),
(1, '2025-10-28 14:00:00', 'Animal mais ativo, aceitou pequena quantidade de ração pastosa.', 'Dipirona 25mg/kg EV'),
(1, '2025-10-29 08:00:00', 'Boa evolução, respiração estável. Alimentando bem.', 'Dipirona 25mg/kg EV, Amoxicilina 20mg/kg VO'),
(2, '2025-10-29 09:00:00', 'Lesões cutâneas com discreta melhora. Animal menos agitado.', 'Dexametasona 0,5mg/kg EV, limpeza de lesões com clorexidina'),
(2, '2025-10-29 18:00:00', 'Animal tranquilo, alimentação normal.', 'Dexametasona 0,5mg/kg EV');

-- Inserindo PROCEDIMENTOS CIRÚRGICOS
INSERT INTO procedimento_cirurgico (id_prontuario, id_veterinario, data_hora_procedimento, tipo_procedimento, descricao, termo_consentimento) VALUES
(5, 2, '2025-10-28 10:00:00', 'Cirurgia de Síndrome Braquicefálica', 'Ressecção de palato mole elongado e alargamento de narinas', TRUE);

-- Inserindo MEDICAMENTOS
INSERT INTO medicamento (nome, descricao, quantidade_estoque, valor_unitario) VALUES
('Vacina V10', 'Vacina múltipla para cães', 50, 80.00),
('Meloxicam 1mg', 'Anti-inflamatório não esteroidal', 200, 2.50),
('Hidroxizina 25mg', 'Anti-histamínico', 150, 3.00),
('Gentamicina gotas', 'Antibiótico tópico auricular', 30, 45.00),
('Dipirona 500mg/mL', 'Analgésico e antitérmico injetável', 100, 8.00),
('Tramadol 50mg/mL', 'Analgésico opioide injetável', 80, 25.00),
('Amoxicilina 250mg', 'Antibiótico oral', 300, 1.80),
('Dexametasona 4mg/mL', 'Corticoide injetável', 60, 12.00);

-- Inserindo MOVIMENTAÇÕES DE ESTOQUE
INSERT INTO movimentacao_estoque (id_medicamento, tipo_movimentacao, quantidade, data_movimentacao, responsavel) VALUES
(1, 'SAIDA', 1, '2025-10-28 09:20:00', 'Ana (Recepcionista)'),
(2, 'SAIDA', 10, '2025-10-27 14:45:00', 'Dr. Roberto Santos'),
(3, 'SAIDA', 20, '2025-10-25 10:30:00', 'Dra. Patricia Lima'),
(4, 'SAIDA', 1, '2025-10-20 11:30:00', 'Dr. Carlos Alberto'),
(5, 'SAIDA', 6, '2025-10-28 08:30:00', 'Enfermeira Carla'),
(6, 'SAIDA', 4, '2025-10-28 08:30:00', 'Enfermeira Carla'),
(7, 'SAIDA', 30, '2025-10-29 08:30:00', 'Enfermeira Carla'),
(8, 'SAIDA', 4, '2025-10-29 09:30:00', 'Enfermeira Carla');

-- Inserindo RECIBOS
INSERT INTO recibo (id_tutor, data_emissao, valor_total, forma_pagamento, status_pagamento) VALUES
(1, '2025-10-28 09:30:00', 180.00, 'PIX', 'PAGO'),
(2, '2025-10-27 15:00:00', 275.00, 'CARTAO_CREDITO', 'PAGO'),
(3, '2025-10-25 10:45:00', 320.00, 'CARTAO_DEBITO', 'PAGO'),
(5, '2025-10-20 11:45:00', 195.00, 'DINHEIRO', 'PAGO'),
(4, '2025-10-15 10:00:00', 150.00, 'PIX', 'PAGO'),
(4, '2025-10-28 12:00:00', 2500.00, 'BOLETO', 'PENDENTE'),
(1, '2025-10-29 16:00:00', 850.00, 'CARTAO_CREDITO', 'PENDENTE');

-- Inserindo ITENS DE RECIBO
INSERT INTO item_recibo (id_recibo, descricao_servico, id_medicamento, quantidade, valor_unitario, valor_total) VALUES
(1, 'Consulta veterinária', NULL, 1, 100.00, 100.00),
(1, 'Vacina V10', 1, 1, 80.00, 80.00),
(2, 'Consulta ortopédica especializada', NULL, 1, 150.00, 150.00),
(2, 'Meloxicam 1mg (10 comprimidos)', 2, 10, 2.50, 25.00),
(2, 'Suplemento articular', NULL, 1, 100.00, 100.00),
(3, 'Consulta dermatológica especializada', NULL, 1, 150.00, 150.00),
(3, 'Hidroxizina 25mg (20 comprimidos)', 3, 20, 3.00, 60.00),
(3, 'Ração hipoalergênica (3kg)', NULL, 1, 110.00, 110.00),
(4, 'Consulta veterinária', NULL, 1, 100.00, 100.00),
(4, 'Limpeza auricular', NULL, 1, 50.00, 50.00),
(4, 'Gentamicina gotas', 4, 1, 45.00, 45.00),
(5, 'Consulta veterinária', NULL, 1, 100.00, 100.00),
(5, 'Exame clínico respiratório', NULL, 1, 50.00, 50.00),
(6, 'Cirurgia Síndrome Braquicefálica', NULL, 1, 1800.00, 1800.00),
(6, 'Internação (3 diárias previstas)', NULL, 3, 200.00, 600.00),
(6, 'Medicamentos pós-operatórios', NULL, 1, 100.00, 100.00),
(7, 'Internação com tratamento intensivo (3 diárias previstas)', NULL, 3, 250.00, 750.00),
(7, 'Medicamentos e curativos', NULL, 1, 100.00, 100.00);
