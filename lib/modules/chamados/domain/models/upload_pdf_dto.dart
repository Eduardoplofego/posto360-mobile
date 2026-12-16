/// PDF escolhido no aparelho e ainda nao salvo no chamado.
///
/// O arquivo so sobe para o Storage ao salvar; `urlEnviada` guarda a URL
/// publica depois do upload, para que uma nova tentativa de salvar (quando o
/// atualizar-campos falhou) nao suba o mesmo arquivo de novo.
class UploadPdfDto {
  final String path;
  final String nome;
  final int tamanho;
  String? urlEnviada;

  UploadPdfDto({
    required this.path,
    required this.nome,
    required this.tamanho,
    this.urlEnviada,
  });
}

/// Resposta de /api/mobile/chamados/url-upload-pdf.
class UrlUploadPdfDto {
  final String path;
  final String token;
  final String publicUrl;
  final String nome;

  UrlUploadPdfDto({
    required this.path,
    required this.token,
    required this.publicUrl,
    required this.nome,
  });

  factory UrlUploadPdfDto.fromMap(Map<String, dynamic> map) {
    return UrlUploadPdfDto(
      path: (map['path'] ?? '').toString(),
      token: (map['token'] ?? '').toString(),
      publicUrl: (map['publicUrl'] ?? '').toString(),
      nome: (map['nome'] ?? '').toString(),
    );
  }
}
