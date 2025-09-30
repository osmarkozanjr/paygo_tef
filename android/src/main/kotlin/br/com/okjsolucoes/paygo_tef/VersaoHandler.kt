package br.com.okjsolucoes.paygo_tef

import android.util.Log
import br.com.setis.interfaceautomacao.EntradaTransacao
import br.com.setis.interfaceautomacao.SaidaTransacao

object VersaoHandler {
    fun handle(
        entrada: EntradaTransacao,
        identificadorTransacao: String,
        operacaoStr: String
    ): Map<String, Any?> {
        val saida: SaidaTransacao? = TransacoesHelper.realizarTransacao(entrada)

        if (saida == null) {
            throw SaidaNulaException("Erro ao receber saida da transação $operacaoStr. Saída Nula.")
        }

        val idConfirmacaoTransacao = saida.obtemIdentificadorConfirmacaoTransacao()
        val dadosSaida = SaidaTransacaoHelper.extrairDados(saida)

        Log.d(
            "PaygoTef/VersaoHdlr",
            """
            ➤ Saída da transação $operacaoStr:
            - IdTransacaoAutomacao: $identificadorTransacao 
            - idConfirmacaoTransacao: $idConfirmacaoTransacao
            - Mensagem Resultado: ${dadosSaida["mensagemResultado"]}
            - Resultado Transacao (código): ${dadosSaida["resultadoTransacao"]}
            - NsuLocal: ${dadosSaida["nsuLocal"]}
            - NsuHost: ${dadosSaida["nsuHost"]}
            """.trimIndent()
        )

        val retorno = mutableMapOf<String, Any?>()
        retorno["idTransacao"] = identificadorTransacao
        retorno["idConfirmacaoTransacao"] = idConfirmacaoTransacao
        retorno["mensagem_saida"] = dadosSaida["mensagemResultado"]
        retorno["resultadoTransacao"] = dadosSaida["resultadoTransacao"]
        retorno["viasImpressao"] = dadosSaida["viasImpressaoDisponveis"]

        // Lógica específica da operação VERSAO
        val versoes = TransacoesHelper.obterVersoes()
        retorno["versaoApk"] = versoes?.obtemVersaoApk() ?: "N/A"
        retorno["versaoLib"] = versoes?.obtemVersaoBiblioteca() ?: "N/A"

        if (saida.obtemResultadoTransacao() == 0) {
            retorno["status"] = "success"
            retorno["mensagem"] = "Operação $operacaoStr realizada com sucesso."
        } else {
            retorno["status"] = "error"
            retorno["mensagem"] = "Operação $operacaoStr falhou. Resultado PayGo: ${saida.obtemResultadoTransacao()}, Mensagem: ${dadosSaida["mensagemResultado"]}"
        }

        return retorno
    }
}
