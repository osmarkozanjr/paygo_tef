package br.com.okjsolucoes.paygo_tef

import android.content.Context
import android.util.Log
import br.com.setis.interfaceautomacao.Cartoes
import br.com.setis.interfaceautomacao.Financiamentos
import br.com.setis.interfaceautomacao.ModalidadesPagamento
import br.com.setis.interfaceautomacao.Operacoes
import br.com.setis.interfaceautomacao.StatusTransacao
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.util.Date
import java.util.UUID
import br.com.setis.interfaceautomacao.Confirmacoes

class PaygoTefPlugin : FlutterPlugin, MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, "br.com.okjsolucoes.paygo_tef")
        channel.setMethodCallHandler(this)
        context = binding.applicationContext
        Log.d("PaygoTefPlugin", "Plugin registrado com FlutterPlugin")
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        Log.d("PaygoTefPlugin", "Plugin desregistrado")
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "dadosAutomacao" -> {
                try {
                    val nomeEmpresaAutomacao = call.argument<String>("nomeEmpresaAutomacao") ?: ""
                    val nomeAutomacao = call.argument<String>("nomeAutomacao") ?: "Automacao"
                    val versao = call.argument<String>("versao") ?: "1.0"
                    val suportaTroco = call.argument<Boolean>("suportaTroco") ?: false
                    val suportaDesconto = call.argument<Boolean>("suportaDesconto") ?: false
                    val suportaViaDiferenciada = call.argument<Boolean>("suportaViaDiferenciada") ?: true
                    val suportaViaReduzida = call.argument<Boolean>("suportaViaReduzida") ?: false


                    Log.d("PaygoTefPlugin", "Plugin registrado com FlutterPlugin")
                    Log.d("PaygoTefPlugin", "Dados automacao: nomeEmpresaAutomacao: $nomeEmpresaAutomacao , nomeEmpresaAutomacao: $nomeAutomacao , versao: $versao , suportaTroco: $suportaTroco , suportaDesconto: $suportaDesconto , suportaViaDiferenciada: $suportaViaDiferenciada , suportaViaReduzida: $suportaViaReduzida")

                    val dadosAutomacao = DadosAutomacaoHelper.criar(nomeEmpresaAutomacao, nomeAutomacao, versao, suportaTroco,suportaDesconto,suportaViaDiferenciada,suportaViaReduzida)
                    TransacoesHelper.inicializar(dadosAutomacao, context)
                    result.success("Dados da automação criados com sucesso. Transação Iniciada!")
                } catch (e: Exception) {
                    result.error("DADOS_AUTOMACAO_ERROR", "Erro ao criar dados automação: ${e.message}", e.stackTraceToString())
                }
            }
            "entradaTransacao" -> {
                val operacaoStr = call.argument<String>("operacao") ?: Operacoes.VENDA.name
                CoroutineScope(Dispatchers.IO).launch {
                    try {
                        val identificadorTransacao = call.argument<String>("identificadorTransacao") ?: UUID.randomUUID().toString()
                        val operacao = Operacoes.valueOf(operacaoStr)
                        val requerConfirmacao = call.argument<Boolean>("requerConfirmacao") ?: false
                        val retorno: Map<String, Any?> = when (operacao) {
                            Operacoes.VENDA -> {
                                val entrada = EntradaTransacaoHelper.operacaoVenda(
                                    identificadorTransacaoAutomacao = identificadorTransacao,
                                    operacao = operacao,
                                    modalidadePagamento = ModalidadesPagamento.valueOf(call.argument<String>("modalidadePagamento") ?: ModalidadesPagamento.PAGAMENTO_CARTAO.name),
                                    tipoCartao = Cartoes.valueOf(call.argument<String>("tipoCartao") ?: Cartoes.CARTAO_CREDITO.name),
                                    tipoFinanciamento = Financiamentos.valueOf(call.argument<String>("tipoFinanciamento") ?: Financiamentos.A_VISTA.name),
                                    nomeProvedor = call.argument<String>("nomeProvedor") ?: "",
                                    valorTotal = (call.argument<Int>("valor") ?: 0).toLong(),
                                    numeroParcelas = call.argument<Int>("parcelas") ?: 1,
                                    estabelecimentoCNPJouCPF = call.argument<String>("estabelecimentoCNPJouCPF"),
                                    documentoFiscal = call.argument<String>("documentoFiscal"),
                                    campoLivre = call.argument<String>("campoLivre")
                                )
                                Log.d(
                                    "PaygoTefPlugin",
                                    """
                                    ➤ VendaHandler inputs:
                                    - identificadorTransacao: $identificadorTransacao 
                                    - operacaoStr: $operacaoStr
                                    - requerConfirmacao: $requerConfirmacao
                                    """.trimIndent()
                                )


                                VendaHandler.handle(entrada, identificadorTransacao, operacaoStr,requerConfirmacao)
                            }
                            Operacoes.CANCELAMENTO -> {
                                val timeStamp: Long? = call.argument("timeStampTransacao")
                                val dataHora = timeStamp?.let { Date(it) }
                                val entrada = EntradaTransacaoHelper.operacaoCancelamento(
                                    identificadorTransacaoAutomacao = identificadorTransacao,
                                    operacao = operacao,
                                    valorTotal = (call.argument<Int>("valor") ?: 0).toLong(),
                                    modalidadePagamento = ModalidadesPagamento.valueOf(call.argument<String>("modalidadePagamento") ?: ModalidadesPagamento.PAGAMENTO_CARTAO.name),
                                    tipoCartao = Cartoes.valueOf(call.argument<String>("tipoCartao") ?: Cartoes.CARTAO_CREDITO.name),
                                    tipoFinanciamento = Financiamentos.valueOf(call.argument<String>("tipoFinanciamento") ?: Financiamentos.A_VISTA.name),
                                    nomeProvedor = call.argument<String>("nomeProvedor") ?: "",
                                    numeroParcelas = call.argument<Int>("parcelas") ?: 1,
                                    estabelecimentoCNPJouCPF = call.argument<String>("estabelecimentoCNPJouCPF"),
                                    documentoFiscal = call.argument<String>("documentoFiscal"),
                                    campoLivre = call.argument<String>("campoLivre"),
                                    nsuHostTransacao = call.argument<String>("nsuHostTransacao"),

                                    nsuLocalReferencia = call.argument<String>("nsuLocalReferencia"),
                                    codigoAutorizacao = call.argument<String>("codigoAutorizacao"),
                                    dataHoraTransacao = dataHora
                                )
                                CancelamentoHandler.handle(entrada, identificadorTransacao, operacaoStr)
                            }
                            Operacoes.REIMPRESSAO -> {
                                val entrada = EntradaTransacaoHelper.operacaoReimprimeUltComprovante(
                                    identificadorTransacaoAutomacao = identificadorTransacao,
                                    operacao = operacao
                                )
                                ReimpressaoHandler.handle(entrada, identificadorTransacao, operacaoStr)
                            }
                            Operacoes.RELATORIO_RESUMIDO, Operacoes.RELATORIO_SINTETICO, Operacoes.RELATORIO_DETALHADO -> {
                                val entrada = EntradaTransacaoHelper.operacaoRelatorioResumido( // This can be any of the report helpers
                                    identificadorTransacaoAutomacao = identificadorTransacao,
                                    operacao = operacao
                                )
                                RelatorioHandler.handle(entrada, identificadorTransacao, operacaoStr)
                            }
                            Operacoes.RELATORIO_SINTETICO -> {
                                val entrada = EntradaTransacaoHelper.operacaoRelatorioSintetico( // This can be any of the report helpers
                                    identificadorTransacaoAutomacao = identificadorTransacao,
                                    operacao = operacao
                                )
                                RelatorioHandler.handle(entrada, identificadorTransacao, operacaoStr)
                            }
                            Operacoes.RELATORIO_DETALHADO -> {
                                val entrada = EntradaTransacaoHelper.operacaoRelatorioDetalhado( // This can be any of the report helpers
                                    identificadorTransacaoAutomacao = identificadorTransacao,
                                    operacao = operacao
                                )
                                RelatorioHandler.handle(entrada, identificadorTransacao, operacaoStr)
                            }
                            Operacoes.TESTE_COMUNICACAO -> {
                                val entrada = EntradaTransacaoHelper.operacaoTesteComunicacao(
                                    identificadorTransacaoAutomacao = identificadorTransacao,
                                    operacao = operacao
                                )
                                TesteComunicacaoHandler.handle(entrada, identificadorTransacao, operacaoStr)
                            }
                            Operacoes.ADMINISTRATIVA -> {
                                val entrada = EntradaTransacaoHelper.operacaoAdministrativa(
                                    identificadorTransacaoAutomacao = identificadorTransacao,
                                    operacao = operacao
                                )
                                AdministrativaHandler.handle(entrada, identificadorTransacao, operacaoStr)
                            }
                            Operacoes.EXIBE_PDC -> {
                                val entrada = EntradaTransacaoHelper.operacaoExibePdc(
                                    identificadorTransacaoAutomacao = identificadorTransacao,
                                    operacao = operacao
                                )
                                ExibePdcHandler.handle(entrada, identificadorTransacao, operacaoStr)
                            }
                            Operacoes.INSTALACAO -> {
                                val entrada = EntradaTransacaoHelper.operaraoInstalacao(
                                    identificadorTransacaoAutomacao = identificadorTransacao,
                                    operacao = operacao,
                                    estabelecimentoCNPJouCPF = call.argument<String>("estabelecimentoCNPJouCPF")
                                )
                                InstalacaoHandler.handle(entrada, identificadorTransacao, operacaoStr)
                            }
                            Operacoes.VERSAO -> {
                                val entrada = EntradaTransacaoHelper.operacaoVersao(
                                    identificadorTransacaoAutomacao = identificadorTransacao,
                                    operacao = operacao
                                )
                                VersaoHandler.handle(entrada, identificadorTransacao, operacaoStr)
                            }
                            else -> throw NotImplementedError("Operação $operacaoStr não implementada.")
                        }
                        withContext(Dispatchers.Main) { result.success(retorno) }
                    } catch (e: SaidaNulaException) {
                        withContext(Dispatchers.Main) {
                            result.error("SAIDA_NULA_ERROR", e.message, null)
                        }
                    } catch (e: NotImplementedError) {
                        withContext(Dispatchers.Main) {
                            result.error("NOT_IMPLEMENTED_ERROR", e.message, null)
                        }
                    } catch (e: Exception) {
                        withContext(Dispatchers.Main) {
                            result.error("TRANSACAO_EXCEPTION", "Erro ao processar $operacaoStr: ${e.message}", e.stackTraceToString())
                        }
                    }
                }
            }
            "confirmarTransacao" -> {
                CoroutineScope(Dispatchers.IO).launch {
                    try {
                        val idConfirmacaoTransacao = call.argument<String>("idConfirmacaoTransacao")
                        val statusString = call.argument<String>("statusConfirmacao")

                        if (idConfirmacaoTransacao == null || statusString == null) {
                            withContext(Dispatchers.Main) {
                                result.error("INVALID_ARGUMENT", "idConfirmacaoTransacao e statusConfirmacao são obrigatórios", null)
                            }
                            return@launch
                        }

                        val statusTransacao = try {
                            StatusTransacao.valueOf(statusString)
                        } catch (e: IllegalArgumentException) {
                            withContext(Dispatchers.Main) {
                                result.error("INVALID_STATUS", "Status de confirmação inválido: $statusString", null)
                            }
                            return@launch
                        }

                        val confirmacao = Confirmacoes().apply {
                            informaIdentificadorConfirmacaoTransacao(idConfirmacaoTransacao)
                            informaStatusTransacao(statusTransacao)
                        }

                        TransacoesHelper.confirmarTransacao(confirmacao)
                        if (StatusTransacao.CONFIRMADO_MANUAL == statusTransacao || StatusTransacao.CONFIRMADO_AUTOMATICO == statusTransacao) {
                            val retorno = mapOf(
                                "status" to "success",
                                "mensagem_saida" to "Transação confirmada com status: $statusString"
                            )
                            withContext(Dispatchers.Main) { result.success(retorno) }
                        }else{
                            val retorno = mapOf(
                                "status" to "success",
                                "mensagem_saida" to "Transação desfeita com status: $statusString"
                            )
                            withContext(Dispatchers.Main) { result.success(retorno) }
                        }
                    } catch (e: Exception) {
                        withContext(Dispatchers.Main) {
                            result.error("CONFIRMACAO_EXCEPTION", "Erro ao confirmar transação: ${e.message}", e.stackTraceToString())
                        }
                    }
                }
            }
            else -> result.notImplemented()
        }
    }
}