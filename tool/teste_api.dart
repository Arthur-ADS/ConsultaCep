// tool/teste_api.dart — Passos 3 e 4
// Executar com: dart run tool/teste_api.dart
// ignore_for_file: avoid_print
import 'dart:convert';

import 'package:consulta_cep/modelo/endereco.dart';
import 'package:http/http.dart' as http;

Future<void> main() async {
  // 1. Montar o endereço
  final uri = Uri.https('viacep.com.br', '/ws/01001000/json/');
  print('GET $uri');

  // 2. Enviar a requisição e aguardar a resposta
  final http.Response resposta = await http.get(uri);

  // 3. Examinar a resposta
  print('Status: ${resposta.statusCode}');
  print('Tipo: ${resposta.headers['content-type']}');
  print('Corpo:\n${resposta.body}');

  // 4. Converter em objeto
  final endereco = Endereco.fromJson(jsonDecode(resposta.body));
  print(endereco); // 01001-000: Praça da Sé, Sé, São Paulo - SP
  print(endereco.cidadeUf); // São Paulo - SP
}
