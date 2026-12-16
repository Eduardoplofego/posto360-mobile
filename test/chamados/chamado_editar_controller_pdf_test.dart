import 'package:flutter_test/flutter_test.dart';
import 'package:posto360/modules/chamados/chamado_editar_controller.dart';
import 'package:posto360/modules/chamados/domain/models/chamado_campo_model.dart';
import 'package:posto360/modules/chamados/domain/models/chamado_model.dart';
import 'package:posto360/modules/chamados/domain/models/chamado_template_model.dart';
import 'package:posto360/modules/chamados/domain/models/upload_pdf_dto.dart';
import 'package:posto360/modules/chamados/infra/services/chamados_service.dart';
import 'package:posto360/modules/core/domain/dto/result_action_dto.dart';

const _base =
    'https://x.supabase.co/storage/v1/object/public/chamados-arquivos';
const _salvoA = '$_base/chamados-arquivos-1-a.pdf';
const _salvoB = '$_base/chamados-arquivos-2-b.pdf';

class _ServiceFalso extends ChamadosService {
  List<Map<String, dynamic>> campos;
  bool falharAtualizar = false;
  String? falharEnvioDe;
  final enviados = <String>[];
  final payloads = <List<Map<String, dynamic>>>[];

  _ServiceFalso(this.campos);

  @override
  Future<ResultActionDTO<List<ChamadoCampoModel>>> getCamposChamado({
    required int chamadoId,
  }) async => ResultActionDTO.success(
    data: campos.map(ChamadoCampoModel.fromMap).toList(),
  );

  @override
  Future<ResultActionDTO<String?>> enviarPdf({
    required int chamadoId,
    required int respostaId,
    required UploadPdfDto pdf,
  }) async {
    if (pdf.nome == falharEnvioDe) {
      return ResultActionDTO.failure('falhou ${pdf.nome}', null);
    }
    enviados.add(pdf.nome);
    return ResultActionDTO.success(data: '$_base/novo-${pdf.nome}');
  }

  @override
  Future<ResultActionDTO<bool>> atualizarCampos({
    required int chamadoId,
    required List<Map<String, dynamic>> campos,
  }) async {
    payloads.add(campos);
    return falharAtualizar
        ? ResultActionDTO.failure('erro ao salvar', false)
        : ResultActionDTO.success(data: true);
  }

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

Map<String, dynamic> _campoPdf({
  List<String> urls = const [],
  bool obrigatorio = true,
}) => {
  'id': 10,
  'tipo': 'pdf',
  'descricao': 'Nota fiscal',
  'obrigatorio': obrigatorio,
  'ordem': 1,
  'valorTexto': null,
  'valorJson': [
    for (final u in urls) {'url': u, 'nome': u.split('-').last, 'action': null},
  ],
};

UploadPdfDto _pdf(String nome) =>
    UploadPdfDto(path: '/tmp/$nome', nome: nome, tamanho: 1000);

Future<(ChamadoEditarController, _ServiceFalso)> _montar(
  Map<String, dynamic> campo,
) async {
  final service = _ServiceFalso([campo]);
  final controller = ChamadoEditarController(
    chamadoId: 1,
    chamadoArg: null,
    chamadosService: service,
  );
  await controller.onReady();
  return (controller, service);
}

List<String> _urls(List<Map<String, dynamic>> payload) =>
    (payload.single['valorJson'] as List)
        .map((v) => (v as Map)['url'] as String)
        .toList();

void main() {
  test('campo pdf é reconhecido e lê nome e url', () async {
    final (controller, _) = await _montar(_campoPdf(urls: [_salvoA]));
    final campo = controller.campos.single;
    expect(campo.tipo, ChamadoCampoTipo.pdf);
    expect(campo.arquivos.single.url, _salvoA);
    expect(campo.arquivos.single.nome, 'a.pdf');
    expect(campo.hasResposta, isTrue);
  });

  test('obrigatório exige pelo menos um PDF', () async {
    final (controller, service) = await _montar(_campoPdf());
    final campo = controller.campos.single;
    expect(controller.campoPendente(campo), isTrue);

    final r = await controller.salvar();
    expect(r.ok, isFalse);
    expect(service.payloads, isEmpty);

    controller.adicionarPdfs(10, [_pdf('n.pdf')]);
    expect(controller.campoPendente(campo), isFalse);
  });

  test('remover o único PDF salvo deixa o obrigatório pendente', () async {
    final (controller, _) = await _montar(_campoPdf(urls: [_salvoA]));
    final campo = controller.campos.single;
    expect(controller.campoPendente(campo), isFalse);
    controller.toggleRemocaoPdf(10, _salvoA);
    expect(controller.campoPendente(campo), isTrue);
    controller.toggleRemocaoPdf(10, _salvoA);
    expect(controller.campoPendente(campo), isFalse);
  });

  test('salvar sobe os novos e manda a lista final', () async {
    final (controller, service) = await _montar(
      _campoPdf(urls: [_salvoA, _salvoB]),
    );
    controller.toggleRemocaoPdf(10, _salvoA);
    controller.adicionarPdfs(10, [_pdf('n1.pdf'), _pdf('n2.pdf')]);

    final r = await controller.salvar();
    expect(r.ok, isTrue);
    expect(service.enviados, ['n1.pdf', 'n2.pdf']);
    expect(service.payloads.single.single['tipo'], 'pdf');
    expect(_urls(service.payloads.single), [
      _salvoB,
      '$_base/novo-n1.pdf',
      '$_base/novo-n2.pdf',
    ]);
  });

  test('sem mexer no campo pdf, ele não vai no payload', () async {
    final (controller, service) = await _montar(_campoPdf(urls: [_salvoA]));
    final r = await controller.salvar();
    expect(r.ok, isTrue);
    expect(service.payloads, isEmpty);
    expect(service.enviados, isEmpty);
  });

  test('falha no upload não chama atualizar-campos', () async {
    final (controller, service) = await _montar(_campoPdf());
    service.falharEnvioDe = 'n2.pdf';
    controller.adicionarPdfs(10, [_pdf('n1.pdf'), _pdf('n2.pdf')]);

    final r = await controller.salvar();
    expect(r.ok, isFalse);
    expect(r.error, 'falhou n2.pdf');
    expect(service.payloads, isEmpty);
    expect(controller.isSaving, isFalse);
    expect(controller.progressoEnvio, isEmpty);

    // Nova tentativa: o que já subiu não sobe de novo.
    service.falharEnvioDe = null;
    final r2 = await controller.salvar();
    expect(r2.ok, isTrue);
    expect(service.enviados, ['n1.pdf', 'n2.pdf']);
  });

  test('atualizar-campos falhou: tentar de novo não reenvia o PDF', () async {
    final (controller, service) = await _montar(_campoPdf());
    service.falharAtualizar = true;
    controller.adicionarPdfs(10, [_pdf('n1.pdf')]);

    expect((await controller.salvar()).ok, isFalse);
    expect(controller.pdfsNovosFor(10), hasLength(1));

    service.falharAtualizar = false;
    expect((await controller.salvar()).ok, isTrue);
    expect(service.enviados, ['n1.pdf']);
    expect(_urls(service.payloads.last), ['$_base/novo-n1.pdf']);
  });
}
