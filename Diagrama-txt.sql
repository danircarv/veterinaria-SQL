erDiagram
    TUTOR ||--o{ ANIMAL : possui
    TUTOR ||--o{ AGENDAMENTO : realiza
    ANIMAL ||--o{ AGENDAMENTO : tem
    ANIMAL ||--o{ PRONTUARIO : possui
    ANIMAL ||--o| INTERNACAO : pode_ter
    VETERINARIO ||--o{ PRONTUARIO : realiza
    VETERINARIO ||--o{ PROCEDIMENTO_CIRURGICO : executa
    PRONTUARIO ||--o{ SOLICITACAO_EXAME : contem
    PRONTUARIO ||--o| PROCEDIMENTO_CIRURGICO : pode_ter
    SOLICITACAO_EXAME ||--o{ RESULTADO_EXAME : gera
    INTERNACAO ||--o{ OBSERVACAO_INTERNACAO : tem
    LEITO ||--o{ INTERNACAO : aloca
    TUTOR ||--o{ RECIBO : recebe
    RECIBO ||--o{ ITEM_RECIBO : contem
    MEDICAMENTO ||--o{ MOVIMENTACAO_ESTOQUE : tem
    MEDICAMENTO ||--o{ ITEM_RECIBO : usado_em
    
    TUTOR {
        int id_tutor PK
        string nome_completo
        string cpf UK
        string telefone
        string endereco
    }
    
    ANIMAL {
        int id_animal PK
        int id_tutor FK
        string nome
        string especie
        string raca
        int idade
        string sexo
        decimal peso
        text historico_medico
    }
    
    AGENDAMENTO {
        int id_agendamento PK
        int id_tutor FK
        int id_animal FK
        date data_agendamento
        time hora_agendamento
        string motivo_consulta
        string status
    }
    
    VETERINARIO {
        int id_veterinario PK
        string nome
        string crmv
        string especialidade
        string telefone
    }
    
    PRONTUARIO {
        int id_prontuario PK
        int id_animal FK
        int id_veterinario FK
        datetime data_hora_atendimento
        text sintomas_relatados
        text exame_fisico
        text diagnostico
        text tratamento_prescrito
    }
    
    SOLICITACAO_EXAME {
        int id_solicitacao PK
        int id_prontuario FK
        string tipo_exame
        datetime data_solicitacao
        string status
    }
    
    RESULTADO_EXAME {
        int id_resultado PK
        int id_solicitacao FK
        datetime data_resultado
        text resultado
        string arquivo_anexo
    }
    
    PROCEDIMENTO_CIRURGICO {
        int id_procedimento PK
        int id_prontuario FK
        int id_veterinario FK
        datetime data_hora_procedimento
        string tipo_procedimento
        text descricao
        boolean termo_consentimento
    }
    
    LEITO {
        int id_leito PK
        string identificador UK
        string status
    }
    
    INTERNACAO {
        int id_internacao PK
        int id_animal FK
        int id_leito FK
        date data_entrada
        date previsao_alta
        date data_alta
        string motivo
    }
    
    OBSERVACAO_INTERNACAO {
        int id_observacao PK
        int id_internacao FK
        datetime data_hora
        text observacao
        text tratamento_administrado
    }
    
    MEDICAMENTO {
        int id_medicamento PK
        string nome
        string descricao
        int quantidade_estoque
        decimal valor_unitario
    }
    
    MOVIMENTACAO_ESTOQUE {
        int id_movimentacao PK
        int id_medicamento FK
        string tipo_movimentacao
        int quantidade
        datetime data_movimentacao
        string responsavel
    }
    
    RECIBO {
        int id_recibo PK
        int id_tutor FK
        datetime data_emissao
        decimal valor_total
        string forma_pagamento
        string status_pagamento
    }
    
    ITEM_RECIBO {
        int id_item PK
        int id_recibo FK
        string descricao_servico
        int id_medicamento FK
        int quantidade
        decimal valor_unitario
        decimal valor_total
    }
