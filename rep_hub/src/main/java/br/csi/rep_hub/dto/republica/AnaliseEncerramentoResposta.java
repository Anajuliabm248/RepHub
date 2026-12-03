package br.csi.rep_hub.dto.republica;

public record AnaliseEncerramentoResposta(
        boolean possuiPendencias,
        long parcelasEmAberto,
        long pagamentosPendentes,
        String aviso
) {
    public static AnaliseEncerramentoResposta de(long parcelasEmAberto,
                                                  long pagamentosPendentes) {
        boolean possuiPendencias = parcelasEmAberto > 0 || pagamentosPendentes > 0;
        String aviso = possuiPendencias
                ? "O encerramento é definitivo e será permitido, mas as pendências serão preservadas. " +
                  "Elas continuarão bloqueando a desativação da conta do devedor e não poderão ser " +
                  "regularizadas pela aplicação depois que a república for encerrada."
                : "O encerramento é definitivo. Participações ativas, convites utilizáveis e " +
                  "atribuições pendentes serão encerrados ou cancelados.";
        return new AnaliseEncerramentoResposta(
                possuiPendencias, parcelasEmAberto, pagamentosPendentes, aviso);
    }
}
