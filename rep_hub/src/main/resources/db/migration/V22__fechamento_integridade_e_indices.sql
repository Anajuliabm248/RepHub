-- Reforca no banco as invariantes que tambem sao verificadas pelos services.
-- NOT VALID preserva registros legados eventualmente incompletos, mas o
-- PostgreSQL passa a exigir as regras em toda insercao ou alteracao nova.

ALTER TABLE usuarios
    ADD CONSTRAINT ck_usuarios_cadastro
        CHECK (data_cadastro IS NOT NULL) NOT VALID;

ALTER TABLE republica
    ADD CONSTRAINT ck_republica_cadastro
        CHECK (data_criacao IS NOT NULL) NOT VALID;

ALTER TABLE participacao
    ADD CONSTRAINT ck_participacao_estado
        CHECK (papel IN ('MORADOR', 'ADMINISTRADOR')
            AND status IN ('ATIVO', 'INATIVO')
            AND data_entrada IS NOT NULL
            AND ((status = 'ATIVO' AND data_saida IS NULL)
                OR (status = 'INATIVO' AND data_saida IS NOT NULL
                    AND data_saida >= data_entrada))) NOT VALID;

ALTER TABLE convite
    ADD CONSTRAINT ck_convite_datas
        CHECK (data_expiracao > data_criacao
            AND (data_utilizacao IS NULL OR data_utilizacao >= data_criacao)
            AND (data_cancelamento IS NULL OR data_cancelamento >= data_criacao)) NOT VALID;

ALTER TABLE despesa
    ADD CONSTRAINT ck_despesa_dados_obrigatorios
        CHECK (republica_id IS NOT NULL
            AND criador_id IS NOT NULL
            AND data_referencia IS NOT NULL
            AND data_vencimento IS NOT NULL
            AND data_criacao IS NOT NULL
            AND categoria IN ('ALUGUEL', 'AGUA', 'ENERGIA', 'INTERNET', 'MERCADO',
                              'LIMPEZA', 'MANUTENCAO', 'LAZER', 'OUTROS')
            AND tipo_divisao IN ('IGUAL', 'PERSONALIZADA')) NOT VALID;

ALTER TABLE aviso
    ADD CONSTRAINT ck_aviso_dados_obrigatorios
        CHECK (republica_id IS NOT NULL
            AND autor_participacao_id IS NOT NULL
            AND data_publicacao IS NOT NULL
            AND (data_edicao IS NULL OR data_edicao >= data_publicacao)
            AND (data_remocao IS NULL OR data_remocao >= data_publicacao)) NOT VALID;

ALTER TABLE tarefa
    ADD CONSTRAINT ck_tarefa_dados_obrigatorios
        CHECK (republica_id IS NOT NULL
            AND criador_participacao_id IS NOT NULL
            AND data_criacao IS NOT NULL
            AND (data_cancelamento IS NULL OR data_cancelamento >= data_criacao)) NOT VALID;

CREATE INDEX ix_participacao_republica_status_papel
    ON participacao (republica_id, status, papel, id);

CREATE INDEX ix_participacao_usuario_republica_entrada
    ON participacao (usuario_id, republica_id, data_entrada, id);

CREATE INDEX ix_convite_republica_status
    ON convite (republica_id, status, id DESC);

CREATE INDEX ix_pagamento_status_data_parcela
    ON pagamento (status, data_pagamento, parcela_id);
