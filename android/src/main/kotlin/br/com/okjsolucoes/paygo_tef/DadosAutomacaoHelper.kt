package br.com.okjsolucoes.paygo_tef


import br.com.setis.interfaceautomacao.DadosAutomacao
import br.com.setis.interfaceautomacao.Personalizacao

object DadosAutomacaoHelper {
    fun criar(
            nomeEmpresaAutomacao : String,
            nomeAutomacao: String,
            versao: String,
            suportaTroco: Boolean = false,
            suportaDesconto : Boolean = false,
            suportaViaDiferenciada : Boolean = true,
            suportaViaReduzida : Boolean = false,
            personalizacao: Personalizacao? = null
    ): DadosAutomacao {

        return DadosAutomacao(
            nomeEmpresaAutomacao,
            nomeAutomacao,
            versao,
            suportaTroco,
            suportaDesconto,
            suportaViaDiferenciada,
            suportaViaReduzida,
            personalizacao // null se não tiver
        )
    }
}
