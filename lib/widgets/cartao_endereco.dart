// lib/widgets/cartao_endereco.dart
import 'package:flutter/material.dart';

import '../modelo/endereco.dart';

/// Exibe um endereço, uma informação por linha ("rótulo: valor").
class CartaoEndereco extends StatelessWidget {
  final Endereco endereco;

  const CartaoEndereco({super.key, required this.endereco});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _linha('CEP', endereco.cep),
            // collection if: CEPs gerais não têm logradouro nem bairro
            if (!endereco.ehCepGeral) ...[
              _linha('Logradouro', endereco.logradouro),
              if (endereco.complemento.isNotEmpty)
                _linha('Complemento', endereco.complemento),
              _linha('Bairro', endereco.bairro),
            ],
            _linha('Cidade', endereco.cidadeUf),
            _linha('DDD', endereco.ddd),
          ],
        ),
      ),
    );
  }

  Widget _linha(String rotulo, String valor) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Text('$rotulo: $valor'),
      );
}

/// Card com a mensagem de erro, nas cores de erro do tema.
class MensagemErro extends StatelessWidget {
  final String mensagem;

  const MensagemErro({super.key, required this.mensagem});

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Card(
      color: cores.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: cores.onErrorContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(mensagem,
                  style: TextStyle(color: cores.onErrorContainer)),
            ),
          ],
        ),
      ),
    );
  }
}
