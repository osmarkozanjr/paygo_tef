import 'package:paygo_tef/src/enums/paygo_tef_status_transacao_enum.dart';
import 'package:paygo_tef/src/utils/decode_html_to_string_html.dart';

import 'paygo_tef_platform_interface.dart';
import 'src/enums/paygo_tef_cartoes_enum.dart';
import 'src/enums/paygo_tef_financiamentos_enum.dart';
import 'src/enums/paygo_tef_modalidades_pgto_enum.dart';
import 'src/enums/paygo_tef_operacoes_enum.dart';
import 'dart:developer';

export 'paygo_tef_platform_interface.dart';
export 'src/paygo_tef_method_channel.dart';
export 'src/enums/paygo_tef_cartoes_enum.dart';
export 'src/enums/paygo_tef_financiamentos_enum.dart';
export 'src/enums/paygo_tef_modalidades_pgto_enum.dart';
export 'src/enums/paygo_tef_operacoes_enum.dart';
export 'src/enums/paygo_tef_vias_impressao_enum.dart';
export 'src/enums/paygo_tef_status_transacao_enum.dart';
export 'src/enums/printer_type_enum.dart';
export 'src/utils/convert_string_html_to_escpos_bytes.dart';
export 'src/utils/decode_html_to_string_html.dart';
export 'src/utils/convert_base64_to_bitmap_escpos_bytes.dart';

class PaygoTef {
  static PaygoTefPlatform get _platform => PaygoTefPlatform.instance;

  ///Comprovante decodificado para ser exibido em tela.
  static const keyComprovanteHtmlStringTela = 'comprovanteHtmlStringTela';

  /// Nome da chave no mapa de resposta contendo o comprovante reduzido em formato string html.
  /// Ideal para embutir em seu próprio comprovante
  static const keyComprovanteReduzidoPortador = 'comprovanteReduzidoPortadorString';

  /// Nome da chave no mapa de resposta contendo o comprovante diferenciado loja em formato string html.
  ///
  /// Utilize o utilitário [ConvertStringHtmlToEscPosBytes] para obter os bytes a partir desta string.
  ///
  /// Exemplo de uso:
  ///
  /// ...após receber a responseTransaction (Map<String, dynamic>) com o resultado de [enviarEntradaTransacaoVenda] :
  ///
  ///
  /// Dúvidas? Ver exemplo completo no docString de [enviarEntradaTransacaoVenda]
  /// Você deverá receber e tratar este comprovante assim:
  /// ```dart
  /// Map<String, dynamic> dadosResp = {};
  /// if (respostaTransacao['map'] is Map<String, dynamic>) {
  ///   dadosResp.addAll(respostaTransacao['map'] as Map<String, dynamic>);
  /// }
  ///
  ///    //caso a impressão gráfica não esteja disponível para imprimir, a diferenciada estará
  /// if (dadosResp[PaygoTef.keyComprovanteDifLoja] != null && (bImprimirViaEstabelecimento ?? false)) {
  ///   bytes = await ConvertStringHtmlToEscPosBytes().call(dadosResp[PaygoTef.keyComprovanteDifLoja], PaygoTefPrintertypeEnum.m58mm);
  ///   printableBytesMap[PaygoTef.keyComprovanteDifLoja] = bytes;
  /// }
  ///
  ///    //VOCÊ PRECISA IMPLEMENTAR UM PLUGIN DE IMPRESSÃO. SUGERIMOS O PrintBluetoothThermal PARA ANDROID
  /// for (final printBytes in printableBytesMap.values) {
  ///   // TODO: Importar a biblioteca print_bluetooth_thermal para imprimir os printBytes na impressora
  ///   // para imprimir no Android, a sujestão é utilizar a biblioteca print_bluetooth_thermal, passando os bytes para
  ///   // a função PrintBluetoothThermal.writeBytes(bytes)
  /// }
  /// ```
  static const keyComprovanteDifLoja = 'comprovanteDifLojaString';

  /// Nome da chave no mapa de resposta contendo o comprovante diferenciado loja em formato string html.
  ///
  /// Utilize o utilitário [ConvertStringHtmlToEscPosBytes] para obter os bytes a partir desta string.
  ///
  /// Exemplo de uso:
  ///
  /// ...após receber a responseTransaction (Map<String, dynamic>) com o resultado de [enviarEntradaTransacaoVenda] :
  ///
  ///
  /// Dúvidas? Ver exemplo completo no docString de [enviarEntradaTransacaoVenda]
  /// Você deverá receber e tratar este comprovante assim:
  /// ```dart
  /// Map<String, dynamic> dadosResp = {};
  /// if (respostaTransacao['map'] is Map<String, dynamic>) {
  ///   dadosResp.addAll(respostaTransacao['map'] as Map<String, dynamic>);
  /// }
  ///
  /// if (dadosResp[PaygoTef.keyComprovanteDifPortador] != null && (bImprimirViaCliente ?? false)) {
  ///   bytes = await ConvertStringHtmlToEscPosBytes().call(dadosResp[PaygoTef.keyComprovanteDifPortador], PaygoTefPrintertypeEnum.m58mm);
  ///   printableBytesMap[PaygoTef.keyComprovanteDifPortador] = bytes;
  /// }
  ///
  ///  //VOCÊ PRECISA IMPLEMENTAR UM PLUGIN DE IMPRESSÃO. SUGERIMOS O PrintBluetoothThermal PARA ANDROID
  /// for (final printBytes in printableBytesMap.values) {
  ///   // TODO: Importar a biblioteca print_bluetooth_thermal para imprimir os printBytes na impressora
  ///   // para imprimir no Android, a sujestão é utilizar a biblioteca print_bluetooth_thermal, passando os bytes para
  ///   // a função PrintBluetoothThermal.writeBytes(bytes)
  /// }
  /// ```

  static const keyComprovanteDifPortador = 'comprovanteDifPortadorString';

  /// Nome da chave no mapa de resposta contendo o comprovante diferenciado portador em formato String base64.
  ///
  /// Utilize o utilitário [ConvertBase64ToBitmapEscPosBytes] para obter os bytes a partir desta string.
  ///
  /// Exemplo de uso:
  ///
  /// ...após receber a responseTransaction (Map<String, dynamic>) com o resultado de [enviarEntradaTransacaoVenda] :
  ///
  ///
  /// Dúvidas? Ver exemplo completo no docString de [enviarEntradaTransacaoVenda]
  /// Você deverá receber e tratar este comprovante assim:
  /// ```dart
  /// Map<String, dynamic> dadosResp = {};
  /// if (respostaTransacao['map'] is Map<String, dynamic>) {
  ///   dadosResp.addAll(respostaTransacao['map'] as Map<String, dynamic>);
  /// }
  ///
  /// if (dadosResp[PaygoTef.keyComprovanteGraficoPortadorBase64] != null && (bImprimirViaCliente ?? false)) {
  ///   bytes =
  ///       await ConvertBase64ToBitmapEscPosBytes().call(dadosResp[PaygoTef.keyComprovanteGraficoPortadorBase64], PaygoTefPrintertypeEnum.m58mm);
  ///   printableBytesMap[PaygoTef.keyComprovanteGraficoPortadorBase64] = bytes;
  /// }
  ///
  ///    //VOCÊ PRECISA IMPLEMENTAR UM PLUGIN DE IMPRESSÃO. SUGERIMOS O PrintBluetoothThermal PARA ANDROID
  /// for (final printBytes in printableBytesMap.values) {
  ///   // TODO: Importar a biblioteca print_bluetooth_thermal para imprimir os printBytes na impressora
  ///   // para imprimir no Android, a sujestão é utilizar a biblioteca print_bluetooth_thermal, passando os bytes para
  ///   // a função PrintBluetoothThermal.writeBytes(bytes)
  /// }
  /// ```
  static const keyComprovanteGraficoPortadorBase64 = 'comprovanteGraficoPortadorBase64';

  /// Nome da chave no mapa de resposta contendo o comprovante diferenciado portador em formato String base64.
  ///
  /// Utilize o utilitário [ConvertBase64ToBitmapEscPosBytes] para obter os bytes a partir desta string.
  ///
  /// Exemplo de uso:
  ///
  /// ...após receber a responseTransaction (Map<String, dynamic>) com o resultado de [enviarEntradaTransacaoVenda] :
  ///
  ///
  /// Dúvidas? Ver exemplo completo no docString de [enviarEntradaTransacaoVenda]
  /// Você deverá receber e tratar este comprovante assim:
  /// ```dart
  /// Map<String, dynamic> dadosResp = {};
  /// if (respostaTransacao['map'] is Map<String, dynamic>) {
  ///   dadosResp.addAll(respostaTransacao['map'] as Map<String, dynamic>);
  /// }
  ///
  /// if (dadosResp[PaygoTef.keyComprovanteGrafLojistaBase64] != null && (bImprimirViaEstabelecimento ?? false)) {
  ///   bytes = await ConvertBase64ToBitmapEscPosBytes().call(dadosResp[PaygoTef.keyComprovanteGrafLojistaBase64], PaygoTefPrintertypeEnum.m58mm);
  ///   printableBytesMap[PaygoTef.keyComprovanteGrafLojistaBase64] = bytes;
  /// }
  ///
  ///    //VOCÊ PRECISA IMPLEMENTAR UM PLUGIN DE IMPRESSÃO. SUGERIMOS O PrintBluetoothThermal PARA ANDROID
  /// for (final printBytes in printableBytesMap.values) {
  ///   // TODO: Importar a biblioteca print_bluetooth_thermal para imprimir os printBytes na impressora
  ///   // para imprimir no Android, a sujestão é utilizar a biblioteca print_bluetooth_thermal, passando os bytes para
  ///   // a função PrintBluetoothThermal.writeBytes(bytes)
  /// }
  /// ```
  static const keyComprovanteGrafLojistaBase64 = 'comprovanteGrafLojistaBase64';

  static Future<String?> getPlatformVersion() {
    return PaygoTefPlatform.instance.getPlatformVersion();
  }

  static Future<String> testTransaction(String valor) {
    return _platform.testTransaction(valor);
  }

  static Future<String> enviarDadosAutomacao({
    required String nomeEmpresaAutomacao,
    required String nomeAutomacao,
    required String versao,
    required bool suportaTroco,
    required bool suportaDesconto,
    required bool suportaViaDiferenciada,
    required bool suportaViaReduzida,
  }) {
    return _platform.enviarDadosAutomacao(
      nomeEmpresaAutomacao: nomeEmpresaAutomacao,
      nomeAutomacao: nomeAutomacao,
      versao: versao,
      suportaTroco: suportaTroco,
      suportaDesconto: suportaDesconto,
      suportaViaDiferenciada: suportaViaDiferenciada,
      suportaViaReduzida: suportaViaReduzida,
    );
  }

  /// Exemplo de uso:
  /// ```dart
  ///
  ///  Map<String, dynamic> responseTransaction = await PaygoTef.enviarEntradaTransacaoVenda(
  ///     identificadorTransacao: idTransacao,
  ///     operacao: OperacaoTefEnum.VENDA,
  ///     valor: 85000, //85039, //R$850,39 em centavos. nao existe ponto ou virgula
  ///     modalidadePagamento: ModalidadesPgtoEnum.PAGAMENTO_CARTAO,
  ///     tipoCartao: state.tipoCartao == 'crédito' ? CartoesPgtoEnum.CARTAO_CREDITO : CartoesPgtoEnum.CARTAO_DEBITO,
  ///     tipoFinanciamento: state.tipoFinanciamento,
  ///     nomeProvedor: 'DEMO', //'REDE', //
  ///     requerConfirmacao: false,
  ///     parcelas: 1,
  ///     estabelecimentoCNPJouCPF: '51897233000135', // Seu cnpj informado ao solicitar sandbox da paygo | cnpj do cliente quando em produção
  ///     documentoFiscal: '', // Exemplo de documento fiscal
  ///     campoLivre: 'Campo livre de teste', // Campo livre para dados adicionais
  ///   );
  ///
  ///  Map<String, dynamic> dadosResp = {};
  ///  if (responseTransaction['map'] is Map<String, dynamic>) {
  ///    dadosResp.addAll(responseTransaction['map'] as Map<String, dynamic>);
  ///  }
  ///
  ///  if (dadosResp['status'] == 'success') {
  ///  //ler comprovantes para impressao
  ///  }
  ///  ```
  static Future<Map<String, dynamic>> enviarEntradaTransacaoVenda({
    required String identificadorTransacao,
    required PaygoTefOperacaoTefEnum operacao, //enum dentro de paygo_tef_operacoes_enum.dart
    required int valor,
    required PaygoTefModalidadesPgtoEnum modalidadePagamento,
    required PaygoTefCartoesPgtoEnum tipoCartao, //enum dentro de paygo_tef_cartoes_enum.dart
    required PaygoTefFinanciamentosEnum tipoFinanciamento, //enum dentro de paygo_tef_financiamentos_enum.dart
    required String nomeProvedor,
    required int parcelas,
    required bool requerConfirmacao,
    String estabelecimentoCNPJouCPF = '',
    String documentoFiscal = '',
    String campoLivre = '',
  }) async {
    log('modalidade: ${modalidadePagamento.toString()}');
    log('tipoCartao: ${tipoCartao.toString()}');
    log('tipoFinanc: ${tipoFinanciamento.toString()}');
    var response = await _platform.enviarEntradaTransacaoVenda(
      identificadorTransacao: identificadorTransacao,
      operacao: operacao,
      valor: valor,
      modalidadePagamento: modalidadePagamento,
      tipoCartao: tipoCartao,
      tipoFinanciamento: tipoFinanciamento,
      nomeProvedor: nomeProvedor,
      parcelas: parcelas,
      requerConfirmacao: requerConfirmacao,
      estabelecimentoCNPJouCPF: estabelecimentoCNPJouCPF,
      documentoFiscal: documentoFiscal,
      campoLivre: campoLivre,
    );

    String? encodedString;
    String? decodedString;

    DateTime dataTransacao;
    DateTime dataTransacaoOriginal;
    if (response['map'] is Map<String, dynamic>) {
      Map<String, dynamic> responseMap = response['map'];

      if (responseMap['timeStampTransacao'] != null) {
        dataTransacao = DateTime.fromMillisecondsSinceEpoch(responseMap['timeStampTransacao']);
        responseMap['DataTransacao'] = dataTransacao;
      }
      if (responseMap['timeStampTransacaoOriginal'] != null) {
        dataTransacaoOriginal = DateTime.fromMillisecondsSinceEpoch(responseMap['timeStampTransacaoOriginal']);
        responseMap['DataTransacaoOriginal'] = dataTransacaoOriginal;
      }
      responseMap.remove('timeStampTransacao');
      responseMap.remove('timeStampTransacaoOriginal');

      //decodificando url-encoded de comprovante reduzido
      if (responseMap[PaygoTef.keyComprovanteReduzidoPortador] != null) {
        encodedString = responseMap[PaygoTef.keyComprovanteReduzidoPortador];
        if (encodedString != null && encodedString != '') {
          decodedString = await DecodeHtmlToStringHtml().call(encodedString);
          responseMap[PaygoTef.keyComprovanteReduzidoPortador] = decodedString;
        }
      }
      //decodificando url-encoded de comprovante diferenciado loja
      if (responseMap[PaygoTef.keyComprovanteDifLoja] != null) {
        encodedString = responseMap[PaygoTef.keyComprovanteDifLoja];
        if (encodedString != null && encodedString != '') {
          decodedString = await DecodeHtmlToStringHtml().call(encodedString);
          responseMap[PaygoTef.keyComprovanteDifLoja] = decodedString;
          // responseMap[PaygoTef.keyComprovanteHtmlStringTela] = decodedString;
        }
      }
      //decodificando url-encoded de comprovante diferenciado portador
      if (responseMap[PaygoTef.keyComprovanteDifPortador] != null) {
        encodedString = responseMap[PaygoTef.keyComprovanteDifPortador];
        if (encodedString != null && encodedString != '') {
          decodedString = await DecodeHtmlToStringHtml().call(encodedString);
          responseMap[PaygoTef.keyComprovanteDifPortador] = decodedString;
          responseMap[PaygoTef.keyComprovanteHtmlStringTela] = decodedString;
        }
      }
      //ajustando os comprovantes de impressão e sobrescrevendo o map
      //que contém eles.
      response['map'] = responseMap;
    }
    return response;
  }

  static Future<Map<String, dynamic>> confirmaCancelaTransacao({
    required String idConfirmacaoTransacao,
    required PaygoTefStatusTransacaoEnum statusTransacaoEnum,
  }) {
    return _platform.confirmaCancelaTransacao(
      idConfirmacaoTransacao: idConfirmacaoTransacao,
      statusTransacaoEnum: statusTransacaoEnum,
    );
  }

  static Future<Map<String, dynamic>> enviarEntradaTransacaoVersao({
    required String identificadorTransacao,
    required PaygoTefOperacaoTefEnum operacao, //enum dentro de paygo_tef_operacoes_enum.dart
  }) {
    return _platform.enviarEntradaTransacaoVersao(identificadorTransacao: identificadorTransacao, operacao: operacao);
  }

  static Future<Map<String, dynamic>> cancelarTransacaoVenda({
    required String identificadorTransacao,
    required PaygoTefOperacaoTefEnum operacao, //enum dentro de paygo_tef_operacoes_enum.dart
    required int valor,
    required PaygoTefModalidadesPgtoEnum modalidadePagamento,
    required PaygoTefCartoesPgtoEnum tipoCartao, //enum dentro de paygo_tef_cartoes_enum.dart
    // required PaygoTefFinanciamentosEnum tipoFinanciamento, //enum dentro de paygo_tef_financiamentos_enum.dart
    required String nomeProvedor,
    //required int parcelas,
    String estabelecimentoCNPJouCPF = '',
    //String documentoFiscal = '',
    //String campoLivre = '',
    String? nsuHostComprovante,
    String? nsuLocalReferencia,
    String? codigoAutorizacao,
    required DateTime dataHoraTransacao,
  }) {
    return _platform.cancelarTransacaoVenda(
      identificadorTransacao: identificadorTransacao,
      operacao: operacao,
      valor: valor,
      modalidadePagamento: modalidadePagamento,
      tipoCartao: tipoCartao,
      //tipoFinanciamento: tipoFinanciamento,
      nomeProvedor: nomeProvedor,
      //parcelas: parcelas,
      estabelecimentoCNPJouCPF: estabelecimentoCNPJouCPF,
      //documentoFiscal: documentoFiscal,
      //campoLivre: campoLivre,
      nsuHostComprovante: nsuHostComprovante,
      nsuLocalReferencia: nsuLocalReferencia,
      codigoAutorizacao: codigoAutorizacao,
      dataHoraTransacao: dataHoraTransacao,
    );
  }

  static Future<Map<String, dynamic>> exibePontoDeCapturaInstalado({
    required String identificadorTransacao,
    required PaygoTefOperacaoTefEnum operacao, //enum dentro de paygo_tef_operacoes_enum.dart
  }) {
    return _platform.exibePontoDeCapturaInstalado(
      identificadorTransacao: identificadorTransacao,
      operacao: operacao,
    );
  }

  static Future<Map<String, dynamic>> administrativa({
    required String identificadorTransacao,
    required PaygoTefOperacaoTefEnum operacao, //enum dentro de paygo_tef_operacoes_enum.dart
  }) {
    return _platform.administrativa(
      identificadorTransacao: identificadorTransacao,
      operacao: operacao,
    );
  }

  static Future<Map<String, dynamic>> testeComunicacao({
    required String identificadorTransacao,
    required PaygoTefOperacaoTefEnum operacao, //enum dentro de paygo_tef_operacoes_enum.dart
  }) {
    return _platform.testeComunicacao(
      identificadorTransacao: identificadorTransacao,
      operacao: operacao,
    );
  }

  static Future<Map<String, dynamic>> instalarPdc({
    required String identificadorTransacao,
    required PaygoTefOperacaoTefEnum operacao, //enum dentro de paygo_tef_operacoes_enum.dart
    required String estabelecimentoCNPJouCPF,
  }) async {
    var response = await _platform.instalarPdc(
      identificadorTransacao: identificadorTransacao,
      operacao: operacao,
      estabelecimentoCNPJouCPF: estabelecimentoCNPJouCPF!,
    );

    String? encodedString;
    String? decodedString;
    if (response['map'] is Map<String, dynamic>) {
      Map<String, dynamic> responseMap = response['map'];

      //decodificando url-encoded de comprovante completo
      //este comprovante completo, é usado em relatórios apenas
      if (responseMap['comprovanteCompletoString'] != null) {
        encodedString = responseMap['comprovanteCompletoString'];
        if (encodedString != null && encodedString != '') {
          decodedString = await DecodeHtmlToStringHtml().call(encodedString);
          responseMap['comprovanteCompletoString'] = decodedString;
          //responseMap[PaygoTef.keyComprovanteHtmlStringTela] = decodedString;
        }
      }

      //ajustando os comprovantes de impressão e sobrescrevendo o map
      //que contém eles.
      response['map'] = responseMap;
    }
    return response;
  }

  static Future<Map<String, dynamic>> enviarEntradaTransacaoReimpressao({
    required String identificadorTransacao,
    required PaygoTefOperacaoTefEnum operacao, //enum dentro de paygo_tef_operacoes_enum.dart
  }) async {
    var response = await _platform.enviarEntradaTransacaoReimpressao(
      identificadorTransacao: identificadorTransacao,
      operacao: operacao,
    );

    String? encodedString;
    String? decodedString;
    if (response['map'] is Map<String, dynamic>) {
      Map<String, dynamic> responseMap = response['map'];

      //decodificando url-encoded de comprovante completo
      //este comprovante completo, é usado em relatórios apenas
      if (responseMap['comprovanteCompletoString'] != null) {
        encodedString = responseMap['comprovanteCompletoString'];
        if (encodedString != null && encodedString != '') {
          decodedString = await DecodeHtmlToStringHtml().call(encodedString);
          responseMap['comprovanteCompletoString'] = decodedString;
          //responseMap[PaygoTef.keyComprovanteHtmlStringTela] = decodedString;
        }
      }

      //ajustando os comprovantes de impressão e sobrescrevendo o map
      //que contém eles.
      response['map'] = responseMap;
    }
    return response;
  }

  static Future<Map<String, dynamic>> enviarEntradaRelatorioResumido({
    required String identificadorTransacao,
    required PaygoTefOperacaoTefEnum operacao, //enum dentro de paygo_tef_operacoes_enum.dart
  }) async {
    var response = await _platform.enviarEntradaRelatorioResumido(
      identificadorTransacao: identificadorTransacao,
      operacao: operacao,
    );

    String? encodedString;
    String? decodedString;
    if (response['map'] is Map<String, dynamic>) {
      Map<String, dynamic> responseMap = response['map'];

      //decodificando url-encoded de comprovante completo
      //este comprovante completo, é usado em relatórios apenas
      if (responseMap['comprovanteCompletoString'] != null) {
        encodedString = responseMap['comprovanteCompletoString'];
        if (encodedString != null && encodedString != '') {
          decodedString = await DecodeHtmlToStringHtml().call(encodedString);
          //responseMap[PaygoTef.keyComprovanteCompleto] = decodedString;
          responseMap[PaygoTef.keyComprovanteHtmlStringTela] = decodedString;
        }
      }

      //ajustando os comprovantes de impressão e sobrescrevendo o map
      //que contém eles.
      response['map'] = responseMap;
    }
    return response;
  }

  static Future<Map<String, dynamic>> enviarEntradaRelatorioSintetico({
    required String identificadorTransacao,
    required PaygoTefOperacaoTefEnum operacao, //enum dentro de paygo_tef_operacoes_enum.dart
  }) async {
    var response = await _platform.enviarEntradaRelatorioSintetico(
      identificadorTransacao: identificadorTransacao,
      operacao: operacao,
    );

    String? encodedString;
    String? decodedString;
    if (response['map'] is Map<String, dynamic>) {
      Map<String, dynamic> responseMap = response['map'];

      //decodificando url-encoded de comprovante completo
      //este comprovante completo, é usado em relatórios apenas
      if (responseMap['comprovanteCompletoString'] != null) {
        encodedString = responseMap['comprovanteCompletoString'];
        if (encodedString != null && encodedString != '') {
          decodedString = await DecodeHtmlToStringHtml().call(encodedString);
          //responseMap[PaygoTef.keyComprovanteCompleto] = decodedString;
          responseMap[PaygoTef.keyComprovanteHtmlStringTela] = decodedString;
        }
      }

      //ajustando os comprovantes de impressão e sobrescrevendo o map
      //que contém eles.
      response['map'] = responseMap;
    }
    return response;
  }

  static Future<Map<String, dynamic>> enviarEntradaRelatorioDetalhado({
    required String identificadorTransacao,
    required PaygoTefOperacaoTefEnum operacao, //enum dentro de paygo_tef_operacoes_enum.dart
  }) async {
    var response = await _platform.enviarEntradaRelatorioDetalhado(
      identificadorTransacao: identificadorTransacao,
      operacao: operacao,
    );

    String? encodedString;
    String? decodedString;
    if (response['map'] is Map<String, dynamic>) {
      Map<String, dynamic> responseMap = response['map'];

      //decodificando url-encoded de comprovante completo
      //este comprovante completo, é usado em relatórios apenas
      if (responseMap['comprovanteCompletoString'] != null) {
        encodedString = responseMap['comprovanteCompletoString'];
        if (encodedString != null && encodedString != '') {
          decodedString = await DecodeHtmlToStringHtml().call(encodedString);
          //responseMap[PaygoTef.keyComprovanteCompleto] = decodedString;
          responseMap[PaygoTef.keyComprovanteHtmlStringTela] = decodedString;
        }
      }

      //ajustando os comprovantes de impressão e sobrescrevendo o map
      //que contém eles.
      response['map'] = responseMap;
    }
    return response;
  }
}
