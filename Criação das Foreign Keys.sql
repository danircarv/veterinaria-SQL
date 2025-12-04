-- ========================================
-- CRIAÇÃO DAS FOREIGN KEYS
-- ========================================

USE clinica_veterinaria;

-- FK: ANIMAL
ALTER TABLE animal
ADD CONSTRAINT fk_animal_tutor 
FOREIGN KEY (id_tutor) REFERENCES tutor(id_tutor);

-- FK: AGENDAMENTO
ALTER TABLE agendamento
ADD CONSTRAINT fk_agendamento_tutor 
FOREIGN KEY (id_tutor) REFERENCES tutor(id_tutor);

ALTER TABLE agendamento
ADD CONSTRAINT fk_agendamento_animal 
FOREIGN KEY (id_animal) REFERENCES animal(id_animal);

-- FK: PRONTUARIO
ALTER TABLE prontuario
ADD CONSTRAINT fk_prontuario_animal 
FOREIGN KEY (id_animal) REFERENCES animal(id_animal);

ALTER TABLE prontuario
ADD CONSTRAINT fk_prontuario_veterinario 
FOREIGN KEY (id_veterinario) REFERENCES veterinario(id_veterinario);

-- FK: SOLICITACAO_EXAME
ALTER TABLE solicitacao_exame
ADD CONSTRAINT fk_solicitacao_prontuario 
FOREIGN KEY (id_prontuario) REFERENCES prontuario(id_prontuario);

-- FK: RESULTADO_EXAME
ALTER TABLE resultado_exame
ADD CONSTRAINT fk_resultado_solicitacao 
FOREIGN KEY (id_solicitacao) REFERENCES solicitacao_exame(id_solicitacao);

-- FK: PROCEDIMENTO_CIRURGICO
ALTER TABLE procedimento_cirurgico
ADD CONSTRAINT fk_procedimento_prontuario 
FOREIGN KEY (id_prontuario) REFERENCES prontuario(id_prontuario);

ALTER TABLE procedimento_cirurgico
ADD CONSTRAINT fk_procedimento_veterinario 
FOREIGN KEY (id_veterinario) REFERENCES veterinario(id_veterinario);

-- FK: INTERNACAO
ALTER TABLE internacao
ADD CONSTRAINT fk_internacao_animal 
FOREIGN KEY (id_animal) REFERENCES animal(id_animal);

ALTER TABLE internacao
ADD CONSTRAINT fk_internacao_leito 
FOREIGN KEY (id_leito) REFERENCES leito(id_leito);

-- FK: OBSERVACAO_INTERNACAO
ALTER TABLE observacao_internacao
ADD CONSTRAINT fk_observacao_internacao 
FOREIGN KEY (id_internacao) REFERENCES internacao(id_internacao);

-- FK: MOVIMENTACAO_ESTOQUE
ALTER TABLE movimentacao_estoque
ADD CONSTRAINT fk_movimentacao_medicamento 
FOREIGN KEY (id_medicamento) REFERENCES medicamento(id_medicamento);

-- FK: RECIBO
ALTER TABLE recibo
ADD CONSTRAINT fk_recibo_tutor 
FOREIGN KEY (id_tutor) REFERENCES tutor(id_tutor);

-- FK: ITEM_RECIBO
ALTER TABLE item_recibo
ADD CONSTRAINT fk_item_recibo 
FOREIGN KEY (id_recibo) REFERENCES recibo(id_recibo);

ALTER TABLE item_recibo
ADD CONSTRAINT fk_item_medicamento 
FOREIGN KEY (id_medicamento) REFERENCES medicamento(id_medicamento);
