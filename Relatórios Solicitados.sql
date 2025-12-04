-- ========================================
-- RELATÓRIOS SQL
-- ========================================

USE clinica_veterinaria;

-- ========================================
-- RELATÓRIO 1: Agendamentos do Dia
-- Lista os agendamentos do dia atual com nome do pet, tutor e telefone
-- ========================================

SELECT 
    a.data_agendamento AS 'Data',
    a.hora_agendamento AS 'Hora',
    an.nome AS 'Nome do Pet',
    an.especie AS 'Espécie',
    t.nome_completo AS 'Nome do Tutor',
    t.telefone AS 'Telefone do Tutor',
    a.motivo_consulta AS 'Motivo da Consulta',
    a.status AS 'Status'
FROM agendamento a
INNER JOIN animal an ON a.id_animal = an.id_animal
INNER JOIN tutor t ON a.id_tutor = t.id_tutor
WHERE a.data_agendamento = CURDATE()
ORDER BY a.hora_agendamento;


-- ========================================
-- RELATÓRIO 2: Valores Recebidos no Mês Atual
-- Lista descritiva de cada valor que entrou na receita mensal
-- ========================================

SELECT 
    r.id_recibo AS 'Nº Recibo',
    r.data_emissao AS 'Data de Emissão',
    t.nome_completo AS 'Tutor',
    ir.descricao_servico AS 'Descrição do Serviço/Item',
    ir.quantidade AS 'Qtd',
    CONCAT('R$ ', FORMAT(ir.valor_unitario, 2, 'pt_BR')) AS 'Valor Unitário',
    CONCAT('R$ ', FORMAT(ir.valor_total, 2, 'pt_BR')) AS 'Valor Total',
    r.forma_pagamento AS 'Forma de Pagamento',
    r.status_pagamento AS 'Status'
FROM recibo r
INNER JOIN tutor t ON r.id_tutor = t.id_tutor
INNER JOIN item_recibo ir ON r.id_recibo = ir.id_recibo
WHERE MONTH(r.data_emissao) = MONTH(CURDATE())
  AND YEAR(r.data_emissao) = YEAR(CURDATE())
  AND r.status_pagamento = 'PAGO'
ORDER BY r.data_emissao DESC, r.id_recibo, ir.id_item;

-- Resumo do mês
SELECT 
    CONCAT('R$ ', FORMAT(SUM(r.valor_total), 2, 'pt_BR')) AS 'Total Recebido no Mês',
    COUNT(DISTINCT r.id_recibo) AS 'Quantidade de Recibos Pagos'
FROM recibo r
WHERE MONTH(r.data_emissao) = MONTH(CURDATE())
  AND YEAR(r.data_emissao) = YEAR(CURDATE())
  AND r.status_pagamento = 'PAGO';


-- ========================================
-- RELATÓRIO 3: Atendimentos por Veterinário
-- Lista todos os veterinários e seus atendimentos/procedimentos
-- ========================================

-- Atendimentos clínicos (prontuários)
SELECT 
    v.nome AS 'Veterinário',
    v.crmv AS 'CRMV',
    v.especialidade AS 'Especialidade',
    'CONSULTA' AS 'Tipo de Atendimento',
    p.data_hora_atendimento AS 'Data/Hora',
    an.nome AS 'Nome do Pet',
    an.especie AS 'Espécie',
    t.nome_completo AS 'Tutor',
    p.diagnostico AS 'Diagnóstico/Observação'
FROM veterinario v
INNER JOIN prontuario p ON v.id_veterinario = p.id_veterinario
INNER JOIN animal an ON p.id_animal = an.id_animal
INNER JOIN tutor t ON an.id_tutor = t.id_tutor

UNION ALL

-- Procedimentos cirúrgicos
SELECT 
    v.nome AS 'Veterinário',
    v.crmv AS 'CRMV',
    v.especialidade AS 'Especialidade',
    'CIRURGIA' AS 'Tipo de Atendimento',
    pc.data_hora_procedimento AS 'Data/Hora',
    an.nome AS 'Nome do Pet',
    an.especie AS 'Espécie',
    t.nome_completo AS 'Tutor',
    pc.tipo_procedimento AS 'Diagnóstico/Observação'
FROM veterinario v
INNER JOIN procedimento_cirurgico pc ON v.id_veterinario = pc.id_veterinario
INNER JOIN prontuario p ON pc.id_prontuario = p.id_prontuario
INNER JOIN animal an ON p.id_animal = an.id_animal
INNER JOIN tutor t ON an.id_tutor = t.id_tutor

ORDER BY 1, 5 DESC;

-- Resumo quantitativo por veterinário
SELECT 
    v.nome AS 'Veterinário',
    COUNT(DISTINCT p.id_prontuario) AS 'Total de Consultas',
    COUNT(DISTINCT pc.id_procedimento) AS 'Total de Cirurgias',
    COUNT(DISTINCT p.id_prontuario) + COUNT(DISTINCT pc.id_procedimento) AS 'Total Geral'
FROM veterinario v
LEFT JOIN prontuario p ON v.id_veterinario = p.id_veterinario
LEFT JOIN procedimento_cirurgico pc ON v.id_veterinario = pc.id_veterinario
GROUP BY v.id_veterinario, v.nome
ORDER BY 4 DESC;


-- ========================================
-- RELATÓRIO 4: Pets em Internação - Valores Pagos e Pendentes
-- Lista todos os pets internados com informações financeiras
-- ========================================

SELECT 
    i.id_internacao AS 'ID Internação',
    an.nome AS 'Nome do Pet',
    an.especie AS 'Espécie',
    an.raca AS 'Raça',
    t.nome_completo AS 'Tutor',
    t.telefone AS 'Telefone',
    l.identificador AS 'Leito',
    i.data_entrada AS 'Data Entrada',
    i.previsao_alta AS 'Previsão Alta',
    DATEDIFF(COALESCE(i.data_alta, CURDATE()), i.data_entrada) AS 'Dias Internado',
    i.motivo AS 'Motivo da Internação',
    
    -- Valores pagos
    CONCAT('R$ ', FORMAT(COALESCE(
        (SELECT SUM(r.valor_total) 
         FROM recibo r 
         WHERE r.id_tutor = t.id_tutor 
           AND r.status_pagamento = 'PAGO'
           AND r.data_emissao >= i.data_entrada
           AND (i.data_alta IS NULL OR r.data_emissao <= i.data_alta)
        ), 0), 2, 'pt_BR')
    ) AS 'Valores Pagos',
    
    -- Valores pendentes
    CONCAT('R$ ', FORMAT(COALESCE(
        (SELECT SUM(r.valor_total) 
         FROM recibo r 
         WHERE r.id_tutor = t.id_tutor 
           AND r.status_pagamento = 'PENDENTE'
           AND r.data_emissao >= i.data_entrada
           AND (i.data_alta IS NULL OR r.data_emissao <= i.data_alta)
        ), 0), 2, 'pt_BR')
    ) AS 'Valores Pendentes',
    
    -- Total geral
    CONCAT('R$ ', FORMAT(COALESCE(
        (SELECT SUM(r.valor_total) 
         FROM recibo r 
         WHERE r.id_tutor = t.id_tutor 
           AND r.data_emissao >= i.data_entrada
           AND (i.data_alta IS NULL OR r.data_emissao <= i.data_alta)
        ), 0), 2, 'pt_BR')
    ) AS 'Total Geral',
    
    CASE 
        WHEN i.data_alta IS NULL THEN 'EM INTERNAÇÃO'
        ELSE 'ALTA REALIZADA'
    END AS 'Status'
    
FROM internacao i
INNER JOIN animal an ON i.id_animal = an.id_animal
INNER JOIN tutor t ON an.id_tutor = t.id_tutor
INNER JOIN leito l ON i.id_leito = l.id_leito
WHERE i.data_alta IS NULL  -- Somente internações ativas
ORDER BY i.data_entrada DESC;


-- Detalhamento dos recibos relacionados às internações
SELECT 
    i.id_internacao AS 'ID Internação',
    an.nome AS 'Pet',
    r.id_recibo AS 'Nº Recibo',
    r.data_emissao AS 'Data',
    ir.descricao_servico AS 'Serviço/Item',
    CONCAT('R$ ', FORMAT(ir.valor_total, 2, 'pt_BR')) AS 'Valor',
    r.status_pagamento AS 'Status Pagamento'
FROM internacao i
INNER JOIN animal an ON i.id_animal = an.id_animal
INNER JOIN tutor t ON an.id_tutor = t.id_tutor
INNER JOIN recibo r ON r.id_tutor = t.id_tutor
INNER JOIN item_recibo ir ON r.id_recibo = ir.id_recibo
WHERE i.data_alta IS NULL
  AND r.data_emissao >= i.data_entrada
ORDER BY i.id_internacao, r.data_emissao, ir.id_item;
