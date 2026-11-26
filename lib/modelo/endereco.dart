// lib/modelo/endereco.dart

/// Endereço retornado pela ViaCEP. Imutável.
class Endereco {
  final String cep;
  final String logradouro;
  final String complemento;
  final String bairro;
  final String localidade; // cidade
  final String uf;
  final String ddd;

  const Endereco({
    required this.cep,
    required this.logradouro,
    required this.complemento,
    required this.bairro,
    required this.localidade,
    required this.uf,
    required this.ddd,
  });

  /// Cria um Endereco a partir do Map produzido por jsonDecode.
  factory Endereco.fromJson(Map<String, dynamic> json) {
    return Endereco(
      cep: _texto(json['cep']),
      logradouro: _texto(json['logradouro']),
      complemento: _texto(json['complemento']),
      bairro: _texto(json['bairro']),
      localidade: _texto(json['localidade']),
      uf: _texto(json['uf']),
      ddd: _texto(json['ddd']),
    );
  }

  /// Converte um valor do JSON em texto; ausência vira texto vazio.
  static String _texto(Object? valor) => valor?.toString() ?? '';

  /// "Goiânia - GO"
  String get cidadeUf => '$localidade - $uf';

  /// CEPs gerais de cidades pequenas não têm logradouro nem bairro.
  bool get ehCepGeral => logradouro.isEmpty;

  @override
  String toString() => '$cep: $logradouro, $bairro, $cidadeUf';
}
