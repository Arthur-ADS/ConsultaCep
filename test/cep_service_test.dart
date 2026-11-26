// test/cep_service_test.dart — Passo 8 (6 testes, sem rede)
import 'dart:convert';

import 'package:consulta_cep/servicos/cep_service.dart';
import 'package:consulta_cep/telas/consulta_cep_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Resposta da ViaCEP para 01001-000 (Passo 1).
const _pracaDaSe = {
  'cep': '01001-000',
  'logradouro': 'Praça da Sé',
  'complemento': 'lado ímpar',
  'unidade': '',
  'bairro': 'Sé',
  'localidade': 'São Paulo',
  'uf': 'SP',
  'estado': 'São Paulo',
  'regiao': 'Sudeste',
  'ibge': '3550308',
  'gia': '1004',
  'ddd': '11',
  'siafi': '7107',
};

/// Cria uma resposta JSON em UTF-8, como a da ViaCEP.
http.Response _json(Object corpo, [int status = 200]) => http.Response(
      jsonEncode(corpo),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

void main() {
  test('converte a resposta em Endereco', () async {
    final cliente = MockClient((requisicao) async {
      // Confere a URL montada pelo serviço (hífen removido).
      expect(requisicao.url.toString(),
          'https://viacep.com.br/ws/01001000/json/');
      return _json(_pracaDaSe);
    });

    final endereco = await CepService(client: cliente).buscar('01001-000');
    expect(endereco.logradouro, 'Praça da Sé');
    expect(endereco.cidadeUf, 'São Paulo - SP');
  });

  test('formato inválido não acessa a rede', () async {
    final cliente =
        MockClient((_) async => fail('não deveria acessar a rede'));
    await expectLater(
      CepService(client: cliente).buscar('123'),
      throwsA(isA<CepInvalidoException>()),
    );
  });

  test('falha de rede vira FalhaConexaoException', () async {
    final cliente =
        MockClient((_) async => throw http.ClientException('sem rede'));
    await expectLater(
      CepService(client: cliente).buscar('01001000'),
      throwsA(isA<FalhaConexaoException>()),
    );
  });

  test('CEP inexistente vira CepNaoEncontradoException', () async {
    final cliente = MockClient((_) async => _json({'erro': 'true'}));
    await expectLater(
      CepService(client: cliente).buscar('99999999'),
      throwsA(isA<CepNaoEncontradoException>()),
    );
  });

  test('status 400 vira CepInvalidoException', () async {
    final cliente = MockClient((_) async => http.Response('', 400));
    await expectLater(
      CepService(client: cliente).buscar('12345678'),
      throwsA(isA<CepInvalidoException>()),
    );
  });

  testWidgets('tela: carregando, depois endereço e histórico',
      (tester) async {
    final cliente = MockClient((_) async {
      // Atraso para que o estado "carregando" fique visível no teste.
      await Future<void>.delayed(const Duration(milliseconds: 100));
      return _json(_pracaDaSe);
    });

    await tester.pumpWidget(MaterialApp(
      home: ConsultaCepScreen(servico: CepService(client: cliente)),
    ));

    await tester.enterText(find.byType(TextField), '01001000');
    await tester.tap(find.text('Consultar'));
    await tester.pump(); // primeiro quadro: carregando

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 200)); // resposta chega
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Logradouro: Praça da Sé'), findsOneWidget);
    expect(find.text('Consultas recentes'), findsOneWidget);
    expect(find.byKey(const ValueKey('01001-000')), findsOneWidget);
  });
}
