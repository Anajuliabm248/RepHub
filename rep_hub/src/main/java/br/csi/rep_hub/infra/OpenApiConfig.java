package br.csi.rep_hub.infra;

import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.Operation;
import io.swagger.v3.oas.models.PathItem;
import io.swagger.v3.oas.models.Paths;
import io.swagger.v3.oas.models.Components;
import io.swagger.v3.oas.models.responses.ApiResponse;
import io.swagger.v3.oas.models.responses.ApiResponses;
import io.swagger.v3.oas.models.security.SecurityRequirement;
import io.swagger.v3.oas.models.security.SecurityScheme;
import org.springdoc.core.customizers.OpenApiCustomizer;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class OpenApiConfig {
    private static final String BEARER_AUTH = "bearerAuth";

    @Bean
    OpenAPI repHubOpenApi() {
        SecurityScheme bearerJwt = new SecurityScheme()
                .name(BEARER_AUTH)
                .type(SecurityScheme.Type.HTTP)
                .scheme("bearer")
                .bearerFormat("JWT")
                .description("Token devolvido por POST /login. Informe somente o JWT; " +
                        "o prefixo Bearer é acrescentado pelo cliente OpenAPI.");
        return new OpenAPI().components(
                new Components().addSecuritySchemes(BEARER_AUTH, bearerJwt));
    }

    /**
     * Mantém as respostas transversais e o requisito JWT coerentes com o
     * SecurityFilterChain, inclusive quando um novo endpoint é adicionado.
     * As respostas específicas declaradas nos controllers têm precedência.
     */
    @Bean
    OpenApiCustomizer completarOperacoesOpenApi() {
        return openApi -> {
            Paths paths = openApi.getPaths();
            if (paths == null) {
                return;
            }
            paths.forEach((path, item) -> item.readOperationsMap().forEach((metodo, operacao) ->
                    completarOperacao(path, metodo, operacao)));
        };
    }

    private void completarOperacao(String path, PathItem.HttpMethod metodo, Operation operacao) {
        boolean publica = ehRotaPublica(path, metodo);
        if (publica) {
            operacao.setSecurity(null);
        } else {
            operacao.setSecurity(java.util.List.of(new SecurityRequirement().addList(BEARER_AUTH)));
        }

        ApiResponses respostas = operacao.getResponses();
        if (respostas == null) {
            respostas = new ApiResponses();
            operacao.setResponses(respostas);
        }

        respostas.putIfAbsent("400", resposta("Requisição, identificador ou parâmetros inválidos"));
        if (!publica || path.equals("/login")) {
            respostas.putIfAbsent("401", resposta("Credenciais ausentes, inválidas ou conta inativa"));
        }
        if (!publica) {
            respostas.putIfAbsent("403", resposta("Usuário autenticado sem permissão para a operação"));
        }
        if (path.contains("{") && !path.equals("/login")) {
            respostas.putIfAbsent("404", resposta("Recurso não encontrado"));
        }
        if (metodo != PathItem.HttpMethod.GET && metodo != PathItem.HttpMethod.HEAD) {
            respostas.putIfAbsent("409", resposta("Operação incompatível com o estado atual ou com os dados existentes"));
        }

        corrigirRespostaDeSucesso(path, metodo, respostas);
    }

    private void corrigirRespostaDeSucesso(String path, PathItem.HttpMethod metodo,
                                            ApiResponses respostas) {
        if (metodo == PathItem.HttpMethod.DELETE) {
            respostas.remove("200");
            respostas.putIfAbsent("204", resposta("Operação concluída sem conteúdo de resposta"));
            return;
        }

        if (metodo == PathItem.HttpMethod.POST && criaRecurso(path)) {
            ApiResponse respostaInferida = respostas.remove("200");
            respostas.putIfAbsent("201", respostaInferida == null
                    ? resposta("Recurso criado") : respostaInferida);
        }
    }

    private boolean criaRecurso(String path) {
        return path.equals("/usuario")
                || path.equals("/republica")
                || path.startsWith("/convite/republica/")
                || path.startsWith("/tarefa/republica/")
                || path.startsWith("/atribuicao-tarefa/tarefa/")
                || path.startsWith("/aviso/republica/")
                || path.startsWith("/despesa/republica/")
                || path.startsWith("/pagamento/parcela/");
    }

    private boolean ehRotaPublica(String path, PathItem.HttpMethod metodo) {
        return metodo == PathItem.HttpMethod.POST
                && (path.equals("/login") || path.equals("/usuario"));
    }

    private ApiResponse resposta(String descricao) {
        return new ApiResponse().description(descricao);
    }
}
