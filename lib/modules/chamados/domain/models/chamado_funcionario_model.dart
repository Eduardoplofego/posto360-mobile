/// Um colaborador da filial do chamado, usado pelo campo de tipo
/// `funcionario`.
///
/// A lista de quem pode ser escolhido vem da API junto com o campo (como os
/// tanques), ja filtrada: so colaboradores ativos da filial do chamado.
class ChamadoFuncionarioModel {
  final String id;
  final String nome;

  /// Cargo (ex.: FRENTISTA). Ajuda a separar homonimos na lista.
  final String? tipo;

  const ChamadoFuncionarioModel({
    required this.id,
    required this.nome,
    this.tipo,
  });

  /// Nome para mostrar na tela. O campo pode ter ficado so com o id, se o
  /// colaborador saiu da lista sem deixar o nome gravado.
  String get nomeExibicao => nome.isEmpty ? 'Colaborador sem nome' : nome;

  factory ChamadoFuncionarioModel.fromMap(Map<String, dynamic> map) {
    final tipo = (map['tipo'] ?? '').toString().trim();
    return ChamadoFuncionarioModel(
      id: (map['id'] ?? '').toString(),
      nome: (map['nome'] ?? '').toString().trim(),
      tipo: tipo.isEmpty ? null : tipo,
    );
  }
}
