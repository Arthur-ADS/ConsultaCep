// lib/servicos/cep_service.dart
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../modelo/endereco.dart';

/// Base de todas as falhas de consulta: a tela trata apenas este tipo.
abstract class ErroConsultaCep implements Exception {
  final String mensagem;
  const ErroConsultaCep(this.mensagem);

  @override
  String toString() => mensagem;
}

class CepInvalidoException extends ErroConsultaCep {
  const CepInvalidoException() : super('CEP inválido: informe os 8 dígitos.');
}

class CepNaoEncontradoException extends ErroConsultaCep {
  const CepNaoEncontradoException(String cep)
      : super('CEP $cep não encontrado.');
}

class FalhaConexaoException extends ErroConsultaCep {
  const FalhaConexaoException(super.mensagem);
}

class CepService {
  /// Cliente HTTP recebido pelo construtor (injeção de dependência):
  /// no aplicativo, um cliente real; nos testes, um MockClient sem rede.
  final http.Client _client;
  static const tempoLimite = Duration(seconds: 10);

  CepService({http.Client? client}) : _client = client ?? http.Client();

  /// Mantém apenas os dígitos: "74.605-010" -> "74605010".
  static String somenteDigitos(String texto) =>
      texto.replaceAll(RegExp(r'[^0-9]'), '');

  Future<Endereco> buscar(String texto) async {
    // 1. Validar ANTES de acessar a rede.
    final cep = somenteDigitos(texto);
    if (cep.length != 8) throw const CepInvalidoException();

    // 2. Enviar a requisição, transformando falhas de rede em exceção própria.
    final uri = Uri.https('viacep.com.br', '/ws/$cep/json/');
    final http.Response resposta;
    try {
      resposta = await _client.get(uri).timeout(tempoLimite);
    } on TimeoutException {
      throw const FalhaConexaoException(
          'O servidor demorou demais para responder. Tente novamente.');
    } catch (_) {
      throw const FalhaConexaoException(
          'Não foi possível conectar. Verifique a conexão com a Internet.');
    }

    // 3. Interpretar o código de status.
    if (resposta.statusCode == 400) throw const CepInvalidoException();
    if (resposta.statusCode != 200) {
      throw FalhaConexaoException(
          'O serviço respondeu com erro (HTTP ${resposta.statusCode}).');
    }

    // 4. Decodificar o corpo e verificar o aviso de CEP inexistente.
    final Map<String, dynamic> json;
    try {
      json = jsonDecode(resposta.body) as Map<String, dynamic>;
    } catch (_) {
      throw const FalhaConexaoException(
          'O serviço enviou uma resposta inesperada.');
    }
    if (json['erro'] == true || json['erro'] == 'true') {
      throw CepNaoEncontradoException(cep);
    }

    // 5. Converter em objeto.
    return Endereco.fromJson(json);
  }

  /// Libera as conexões abertas pelo cliente.
  void fechar() => _client.close();
}
