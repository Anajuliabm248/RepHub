-- Dados mínimos e determinísticos para facilitar testes locais e no Postman.
-- Todos os usuários abaixo usam a senha: teste1234

INSERT INTO usuarios (id, uuid, nome, email, senha, data_cadastro, ativo)
VALUES
    (9001, '00000000-0000-0000-0000-000000009001', 'Admin Teste',
     'admin@rephub.local', '$2b$10$8RJOo.JYFpi3EHZheI2TjuKSxiMjE04R6.wLgczEmcffGBR/.8et.',
     CURRENT_TIMESTAMP, TRUE),
    (9002, '00000000-0000-0000-0000-000000009002', 'Morador Teste',
     'morador@rephub.local', '$2b$10$8RJOo.JYFpi3EHZheI2TjuKSxiMjE04R6.wLgczEmcffGBR/.8et.',
     CURRENT_TIMESTAMP, TRUE),
    (9003, '00000000-0000-0000-0000-000000009003', 'Usuário Livre',
     'livre@rephub.local', '$2b$10$8RJOo.JYFpi3EHZheI2TjuKSxiMjE04R6.wLgczEmcffGBR/.8et.',
     CURRENT_TIMESTAMP, TRUE);

INSERT INTO republica (id, uuid, nome, descricao, data_criacao, ativa)
VALUES (9001, '10000000-0000-0000-0000-000000009001', 'República Teste',
        'Dados mínimos para validação local', CURRENT_TIMESTAMP, TRUE);

INSERT INTO participacao
    (id, uuid, data_entrada, status, papel, usuario_id, republica_id, data_saida)
VALUES
    (9001, '20000000-0000-0000-0000-000000009001', CURRENT_TIMESTAMP,
     'ATIVO', 'ADMINISTRADOR', 9001, 9001, NULL),
    (9002, '20000000-0000-0000-0000-000000009002', CURRENT_TIMESTAMP,
     'ATIVO', 'MORADOR', 9002, 9001, NULL);

INSERT INTO convite
    (id, uuid, codigo, data_criacao, data_expiracao, data_cancelamento, status,
     cancelado_por_participacao_id, republica_id, emissor_participacao_id,
     utilizado_por_usuario_id, participacao_criada_id, data_utilizacao)
VALUES
    (9001, '30000000-0000-0000-0000-000000009001', 'REP-TESTE1',
     CURRENT_TIMESTAMP, CURRENT_TIMESTAMP + INTERVAL '48 hours', NULL, 'DISPONIVEL',
     NULL, 9001, 9001, NULL, NULL, NULL);

INSERT INTO tarefa
    (id, uuid, republica_id, titulo, descricao, data_criacao, prazo,
     data_cancelamento, criador_participacao_id, autor_cancelamento_id)
VALUES
    (9001, '40000000-0000-0000-0000-000000009001', 9001, 'Limpar a cozinha',
     'Tarefa simples criada pela migration de teste', CURRENT_TIMESTAMP,
     CURRENT_TIMESTAMP + INTERVAL '7 days', NULL, 9001, NULL);

INSERT INTO atribuicao_tarefa
    (id, uuid, tarefa_id, participacao_responsavel_id, autor_atribuicao_id,
     status, data_atribuicao, data_conclusao, data_cancelamento, autor_cancelamento_id)
VALUES
    (9001, '41000000-0000-0000-0000-000000009001', 9001, 9002, 9001,
     'PENDENTE', CURRENT_TIMESTAMP, NULL, NULL, NULL);

INSERT INTO aviso
    (id, uuid, republica_id, titulo, mensagem, data_publicacao, data_edicao,
     data_remocao, autor_participacao_id, ocultado_por_participacao_id)
VALUES
    (9001, '50000000-0000-0000-0000-000000009001', 9001, 'Aviso de teste',
     'Este aviso foi criado pela migration de dados mínimos.', CURRENT_TIMESTAMP,
     NULL, NULL, 9002, NULL);

-- A primeira despesa não possui pagamentos e pode ser usada nos testes de edição
-- e exclusão. A segunda possui pagamentos para alimentar consultas e extratos.
INSERT INTO despesa
    (id, uuid, titulo, descricao, valor_total, data_referencia, data_vencimento,
     data_criacao, data_cancelamento, categoria, tipo_divisao, republica_id,
     criador_id, cancelada_por_id)
VALUES
    (9001, '60000000-0000-0000-0000-000000009001', 'Mercado de teste',
     'Despesa sem pagamentos para testes de alteração', 100.00,
     CURRENT_DATE - 30, CURRENT_DATE - 20, CURRENT_TIMESTAMP, NULL,
     'MERCADO', 'IGUAL', 9001, 9001, NULL),
    (9002, '60000000-0000-0000-0000-000000009002', 'Internet de teste',
     'Despesa com pagamentos para consultas e extratos', 60.00,
     CURRENT_DATE - 60, CURRENT_DATE - 50, CURRENT_TIMESTAMP, NULL,
     'INTERNET', 'IGUAL', 9001, 9001, NULL);

INSERT INTO parcela_despesa
    (id, uuid, despesa_id, participacao_id, valor, incluida)
VALUES
    (9001, '61000000-0000-0000-0000-000000009001', 9001, 9001, 50.00, TRUE),
    (9002, '61000000-0000-0000-0000-000000009002', 9001, 9002, 50.00, TRUE),
    (9003, '61000000-0000-0000-0000-000000009003', 9002, 9001, 30.00, TRUE),
    (9004, '61000000-0000-0000-0000-000000009004', 9002, 9002, 30.00, TRUE);

INSERT INTO pagamento
    (id, uuid, parcela_id, valor, data_pagamento, data_registro, forma,
     finalidade, destinatario, observacao, status, confirmado_por_id,
     data_confirmacao, cancelado_por_id, data_cancelamento, motivo_cancelamento)
VALUES
    (9001, '70000000-0000-0000-0000-000000009001', 9004, 10.00,
     CURRENT_DATE - 45, CURRENT_TIMESTAMP, 'PIX', 'CONTRIBUICAO',
     'República Teste', 'Pagamento confirmado de teste', 'CONFIRMADO',
     9001, CURRENT_TIMESTAMP, NULL, NULL, NULL),
    (9002, '70000000-0000-0000-0000-000000009002', 9004, 5.00,
     CURRENT_DATE - 2, CURRENT_TIMESTAMP, 'DINHEIRO', 'CONTRIBUICAO',
     'República Teste', 'Pagamento pendente de teste', 'PENDENTE',
     NULL, NULL, NULL, NULL, NULL);

-- Evita colisões entre os IDs fixos acima e os próximos registros criados pela API.
SELECT setval(pg_get_serial_sequence('usuarios', 'id'), (SELECT MAX(id) FROM usuarios), TRUE);
SELECT setval(pg_get_serial_sequence('republica', 'id'), (SELECT MAX(id) FROM republica), TRUE);
SELECT setval(pg_get_serial_sequence('participacao', 'id'), (SELECT MAX(id) FROM participacao), TRUE);
SELECT setval(pg_get_serial_sequence('convite', 'id'), (SELECT MAX(id) FROM convite), TRUE);
SELECT setval(pg_get_serial_sequence('tarefa', 'id'), (SELECT MAX(id) FROM tarefa), TRUE);
SELECT setval(pg_get_serial_sequence('atribuicao_tarefa', 'id'), (SELECT MAX(id) FROM atribuicao_tarefa), TRUE);
SELECT setval(pg_get_serial_sequence('aviso', 'id'), (SELECT MAX(id) FROM aviso), TRUE);
SELECT setval(pg_get_serial_sequence('despesa', 'id'), (SELECT MAX(id) FROM despesa), TRUE);
SELECT setval(pg_get_serial_sequence('parcela_despesa', 'id'), (SELECT MAX(id) FROM parcela_despesa), TRUE);
SELECT setval(pg_get_serial_sequence('pagamento', 'id'), (SELECT MAX(id) FROM pagamento), TRUE);
