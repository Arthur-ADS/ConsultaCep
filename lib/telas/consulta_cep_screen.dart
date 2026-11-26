// lib/telas/consulta_cep_screen.dart
import 'package:flutter/material.dart';

import '../modelo/endereco.dart';
import '../servicos/cep_service.dart';
import '../widgets/cartao_endereco.dart';

class ConsultaCepScreen extends StatefulWidget {
  /// Opcional: permite que os testes forneçam um serviço com MockClient.
  final CepService? servico;

  const ConsultaCepScreen({super.key, this.servico});

  @override
  State<ConsultaCepScreen> createState() => _ConsultaCepScreenState();
}

class _ConsultaCepScreenState extends State<ConsultaCepScreen> {
  // Serviço recebido (testes) ou criado aqui (aplicativo).
  late final CepService _servico = widget.servico ?? CepService();
  final _campo = TextEditingController();

  bool _carregando = false;
  String? _erro;
  Endereco? _endereco;

  // Histórico: consultas bem-sucedidas, mais recente primeiro, sem repetição.
  List<Endereco> _historico = const [];

  @override
  void dispose() {
    _campo.dispose();
    if (widget.servico == null) _servico.fechar(); // só o que a tela criou
    super.dispose();
  }

  Future<void> _consultar([String? cep]) async {
    if (cep != null) _campo.text = cep; // consulta vinda do histórico
    FocusScope.of(context).unfocus(); // recolhe o teclado

    // 1. Entrar no estado "carregando" e limpar o resultado anterior.
    setState(() {
      _carregando = true;
      _erro = null;
      _endereco = null;
    });

    try {
      // 2. Aguardar o serviço.
      final endereco = await _servico.buscar(_campo.text);
      if (!mounted) return;
      // 3a. Sucesso: mostra o endereço e atualiza o histórico.
      setState(() {
        _endereco = endereco;
        _historico = [
          endereco, // o novo no topo
          for (final e in _historico)
            if (e.cep != endereco.cep) e, // sem repetir o mesmo CEP
        ].take(10).toList(); // no máximo 10
      });
    } on ErroConsultaCep catch (e) {
      if (!mounted) return;
      // 3b. Falha prevista: exibir a mensagem da exceção.
      setState(() => _erro = e.mensagem);
    } finally {
      // 4. Executado em qualquer caso: sair do estado "carregando".
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Consulta CEP')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _campo,
            keyboardType: TextInputType.number,
            maxLength: 9, // 8 dígitos e um hífen opcional
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _consultar(),
            decoration: const InputDecoration(
              labelText: 'CEP',
              hintText: '00000-000',
              prefixIcon: Icon(Icons.location_on_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            // Desabilitado durante a consulta: evita requisições repetidas.
            onPressed: _carregando ? null : () => _consultar(),
            icon: const Icon(Icons.search),
            label: const Text('Consultar'),
          ),
          const SizedBox(height: 24),
          _resultado(),
          if (_historico.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('Consultas recentes',
                style: Theme.of(context).textTheme.titleMedium),
            for (final e in _historico)
              ListTile(
                key: ValueKey(e.cep),
                leading: const Icon(Icons.history),
                title: Text(e.cep),
                subtitle: Text(e.cidadeUf),
                onTap: _carregando ? null : () => _consultar(e.cep),
              ),
          ],
        ],
      ),
    );
  }

  /// Escolhe o que exibir conforme o estado da consulta.
  Widget _resultado() {
    if (_carregando) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      );
    }
    final erro = _erro;
    if (erro != null) return MensagemErro(mensagem: erro);

    final endereco = _endereco;
    if (endereco != null) return CartaoEndereco(endereco: endereco);

    return const Text('Digite um CEP e toque em Consultar.',
        textAlign: TextAlign.center);
  }
}
