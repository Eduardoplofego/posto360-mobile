/// PDF ja salvo num campo `pdf` do chamado. O `nome` vem da API (tirado da
/// propria URL pelo Desktop); sem ele, usa o fim da URL.
class ChamadoCampoArquivoModel {
  final String url;
  final String nome;

  ChamadoCampoArquivoModel({required this.url, required this.nome});

  factory ChamadoCampoArquivoModel.fromMap(Map<String, dynamic> map) {
    final url = (map['url'] ?? '').toString();
    final nome = (map['nome'] ?? '').toString().trim();
    return ChamadoCampoArquivoModel(
      url: url,
      nome: nome.isNotEmpty ? nome : _nomeDaUrl(url),
    );
  }

  static String _nomeDaUrl(String url) {
    var ultimo = url.split('?').first.split('/').last;
    try {
      ultimo = Uri.decodeComponent(ultimo);
    } catch (_) {}
    return ultimo.isNotEmpty ? ultimo : 'arquivo.pdf';
  }
}
