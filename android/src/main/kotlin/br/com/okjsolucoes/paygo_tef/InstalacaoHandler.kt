package br.com.okjsolucoes.paygo_tef

import android.util.Log
import br.com.setis.interfaceautomacao.EntradaTransacao
import br.com.setis.interfaceautomacao.SaidaTransacao

object InstalacaoHandler {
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
            "PaygoTef/InstHdlr",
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
        retorno["nsuHost"] = dadosSaida["nsuHost"]
        retorno["nsuHostOriginal"] = dadosSaida["nsuHostOriginal"]
        retorno["nsuLocal"] = dadosSaida["nsuLocal"]
        retorno["nsuLocalIOriginal"] = dadosSaida["nsuLocalIOriginal"]
        retorno["viasImpressao"] = dadosSaida["viasImpressaoDisponveis"]

        if (saida.obtemResultadoTransacao() == 0) {
            retorno["status"] = "success"
            retorno["mensagem"] = "Operação $operacaoStr realizada com sucesso."

            // Adiciona os comprovantes ao retorno de sucesso
            retorno["comprovanteGraficoPortadorBase64"] = saida.obtemComprovanteGraficoPortador()
            retorno["comprovanteGrafLojistaBase64"] = saida.obtemComprovanteGraficoLojista()
            retorno["comprovanteCompletoString"] = saida.obtemComprovanteCompleto()?.firstOrNull()
            retorno["comprovanteReduzidoPortadorString"] = saida.obtemComprovanteReduzidoPortador()?.firstOrNull()
            retorno["comprovanteDifLojaString"] = saida.obtemComprovanteDiferenciadoLoja()?.firstOrNull()
            retorno["comprovanteDifPortadorString"] = saida.obtemComprovanteDiferenciadoPortador()?.firstOrNull()
        } else {
            retorno["status"] = "error"
            retorno["mensagem"] = "Operação $operacaoStr falhou. Resultado PayGo: ${saida.obtemResultadoTransacao()}, Mensagem: ${dadosSaida["mensagemResultado"]}"
        }

        return retorno
    }
}
