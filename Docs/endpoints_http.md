# Métodos HTTP da API RepHub

Este documento lista os endpoints expostos pelos controllers da aplicação.

- URL local base: `http://localhost:8081`
- Swagger UI: `http://localhost:8081/swagger-ui.html`
- Autenticação: envie o JWT no cabeçalho `Authorization: Bearer <token>`.
- Rotas públicas: somente `POST /login` e `POST /usuario`. Todas as demais exigem autenticação.
- `{id}` representa o identificador numérico interno; `{uuid}` representa o identificador público UUID.

## Autenticação

| Método | URL | O que faz |
| --- | --- | --- |
| `POST` | `/login` | Valida e-mail e senha de uma conta ativa e devolve o token JWT usado nas rotas protegidas. |

## Usuários e contas

| Método | URL | O que faz | Valores |
| --- | --- | --- | --- |
| `POST` | `/usuario` | Cadastra uma conta ativa com nome, e-mail e senha. A senha é armazenada como hash. | nome, email, senha |
| `GET` | `/usuario/me` | Retorna os dados da conta autenticada. ||
| `GET` | `/usuario/{id}` | Consulta a própria conta pelo ID numérico. ||
| `GET` | `/usuario/uuid/{uuid}` | Consulta a própria conta pelo UUID. | |
| `PUT` | `/usuario/{id}` | Atualiza nome, e-mail e, opcionalmente, senha da própria conta identificada pelo ID. | nome, email, senha |
| `PUT` | `/usuario/uuid/{uuid}` | Atualiza nome, e-mail e, opcionalmente, senha da própria conta identificada pelo UUID. | nome, email, senha |
| `DELETE` | `/usuario/{id}` | Desativa a própria conta pelo ID, preservando o histórico. A operação é bloqueada por dívidas, pagamentos pendentes ou pela regra do último administrador. |
| `DELETE` | `/usuario/uuid/{uuid}` | Desativa a própria conta pelo UUID, com as mesmas validações da desativação por ID. |

## Repúblicas

| Método | URL | O que faz | Valores|
| --- | --- | --- | --- |
| `GET` | `/republica/listar` | Lista as repúblicas ativas das quais o usuário autenticado participa. ||
| `GET` | `/republica/{id}` | Consulta uma república ativa da qual o usuário participa, usando o ID. ||
| `GET` | `/republica/uuid/{uuid}` | Consulta uma república ativa da qual o usuário participa, usando o UUID. | |
| `POST` | `/republica` | Cria uma república e registra o usuário fundador como administrador, na mesma transação. | nome, descricao |
| `PUT` | `/republica/{id}` | Atualiza nome e descrição da república pelo ID. Exige administrador ativo. | nome, descricao |
| `PUT` | `/republica/uuid/{uuid}` | Atualiza nome e descrição da república pelo UUID. Exige administrador ativo. ||
| `GET` | `/republica/{id}/analise-encerramento` | Informa parcelas em aberto, pagamentos pendentes e as consequências antes do encerramento definitivo. Exige administrador ativo. ||
| `DELETE` | `/republica/{id}` | Encerra definitivamente a república, suas participações ativas, convites utilizáveis e atribuições pendentes. Pendências financeiras são preservadas. ||

## Participações e papéis

| Método | URL | O que faz | Valores |
| --- | --- | --- | --- |
| `GET` | `/participacao/listar` | Lista as participações ativas da república do usuário autenticado. ||
| `GET` | `/participacao/{id}` | Consulta uma participação da própria república pelo ID. ||
| `GET` | `/participacao/uuid/{uuid}` | Consulta uma participação da própria república pelo UUID. ||
| `PUT` | `/participacao/{id}/papel` | Altera o papel de uma participação ativa pelo ID. Exige administrador e preserva a regra do último administrador. | papel (MORADOR/ADMINISTRADOR) |
| `PUT` | `/participacao/uuid/{uuid}/papel` | Altera o papel de uma participação ativa pelo UUID, com as mesmas validações. | papel (MORADOR/ADMINISTRADOR)|
| `DELETE` | `/participacao/{id}` | Registra a saída voluntária do titular ou a remoção por administrador e cancela atribuições pendentes. ||

## Convites

| Método | URL | O que faz | valores |
| --- | --- | --- | --- |
| `POST` | `/convite/republica/{republicaId}` | Emite um convite único, de uso único e válido por 48 horas. Exige administrador ativo. | republicaId |
| `GET` | `/convite/republica/{republicaId}` | Lista os convites da república, incluindo utilizados, cancelados e expirados. Exige administrador. ||
| `GET` | `/convite/{id}` | Consulta um convite administrado pelo usuário, usando o ID. ||
| `GET` | `/convite/uuid/{uuid}` | Consulta um convite administrado pelo usuário, usando o UUID. ||
| `GET` | `/convite/codigo/{codigo}` | Consulta um convite pelo código para que uma conta ativa confira sua situação antes do uso. ||
| `POST` | `/convite/consumir` | Consome o código e cria uma participação de morador na mesma transação. |codigo |
| `DELETE` | `/convite/{id}` | Cancela pelo ID um convite ainda disponível e não expirado. Exige administrador ativo. ||
| `DELETE` | `/convite/uuid/{uuid}` | Cancela pelo UUID um convite ainda disponível e não expirado. Exige administrador ativo. ||

## Tarefas domésticas

| Método | URL | O que faz | Valores |
| --- | --- | --- | --- |
| `POST` | `/tarefa/republica/{republicaId}` | Cria uma tarefa inicialmente sem responsáveis. Qualquer participante ativo pode criar. | titulo, descricao, prazo |
| `GET` | `/tarefa/republica/{republicaId}` | Lista as tarefas pendentes ou concluídas da república; tarefas canceladas ficam fora da lista. ||
| `GET` | `/tarefa/{id}` | Consulta uma tarefa e o histórico de suas atribuições pelo ID. ||
| `GET` | `/tarefa/uuid/{uuid}` | Consulta uma tarefa e o histórico de suas atribuições pelo UUID. ||
| `PUT` | `/tarefa/{id}` | Edita título, descrição e prazo de uma tarefa pendente pelo ID. Exige criador ativo ou administrador. |titulo, descricao, prazo |
| `PUT` | `/tarefa/uuid/{uuid}` | Edita uma tarefa pendente pelo UUID, com as mesmas permissões. |titulo, descricao, prazo |
| `DELETE` | `/tarefa/{id}` | Cancela logicamente a tarefa pelo ID e cancela suas atribuições pendentes, preservando as concluídas. ||
| `DELETE` | `/tarefa/uuid/{uuid}` | Cancela logicamente a tarefa pelo UUID e preserva o histórico. ||

## Atribuições de tarefas

| Método | URL | O que faz | Valores|
| --- | --- | --- |--- |
| `POST` | `/atribuicao-tarefa/tarefa/{tarefaId}` | Atribui um participante ativo a uma tarefa pendente. | participacaoResponsavelId |
| `GET` | `/atribuicao-tarefa/{id}` | Consulta uma atribuição pelo ID. ||
| `GET` | `/atribuicao-tarefa/uuid/{uuid}` | Consulta uma atribuição pelo UUID. ||
| `PUT` | `/atribuicao-tarefa/{id}/concluir` | Marca a atribuição como concluída pelo ID. Somente o responsável ativo pode concluir. |id|
| `PUT` | `/atribuicao-tarefa/uuid/{uuid}/concluir` | Marca a atribuição como concluída pelo UUID. Somente o responsável ativo pode concluir. |uuid|
| `PUT` | `/atribuicao-tarefa/{id}/reabrir` | Desfaz a conclusão da atribuição pelo ID. Somente o responsável ativo pode reabrir. |id |
| `PUT` | `/atribuicao-tarefa/uuid/{uuid}/reabrir` | Desfaz a conclusão da atribuição pelo UUID. Somente o responsável ativo pode reabrir. |uuid|
| `DELETE` | `/atribuicao-tarefa/{id}` | Cancela uma atribuição pendente pelo ID. Exige responsabilidade, autoria da atribuição ou administração. ||
| `DELETE` | `/atribuicao-tarefa/uuid/{uuid}` | Cancela uma atribuição pendente pelo UUID, com as mesmas permissões. ||

## Quadro de avisos

| Método | URL | O que faz | Valores |
| --- | --- | --- |---|
| `POST` | `/aviso/republica/{republicaId}` | Publica um aviso no quadro da república. Exige participação ativa. | titulo, mensagem |
| `GET` | `/aviso/republica/{republicaId}` | Lista somente os avisos visíveis da república. | |
| `GET` | `/aviso/{id}` | Consulta um aviso visível pelo ID. ||
| `GET` | `/aviso/uuid/{uuid}` | Consulta um aviso visível pelo UUID. ||
| `PUT` | `/aviso/{id}` | Edita um aviso visível pelo ID. Ação exclusiva do autor enquanto sua participação estiver ativa. |titulo, mensagem|
| `PUT` | `/aviso/uuid/{uuid}` | Edita um aviso visível pelo UUID, com as mesmas permissões. |titulo, mensagem|
| `DELETE` | `/aviso/{id}` | Oculta um aviso pelo ID sem apagar seu conteúdo. Exige autor ativo ou administrador. ||
| `DELETE` | `/aviso/uuid/{uuid}` | Oculta um aviso pelo UUID sem apagar seu conteúdo. Exige autor ativo ou administrador. ||
| `PATCH` | `/aviso/{id}/restaurar` | Restaura um aviso oculto pelo ID. Exige autor ativo ou administrador. ||
| `PATCH` | `/aviso/uuid/{uuid}/restaurar` | Restaura um aviso oculto pelo UUID, com as mesmas permissões. ||

## Despesas e parcelas

| Método | URL | O que faz | Valores |
| --- | --- | --- | --- |
| `POST` | `/despesa/republica/{republicaId}` | Cria uma despesa e seu rateio na mesma transação. Exige participante ativo. |titulo, descricao, valorTotal, dataReferencia, dataVencimento, categoria, tipoDIvisao, parcelas(participacaoUuid, valor) |
| `GET` | `/despesa/republica/{republicaId}` | Lista as despesas da república acessível ao usuário. ||
| `GET` | `/despesa/{id}` | Consulta uma despesa pelo ID. ||
| `GET` | `/despesa/uuid/{uuid}` | Consulta uma despesa pelo UUID. ||
| `GET` | `/despesa/parcela/{id}` | Consulta uma parcela de despesa pelo ID. ||
| `GET` | `/despesa/parcela/uuid/{uuid}` | Consulta uma parcela de despesa pelo UUID. ||
| `GET` | `/despesa/participacao/{participacaoId}/parcelas` | Lista as parcelas de uma participação pelo ID, mantendo o acesso financeiro permitido ao ex-morador. ||
| `GET` | `/despesa/participacao/uuid/{participacaoUuid}/parcelas` | Lista as parcelas de uma participação pelo UUID. ||
| `PUT` | `/despesa/{id}` | Altera dados e, quando permitido, o rateio da despesa pelo ID. Exige criador ativo ou administrador. |titulo, descricao, valorTotal, dataReferencia, dataVencimento, categoria, tipoDIvisao, parcelas(participacaoUuid, valor)|
| `PUT` | `/despesa/uuid/{uuid}` | Altera a despesa pelo UUID, respeitando pagamentos existentes e as regras do rateio. |titulo, descricao, valorTotal, dataReferencia, dataVencimento, categoria, tipoDIvisao, parcelas(participacaoUuid, valor) |
| `DELETE` | `/despesa/{id}` | Cancela definitivamente uma despesa pelo ID e cancela seus pagamentos pendentes. ||
| `DELETE` | `/despesa/uuid/{uuid}` | Cancela definitivamente uma despesa pelo UUID e preserva os registros históricos. ||

## Pagamentos

| Método | URL | O que faz | Valores |
| --- | --- | --- | --- |
| `POST` | `/pagamento/parcela/{parcelaId}` | Registra, pelo ID da parcela, um pagamento inicialmente pendente. Somente o devedor pode registrar. |valor, dataPagamento, forma, finalidade, destinatario, observacao |
| `POST` | `/pagamento/parcela/uuid/{parcelaUuid}` | Registra um pagamento pendente usando o UUID da parcela. |valor, dataPagamento, forma, finalidade, destinatario, observacao |
| `GET` | `/pagamento/parcela/{parcelaId}` | Lista os pagamentos registrados para uma parcela. ||
| `GET` | `/pagamento/{id}` | Consulta um pagamento pelo ID. ||
| `GET` | `/pagamento/uuid/{uuid}` | Consulta um pagamento pelo UUID. ||
| `PUT` | `/pagamento/{id}` | Edita os dados de um pagamento ainda pendente pelo ID. Somente o devedor pode editar. |valor, dataPagamento, forma, finalidade, destinatario, observacao |
| `PUT` | `/pagamento/uuid/{uuid}` | Edita um pagamento ainda pendente pelo UUID. |valor, dataPagamento, forma, finalidade, destinatario, observacao |
| `DELETE` | `/pagamento/{id}` | Cancela um pagamento pendente pelo ID. Exige motivo e permissão de devedor ou administrador. ||
| `DELETE` | `/pagamento/uuid/{uuid}` | Cancela um pagamento pendente pelo UUID, exigindo motivo. ||
| `PATCH` | `/pagamento/{id}/confirmar` | Confirma um pagamento pelo ID. Exige administrador ativo e revalida o saldo sob bloqueio. ||
| `PATCH` | `/pagamento/uuid/{uuid}/confirmar` | Confirma um pagamento pelo UUID, com revalidação do saldo. ||

## Extratos e indicadores financeiros

| Método | URL | O que faz |
| --- | --- | --- |
| `GET` | `/extrato/individual/republica/{republicaId}` | Consulta o extrato do próprio usuário. Aceita os parâmetros `periodo`, `mes`, `inicio`, `fim`, `ano` e `participacaoUuid`; este último pode ser repetido. |
| `GET` | `/extrato/coletivo/republica/{republicaId}` | Consulta o extrato e os indicadores coletivos. Exige participante ativo e aceita `periodo`, `mes`, `inicio`, `fim` e `ano`. |

### Filtros dos extratos

O parâmetro `periodo` é obrigatório e aceita:

| Valor | Parâmetros complementares |
| --- | --- |
| `MES` | `mes=AAAA-MM` |
| `INTERVALO` | `inicio=AAAA-MM&fim=AAAA-MM` |
| `ANO` | `ano=AAAA` |
| `TODO` | Nenhum parâmetro de data adicional. |

Exemplo:

```http
GET /extrato/individual/republica/1?periodo=INTERVALO&inicio=2026-01&fim=2026-06
Authorization: Bearer <token>
```

## Exemplos de body para o Postman

Use a URL base http://localhost:8081. Nas rotas protegidas, selecione
**Authorization > Bearer Token** e informe o token retornado pelo login.

As rotas GET, PATCH e DELETE não possuem body. Para elas,
basta usar o método, a URL e o token indicados nas tabelas anteriores.

### Dados disponíveis para teste

A migration V23 cria estes usuários, todos com a senha teste1234:

| Perfil | E-mail | Token sugerido |
| --- | --- | --- |
| Administrador | admin@rephub.local | tokenAdmin |
| Morador | morador@rephub.local | tokenMorador |
| Usuário sem república | livre@rephub.local | tokenLivre |

Principais identificadores:

| Recurso | ID | UUID ou código |
| --- | ---: | --- |
| República | 9001 | 10000000-0000-0000-0000-000000009001 |
| Participação do administrador | 9001 | 20000000-0000-0000-0000-000000009001 |
| Participação do morador | 9002 | 20000000-0000-0000-0000-000000009002 |
| Convite | 9001 | 30000000-0000-0000-0000-000000009001 / REP-TESTE1 |
| Tarefa | 9001 | 40000000-0000-0000-0000-000000009001 |
| Atribuição | 9001 | 41000000-0000-0000-0000-000000009001 |
| Aviso | 9001 | 50000000-0000-0000-0000-000000009001 |
| Despesa editável | 9001 | 60000000-0000-0000-0000-000000009001 |
| Parcela do morador | 9002 | 61000000-0000-0000-0000-000000009002 |
| Pagamento pendente | 9002 | 70000000-0000-0000-0000-000000009002 |

### Autenticação

POST /login

~~~json
{
  "email": "admin@rephub.local",
  "senha": "teste1234"
}
~~~

Troque o e-mail por morador@rephub.local ou livre@rephub.local para obter os
outros tokens.

### Usuários

POST /usuario

~~~json
{
  "nome": "Usuário Teste",
  "email": "usuario.teste@rephub.local",
  "senha": "teste1234"
}
~~~

PUT /usuario/{id} e PUT /usuario/uuid/{uuid}

~~~json
{
  "nome": "Usuário Atualizado",
  "email": "livre@rephub.local",
  "senha": "teste1234"
}
~~~

### Repúblicas

POST /republica, PUT /republica/{id} e PUT /republica/uuid/{uuid}

~~~json
{
  "nome": "República Teste",
  "descricao": "Descrição de teste"
}
~~~

### Participações

PUT /participacao/{id}/papel e PUT /participacao/uuid/{uuid}/papel

~~~json
{
  "papel": "MORADOR"
}
~~~

Valores aceitos para papel: MORADOR e ADMINISTRADOR.

### Convites

POST /convite/republica/{republicaId} não possui body.

POST /convite/consumir

~~~json
{
  "codigo": "REP-TESTE1"
}
~~~

### Tarefas domésticas

POST /tarefa/republica/{republicaId}, PUT /tarefa/{id} e
PUT /tarefa/uuid/{uuid}

~~~json
{
  "titulo": "Limpar a cozinha",
  "descricao": "Descrição de teste",
  "prazo": "2026-12-10T18:00:00Z"
}
~~~

### Atribuições de tarefas

POST /atribuicao-tarefa/tarefa/{tarefaId}

~~~json
{
  "participacaoResponsavelId": 9002
}
~~~

As ações concluir e reabrir não possuem body.

### Quadro de avisos

POST /aviso/republica/{republicaId}, PUT /aviso/{id} e
PUT /aviso/uuid/{uuid}

~~~json
{
  "titulo": "Aviso de teste",
  "mensagem": "Mensagem de teste"
}
~~~

As ações ocultar e restaurar não possuem body.

### Despesas

POST /despesa/republica/{republicaId}, PUT /despesa/{id} e
PUT /despesa/uuid/{uuid}

~~~json
{
  "titulo": "Mercado de teste",
  "descricao": "Compra de itens básicos",
  "valorTotal": 100.00,
  "dataReferencia": "2026-12-01",
  "dataVencimento": "2026-12-10",
  "categoria": "MERCADO",
  "tipoDivisao": "IGUAL",
  "parcelas": [
    {
      "participacaoUuid": "20000000-0000-0000-0000-000000009001",
      "valor": 50.00
    },
    {
      "participacaoUuid": "20000000-0000-0000-0000-000000009002",
      "valor": 50.00
    }
  ]
}
~~~

Categorias aceitas: ALUGUEL, AGUA, ENERGIA, INTERNET, MERCADO, LIMPEZA,
MANUTENCAO, LAZER e OUTROS.

Tipos de divisão aceitos: IGUAL e PERSONALIZADA.

### Pagamentos

POST /pagamento/parcela/{parcelaId},
POST /pagamento/parcela/uuid/{parcelaUuid}, PUT /pagamento/{id} e
PUT /pagamento/uuid/{uuid}

~~~json
{
  "valor": 20.00,
  "dataPagamento": "2026-12-03",
  "forma": "PIX",
  "finalidade": "CONTRIBUICAO",
  "destinatario": "República Teste",
  "observacao": "Pagamento de teste"
}
~~~

Formas aceitas: PIX, DINHEIRO, TRANSFERENCIA, CARTAO e OUTRO.

Finalidades aceitas: CONTRIBUICAO e REEMBOLSO.

DELETE /pagamento/{id} e DELETE /pagamento/uuid/{uuid}

~~~json
{
  "motivo": "Cancelamento de teste"
}
~~~

As ações de confirmação não possuem body.

### Ordem recomendada para operações que alteram dados

Rotas equivalentes por ID e UUID são alternativas; não execute as duas sobre o
mesmo registro sem restaurar o banco. Para testar fluxos dependentes:

1. Conclua uma atribuição antes de reabri-la.
2. Oculte um aviso antes de restaurá-lo.
3. Edite um pagamento pendente antes de confirmá-lo ou cancelá-lo.
4. Execute exclusões e encerramentos por último.
5. Criar uma república e consumir um convite com o usuário livre são alternativas,
   pois ambas criam uma participação ativa.
