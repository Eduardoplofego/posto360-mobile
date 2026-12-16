import 'package:posto360/modules/chamados/domain/models/chamado_campo_arquivo_model.dart';
import 'package:posto360/modules/chamados/domain/models/chamado_campo_foto_model.dart';
import 'package:posto360/modules/chamados/domain/models/chamado_funcionario_model.dart';
import 'package:posto360/modules/chamados/domain/models/chamado_tanque_model.dart';

enum ChamadoCampoTipo {
  text,
  number,
  boolean,
  select,
  photo,
  pdf,
  tanques,
  funcionario,
  date,
  unknown,
}

ChamadoCampoTipo _parseTipo(String? raw) {
  switch (raw) {
    case 'text':
      return ChamadoCampoTipo.text;
    case 'number':
      return ChamadoCampoTipo.number;
    case 'bool':
    case 'boolean':
      return ChamadoCampoTipo.boolean;
    case 'select':
      return ChamadoCampoTipo.select;
    case 'photo':
      return ChamadoCampoTipo.photo;
    case 'pdf':
      return ChamadoCampoTipo.pdf;
    case 'tanques':
      return ChamadoCampoTipo.tanques;
    case 'funcionario':
      return ChamadoCampoTipo.funcionario;
    case 'date':
      return ChamadoCampoTipo.date;
    default:
      return ChamadoCampoTipo.unknown;
  }
}

class ChamadoCampoModel {
  final int id;
  final String descricao;
  final String? valorTexto;
  final List<ChamadoCampoFotoModel> fotos;

  /// PDFs ja salvos. So vem preenchido em campo tipo `pdf`.
  final List<ChamadoCampoArquivoModel> arquivos;
  final List<String> opcoes;
  final bool obrigatorio;
  final int ordem;
  final String? placeholder;
  final ChamadoCampoTipo tipo;
  final String tipoRaw;

  /// Tanques da filial do chamado. So vem preenchido em campo tipo `tanques`.
  final List<ChamadoTanqueModel> tanques;

  /// Litros ja lancados por tanque, indexados pelo `tanqueId`.
  final Map<String, double> litrosPorTanque;

  /// Colaboradores ativos da filial do chamado, para escolher. So vem
  /// preenchido em campo tipo `funcionario`.
  final List<ChamadoFuncionarioModel> funcionarios;

  /// Colaborador ja salvo no campo `funcionario`. Pode nao estar mais em
  /// [funcionarios], se saiu da filial depois de escolhido.
  final ChamadoFuncionarioModel? funcionario;

  ChamadoCampoModel({
    required this.id,
    required this.descricao,
    required this.valorTexto,
    required this.fotos,
    required this.arquivos,
    required this.opcoes,
    required this.obrigatorio,
    required this.ordem,
    required this.placeholder,
    required this.tipo,
    required this.tipoRaw,
    required this.tanques,
    required this.litrosPorTanque,
    required this.funcionarios,
    required this.funcionario,
  });

  bool get hasResposta {
    if (tipo == ChamadoCampoTipo.photo) return fotos.isNotEmpty;
    if (tipo == ChamadoCampoTipo.pdf) return arquivos.isNotEmpty;
    if (tipo == ChamadoCampoTipo.tanques) return litrosPorTanque.isNotEmpty;
    if (tipo == ChamadoCampoTipo.funcionario) return funcionario != null;
    return (valorTexto ?? '').trim().isNotEmpty;
  }

  factory ChamadoCampoModel.fromMap(Map<String, dynamic> map) {
    final tipoRaw = (map['tipo'] ?? '').toString();
    final tipo = _parseTipo(tipoRaw);

    // `valorJson` carrega coisas diferentes conforme o tipo: fotos no campo de
    // foto, PDFs no campo de pdf, litros por tanque no campo de tanques e o
    // colaborador escolhido no campo de funcionario.
    final rawJson = map['valorJson'];
    final fotos = <ChamadoCampoFotoModel>[];
    final arquivos = <ChamadoCampoArquivoModel>[];
    final litrosPorTanque = <String, double>{};
    ChamadoFuncionarioModel? funcionarioSalvo;
    if (rawJson is List) {
      for (final item in rawJson) {
        if (item is! Map<String, dynamic>) continue;
        if (tipo == ChamadoCampoTipo.pdf) {
          final arquivo = ChamadoCampoArquivoModel.fromMap(item);
          if (arquivo.url.isNotEmpty) arquivos.add(arquivo);
        } else if (tipo == ChamadoCampoTipo.tanques) {
          final tanqueId = (item['tanqueId'] ?? '').toString();
          final litros = (item['litros'] as num?)?.toDouble();
          if (tanqueId.isNotEmpty && litros != null) {
            litrosPorTanque[tanqueId] = litros;
          }
        } else if (tipo == ChamadoCampoTipo.funcionario) {
          // O campo guarda um colaborador so: vale o primeiro com id.
          if (funcionarioSalvo == null) {
            final salvo = ChamadoFuncionarioModel.fromMap(item);
            if (salvo.id.isNotEmpty) funcionarioSalvo = salvo;
          }
        } else {
          fotos.add(ChamadoCampoFotoModel.fromMap(item));
        }
      }
    }

    final rawTanques = map['tanques'];
    final tanques = rawTanques is List
        ? rawTanques
              .whereType<Map<String, dynamic>>()
              .map(ChamadoTanqueModel.fromMap)
              .toList()
        : <ChamadoTanqueModel>[];

    final rawFuncionarios = map['funcionarios'];
    final funcionarios = rawFuncionarios is List
        ? rawFuncionarios
              .whereType<Map<String, dynamic>>()
              .map(ChamadoFuncionarioModel.fromMap)
              .where((f) => f.id.isNotEmpty)
              .toList()
        : <ChamadoFuncionarioModel>[];

    // O salvo vem so com id e nome. Se ele ainda esta na lista da filial, usa
    // o item da lista, que tambem traz o cargo.
    ChamadoFuncionarioModel? funcionario = funcionarioSalvo;
    if (funcionarioSalvo != null) {
      for (final f in funcionarios) {
        if (f.id == funcionarioSalvo.id) {
          funcionario = f;
          break;
        }
      }
    }

    final rawOpcoes = map['opcoes'];
    final opcoes = rawOpcoes is List
        ? rawOpcoes.map((o) => o.toString()).toList()
        : <String>[];

    return ChamadoCampoModel(
      id: (map['id'] as num?)?.toInt() ?? 0,
      descricao: map['descricao'] ?? '',
      valorTexto: map['valorTexto']?.toString(),
      fotos: fotos,
      arquivos: arquivos,
      opcoes: opcoes,
      obrigatorio: map['obrigatorio'] == true,
      ordem: (map['ordem'] as num?)?.toInt() ?? 0,
      placeholder: map['placeholder']?.toString(),
      tipo: tipo,
      tipoRaw: tipoRaw,
      tanques: tanques,
      litrosPorTanque: litrosPorTanque,
      funcionarios: funcionarios,
      funcionario: funcionario,
    );
  }
}
