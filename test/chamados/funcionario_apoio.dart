import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:posto360/modules/chamados/domain/models/chamado_campo_model.dart';
import 'package:posto360/modules/chamados/domain/models/chamado_model.dart';
import 'package:posto360/modules/chamados/domain/models/chamado_template_model.dart';
import 'package:posto360/modules/chamados/domain/models/upload_pdf_dto.dart';
import 'package:posto360/modules/chamados/infra/services/chamados_service.dart';
import 'package:posto360/modules/core/domain/dto/result_action_dto.dart';

/// Apoio dos testes do campo `funcionario`: a API trocada por um servico que
/// devolve os campos em memoria e guarda o que foi mandado salvar.
class ServiceFalso extends ChamadosService {
  /// O que a API devolve em `campos`, no formato do JSON.
  List<Map<String, dynamic>> campos;

  /// Quando preenchido, o salvar falha com esta mensagem.
  String? erroAoAtualizar;

  /// Cada chamada de salvar, com os campos enviados.
  final payloads = <List<Map<String, dynamic>>>[];

  ServiceFalso(this.campos);

  @override
  Future<ResultActionDTO<List<ChamadoCampoModel>>> getCamposChamado({
    required int chamadoId,
  }) async => ResultActionDTO.success(
    data: campos.map(ChamadoCampoModel.fromMap).toList(),
  );

  @override
  Future<ResultActionDTO<bool>> atualizarCampos({
    required int chamadoId,
    required List<Map<String, dynamic>> campos,
  }) async {
    payloads.add(campos);
    final erro = erroAoAtualizar;
    return erro != null
        ? ResultActionDTO.failure(erro, false)
        : ResultActionDTO.success(data: true);
  }

  @override
  Future<ResultActionDTO<String?>> enviarPdf({
    required int chamadoId,
    required int respostaId,
    required UploadPdfDto pdf,
  }) => throw UnimplementedError();

  @override
  Future<ResultActionDTO<List<ChamadoModel>>> getChamadosAbertos({
    required int filialId,
    required int empresaId,
  }) => throw UnimplementedError();

  @override
  Future<ResultActionDTO<List<ChamadoTemplateModel>>> getTemplatesAbrirChamado({
    required int empresaId,
  }) => throw UnimplementedError();

  @override
  Future<ResultActionDTO<int?>> abrirChamado({
    required int templateId,
    required String abertoPor,
    required String titulo,
    required int filialId,
    required int empresaId,
  }) => throw UnimplementedError();
}

/// Troca a tela padrao do teste (800x600, sem barra de status) por uma de
/// celular: 360x780 com barra de status de 24. O cabecalho das telas do app
/// conta com a barra de status para caber.
void usarTelaDeCelular(WidgetTester tester) {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.padding = const FakeViewPadding(top: 72);
  addTearDown(tester.view.reset);
}

/// Lista como a API devolve: so ativos da filial do chamado, em ordem
/// alfabetica, com o cargo (que pode faltar).
const ativosDaFilial = <Map<String, dynamic>>[
  {'id': 'u-ana', 'nome': 'Ana Souza', 'tipo': 'GERENTE'},
  {'id': 'u-joao', 'nome': 'João Pereira', 'tipo': 'FRENTISTA'},
  {'id': 'u-zeca', 'nome': 'Zeca Lima', 'tipo': null},
];

/// Um campo `funcionario` (id 20, "Responsável") como vem da API. [salvo] e o
/// item de `valorJson`: `{id, nome}` de quem ja esta gravado.
Map<String, dynamic> campoFuncionario({
  Map<String, dynamic>? salvo,
  bool obrigatorio = true,
  String? placeholder,
  List<Map<String, dynamic>> ativos = ativosDaFilial,
}) => {
  'id': 20,
  'tipo': 'funcionario',
  'descricao': 'Responsável',
  'obrigatorio': obrigatorio,
  'ordem': 1,
  'placeholder': placeholder,
  'valorTexto': salvo?['nome'],
  'valorJson': [if (salvo != null) salvo],
  'funcionarios': ativos,
};
