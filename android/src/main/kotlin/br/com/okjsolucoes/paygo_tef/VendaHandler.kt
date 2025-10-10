package br.com.okjsolucoes.paygo_tef

import android.util.Log
import br.com.okjsolucoes.paygo_tef.TransacoesHelper
import br.com.setis.interfaceautomacao.Confirmacoes
import br.com.setis.interfaceautomacao.EntradaTransacao
import br.com.setis.interfaceautomacao.SaidaTransacao
import br.com.setis.interfaceautomacao.StatusTransacao


object VendaHandler {

    fun handle(
        entrada: EntradaTransacao,
        identificadorTransacao: String,
        operacaoStr: String,
        requerConfirmacao : Boolean,
    ): Map<String, Any?> {
        val saida: SaidaTransacao? = TransacoesHelper.realizarTransacao(entrada)

        if (saida == null) {

            throw SaidaNulaException("Erro ao receber saida da transação VENDA. Saída Nula.")
        }

        val idConfirmacaoTransacao = saida.obtemIdentificadorConfirmacaoTransacao()
        val dadosSaida = SaidaTransacaoHelper.extrairDados(saida) // Usa o helper existente

        Log.d(
            "PaygoTef/VendaHdlr",
            """
            ➤ Saída da transação VENDA:
            - IdTransacaoAutomacao: $identificadorTransacao 
            - idConfirmacaoTransacao: $idConfirmacaoTransacao
            - codigoAutorizacao: ${dadosSaida["codigoAutorizacao"]}
            - valorTotal: ${entrada.obtemValorTotal()}
            - modalidadePagamento: ${entrada.obtemModalidadePagamento().name}
            - numeroParcelas: ${entrada.obtemNumeroParcelas()}
            - Mensagem Resultado: ${dadosSaida["mensagemResultado"]}
            - Resultado Transacao (código): ${dadosSaida["resultadoTransacao"]} 
            - Necessita Confirmação: ${dadosSaida["necessitaConfirmacao"]}
            - Existe Pendência: ${saida.existeTransacaoPendente()}
            - Vias de impressão disponíveis: ${dadosSaida["viasImpressaoDisponveis"]}
            - NsuLocal: ${dadosSaida["nsuLocal"]}
            - NsuHost: ${dadosSaida["nsuHost"]}
            """.trimIndent()
        )

        val retorno = mutableMapOf<String, Any?>()

        // Campos básicos do retorno, presentes em todos os cenários
        retorno["idTransacao"] = identificadorTransacao
        retorno["idConfirmacaoTransacao"] = idConfirmacaoTransacao
        retorno["codigoAutorizacao"] = dadosSaida["codigoAutorizacao"]
        retorno["valorTotal"] = entrada.obtemValorTotal()
        retorno["modalidadePagamento"] = entrada.obtemModalidadePagamento().name // CRÉDITO, DÉBITO, etc.
        retorno["numeroParcelas"] = entrada.obtemNumeroParcelas()
        retorno["codigoMoeda"] = entrada.obtemCodigoMoeda()
        retorno["documentoFiscal"] = entrada.obtemDocumentoFiscal()
        retorno["estabelecimento"] = entrada.obtemEstabelecimentoCNPJouCPF()
        retorno["campoLivre"] = entrada.obtemDadosAdicionaisAutomacao1() // Campo livre passado na entrada
        retorno["mensagem_saida"] = dadosSaida["mensagemResultado"] // Mensagem textual do PayGo
        retorno["resultadoTransacao"] = dadosSaida["resultadoTransacao"] // Código do resultado da transação
        retorno["nsuHost"] = dadosSaida["nsuHost"]
        retorno["nsuLocal"] = dadosSaida["nsuLocal"]
        retorno["nomeCartao"] = dadosSaida["nomeCartao"]
        retorno["panCartao"] = dadosSaida["panCartao"]
        retorno["aidCartao"] = dadosSaida["aidCartao"]
        retorno["timeStampTransacao"] = dadosSaida["timeStampTransacao"]
        retorno["timeStampTransacaoOriginal"] = dadosSaida["timeStampTransacaoOriginal"]
        retorno["tipoCartao"] = dadosSaida["tipoCartao"]
        retorno["validadeCartao"] = dadosSaida["validadeCartao"]
        retorno["nomePortadorCartao"] = dadosSaida["nomePortadorCartao"]
        retorno["instituicaoFinanceira"] = dadosSaida["instituicaoFinanceira"]
        retorno["dataHoraTransacao"] = dadosSaida["dataHoraTransacao"]
        retorno["dataHoraTransacaoOriginal"] = dadosSaida["dataHoraTransacaoOriginal"]
        retorno["viasImpressao"] = dadosSaida["viasImpressaoDisponveis"] // Lista de vias disponíveis


        if (saida.existeTransacaoPendente()) {
            val tansacaoPendenteDados = saida.obtemDadosTransacaoPendente()
            // Tentativa de desfazer a pendência automaticamente
            if (tansacaoPendenteDados != null) {
                val confirmacaoPendente = Confirmacoes()

                    //.informaIdentificadorConfirmacaoTransacao(idConfirmacaoTransacao)
                    .informaStatusTransacao(StatusTransacao.CONFIRMADO_AUTOMATICO)


                try {
                    TransacoesHelper.resolverPendencia(tansacaoPendenteDados, confirmacaoPendente)
                    Log.d("PaygoTef/VendaHdlr", "Pendência resolvida (desfeita) com sucesso.")
                } catch (e: Exception) {
                    Log.e("PaygoTef/VendaHdlr", "Erro resolver pendência anterior: ${e.message}")
                    // Mesmo com erro ao resolver, a transação original foi negada por pendência.
                }
            }
            retorno["status"] = "pendent" // Indica que a operação original não pôde ser processada devido a uma pendência.
            retorno["mensagem"] = "Operação $operacaoStr encontrou uma transação pendente. A pendência foi automaticamente cancelada (desfeita). Tente a operação novamente."

            retorno["nsuHostTransacaoPendente"] = tansacaoPendenteDados?.obtemNsuHost()
            retorno["nsuLocalTransacaoPendente"] = tansacaoPendenteDados?.obtemNsuLocal()

            return retorno // Retorna imediatamente pois uma nova tentativa da operação original é sugerida.
        }

        // Se não há pendência, processa a transação atual
        if (dadosSaida["necessitaConfirmacao"] == true) {
            if (requerConfirmacao == false){
                val confirmacao = Confirmacoes().apply {
                    informaIdentificadorConfirmacaoTransacao(idConfirmacaoTransacao)
                    informaStatusTransacao(StatusTransacao.CONFIRMADO_AUTOMATICO) // Ou CONFIRMADO_MANUAL


                }

                try {
                    TransacoesHelper.confirmarTransacao(confirmacao)
                    Log.e("PaygoTef/VendaHdlr", "Transação $identificadorTransacao confirmada como ${Confirmacoes().obtemStatusTransacao()} automaticamente")
                    // O status final (success/error) será definido abaixo baseado no resultadoTransacao
                } catch (e: Exception) {
                    Log.e("PaygoTef/VendaHdlr", "Erro ao confirmar transação ($identificadorTransacao) automaticamente: ${e.message}")
                }
            }else{
                retorno["status"] = "needConfirmation"
                retorno["idConfirmacaoTransacao"] = idConfirmacaoTransacao
                retorno["mensagem"] = "Transação $identificadorTransacao precisa de confirmação."
                retorno["mensagem_saida"] = "Transação precisa de confirmação."
                Log.e("PaygoTef/VendaHdlr", "Transação $identificadorTransacao requer confirmação do usuário");

                return retorno
            }




        }


        // O PayGo usa 0 como sucesso para obtemResultadoTransacao()
        if (saida.obtemResultadoTransacao() == 0) {
            retorno["status"] = "success"
            retorno["mensagem"] = "Operação $operacaoStr realizada com sucesso."

            // Comprovantes gráficos e textuais diretamente da SaidaTransacao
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
