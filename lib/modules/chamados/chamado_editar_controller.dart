import 'dart:convert';

import 'package:get/get.dart';
import 'package:posto360/modules/chamados/domain/models/chamado_campo_model.dart';
import 'package:posto360/modules/chamados/domain/models/chamado_funcionario_model.dart';
import 'package:posto360/modules/chamados/domain/models/chamado_model.dart';
import 'package:posto360/modules/chamados/domain/models/upload_pdf_dto.dart';
import 'package:posto360/modules/chamados/domain/models/upload_photo_dto.dart';
import 'package:posto360/modules/chamados/infra/services/chamados_service.dart';

class ChamadoEditarController extends GetxController {
  final int chamadoId;
  final ChamadoModel? chamadoArg;
  final ChamadosService _chamadosService;

  ChamadoEditarController({
    required this.chamadoId,
    required this.chamadoArg,
    required ChamadosService chamadosService,
  }) : _chamadosService = chamadosService;

  final _loading = false.obs;
  final _saving = false.obs;
  final _errorMessage = ''.obs;
  final _campos = <ChamadoCampoModel>[].obs;
  final _editsTexto = <int, String>{}.obs;
  final _photoDeletions = <int, Set<String>>{}.obs;
  final _photoUploads = <int, List<UploadPhotoDto>>{}.obs;
  final _editsTanques = <int, Map<String, String>>{}.obs;
  final _pdfRemocoes = <int, Set<String>>{}.obs;
  final _pdfsNovos = <int, List<UploadPdfDto>>{}.obs;

  /// Escolha do campo `funcionario` feita nesta sessao. A chave so existe
  /// quando o usuario mudou o campo; valor null quer dizer que ele limpou.
  final _editsFuncionario = <int, ChamadoFuncionarioModel?>{}.obs;
  final _progressoEnvio = ''.obs;

  bool get isLoading => _loading.value;
  bool get isSaving => _saving.value;
  String get errorMessage => _errorMessage.value;
  bool get hasError => _errorMessage.value.isNotEmpty;

  /// Texto de progresso enquanto os PDFs sobem ao salvar (ex.: "Enviando PDF
  /// 1 de 3..."); vazio fora disso.
  String get progressoEnvio => _progressoEnvio.value;
  List<ChamadoCampoModel> get campos => _campos.toList();
  ChamadoModel? get chamado => chamadoArg;

  String? valorTextoAtual(ChamadoCampoModel campo) {
    return _editsTexto[campo.id] ?? campo.valorTexto;
  }

  /// Litros por tanque como texto de input: parte do que ja veio salvo e
  /// aplica por cima o que o usuario digitou nesta sessao (inclusive campo
  /// apagado, que vira string vazia).
  Map<String, String> litrosAtuais(ChamadoCampoModel campo) {
    final atual = <String, String>{};
    campo.litrosPorTanque.forEach((tanqueId, litros) {
      atual[tanqueId] = litros.round().toString();
    });
    final edits = _editsTanques[campo.id];
    if (edits != null) atual.addAll(edits);
    return atual;
  }

  void setLitrosTanque(int campoId, String tanqueId, String valor) {
    final atual = Map<String, String>.from(
      _editsTanques[campoId] ?? <String, String>{},
    );
    atual[tanqueId] = valor;
    _editsTanques[campoId] = atual;
  }

  bool isFotoMarcadaParaExclusao(int campoId, String url) =>
      _photoDeletions[campoId]?.contains(url) ?? false;

  List<UploadPhotoDto> uploadsFor(int campoId) =>
      _photoUploads[campoId] ?? const [];

  void toggleExclusaoFoto(int campoId, String url) {
    final atual = Set<String>.from(_photoDeletions[campoId] ?? <String>{});
    if (atual.contains(url)) {
      atual.remove(url);
    } else {
      atual.add(url);
    }
    _photoDeletions[campoId] = atual;
  }

  void adicionarUpload(int campoId, UploadPhotoDto foto) {
    final atual = List<UploadPhotoDto>.from(
      _photoUploads[campoId] ?? <UploadPhotoDto>[],
    );
    atual.add(foto);
    _photoUploads[campoId] = atual;
  }

  void removerUpload(int campoId, int index) {
    final atual = List<UploadPhotoDto>.from(
      _photoUploads[campoId] ?? <UploadPhotoDto>[],
    );
    if (index >= 0 && index < atual.length) {
      atual.removeAt(index);
      _photoUploads[campoId] = atual;
    }
  }

  bool isPdfMarcadoParaRemocao(int campoId, String url) =>
      _pdfRemocoes[campoId]?.contains(url) ?? false;

  List<UploadPdfDto> pdfsNovosFor(int campoId) =>
      _pdfsNovos[campoId] ?? const [];

  void toggleRemocaoPdf(int campoId, String url) {
    final atual = Set<String>.from(_pdfRemocoes[campoId] ?? <String>{});
    if (!atual.remove(url)) atual.add(url);
    _pdfRemocoes[campoId] = atual;
  }

  void adicionarPdfs(int campoId, List<UploadPdfDto> pdfs) {
    final atual = List<UploadPdfDto>.from(
      _pdfsNovos[campoId] ?? <UploadPdfDto>[],
    );
    atual.addAll(pdfs);
    _pdfsNovos[campoId] = atual;
  }

  void removerPdfNovo(int campoId, int index) {
    final atual = List<UploadPdfDto>.from(
      _pdfsNovos[campoId] ?? <UploadPdfDto>[],
    );
    if (index >= 0 && index < atual.length) {
      atual.removeAt(index);
      _pdfsNovos[campoId] = atual;
    }
  }

  /// Colaborador do campo `funcionario`: o que o usuario escolheu nesta sessao
  /// (null se limpou) ou, se nao mexeu no campo, o que ja estava salvo.
  ChamadoFuncionarioModel? funcionarioAtual(ChamadoCampoModel campo) {
    if (_editsFuncionario.containsKey(campo.id)) {
      return _editsFuncionario[campo.id];
    }
    return campo.funcionario;
  }

  void setFuncionario(
    ChamadoCampoModel campo,
    ChamadoFuncionarioModel? funcionario,
  ) {
    // Voltar para quem ja estava salvo (ou limpar um campo que ja estava
    // vazio) nao e alteracao: o campo sai do que vai ser enviado.
    if (funcionario?.id == campo.funcionario?.id) {
      _editsFuncionario.remove(campo.id);
    } else {
      _editsFuncionario[campo.id] = funcionario;
    }
  }

  bool temAlteracoes() {
    if (_editsTexto.isNotEmpty) return true;
    if (_photoDeletions.values.any((s) => s.isNotEmpty)) return true;
    if (_photoUploads.values.any((l) => l.isNotEmpty)) return true;
    if (_editsTanques.values.any((m) => m.isNotEmpty)) return true;
    if (_pdfRemocoes.values.any((s) => s.isNotEmpty)) return true;
    if (_pdfsNovos.values.any((l) => l.isNotEmpty)) return true;
    if (_editsFuncionario.isNotEmpty) return true;
    return false;
  }

  bool campoPendente(ChamadoCampoModel campo) {
    if (!campo.obrigatorio) return false;
    if (campo.tipo == ChamadoCampoTipo.photo) {
      final mantidas = campo.fotos
          .where((f) => !isFotoMarcadaParaExclusao(campo.id, f.url))
          .length;
      final novas = uploadsFor(campo.id).length;
      return (mantidas + novas) == 0;
    }
    if (campo.tipo == ChamadoCampoTipo.pdf) {
      final mantidos = campo.arquivos
          .where((a) => !isPdfMarcadoParaRemocao(campo.id, a.url))
          .length;
      return (mantidos + pdfsNovosFor(campo.id).length) == 0;
    }
    if (campo.tipo == ChamadoCampoTipo.tanques) {
      // A carga raramente vai para todos os tanques, entao basta um lancado.
      return _lancamentosTanques(campo).isEmpty;
    }
    if (campo.tipo == ChamadoCampoTipo.funcionario) {
      return funcionarioAtual(campo) == null;
    }
    final v = (valorTextoAtual(campo) ?? '').trim();
    return v.isEmpty;
  }

  List<ChamadoCampoModel> get camposPendentes =>
      _campos.where(campoPendente).toList();

  void setValorTexto(int campoId, String? valor) {
    if (valor == null) {
      _editsTexto.remove(campoId);
    } else {
      _editsTexto[campoId] = valor;
    }
  }

  @override
  Future<void> onReady() async {
    super.onReady();
    await _loadCampos();
  }

  Future<void> onRefresh() async {
    await _loadCampos();
  }

  Future<void> _loadCampos() async {
    _loading.value = true;
    _errorMessage.value = '';
    if (chamadoId == 0) {
      _errorMessage.value = 'Chamado inválido.';
      _loading.value = false;
      return;
    }
    final result = await _chamadosService.getCamposChamado(
      chamadoId: chamadoId,
    );
    if (result.success) {
      _campos.assignAll(result.data ?? []);
      _editsTexto.clear();
      _photoDeletions.clear();
      _photoUploads.clear();
      _editsTanques.clear();
      _pdfRemocoes.clear();
      _pdfsNovos.clear();
      _editsFuncionario.clear();
    } else {
      _errorMessage.value = result.message;
      _campos.clear();
    }
    _loading.value = false;
  }

  Future<({bool ok, String? error})> salvar() async {
    final pendentes = camposPendentes;
    if (pendentes.isNotEmpty) {
      final nomes = pendentes.map((c) => c.descricao).join(', ');
      return (
        ok: false,
        error: 'Preencha os campos obrigatórios: $nomes',
      );
    }
    if (!temAlteracoes()) {
      return (ok: true, error: null);
    }
    _saving.value = true;
    final erroEnvio = await _enviarPdfsNovos();
    if (erroEnvio != null) {
      _saving.value = false;
      return (ok: false, error: erroEnvio);
    }
    final payload = _montarPayload();
    if (payload.isEmpty) {
      _saving.value = false;
      return (ok: true, error: null);
    }
    final result = await _chamadosService.atualizarCampos(
      chamadoId: chamadoId,
      campos: payload,
    );
    if (result.success) {
      await _loadCampos();
      _saving.value = false;
      return (ok: true, error: null);
    }
    _saving.value = false;
    return (ok: false, error: result.message);
  }

  /// Sobe para o Storage os PDFs escolhidos que ainda nao subiram. Para no
  /// primeiro erro; os que ja subiram guardam a URL e nao sobem de novo na
  /// proxima tentativa. Devolve a mensagem de erro, ou null se deu tudo certo.
  Future<String?> _enviarPdfsNovos() async {
    final pendentes = <(int, UploadPdfDto)>[
      for (final entry in _pdfsNovos.entries)
        for (final pdf in entry.value)
          if (pdf.urlEnviada == null) (entry.key, pdf),
    ];
    try {
      for (var i = 0; i < pendentes.length; i++) {
        final (campoId, pdf) = pendentes[i];
        _progressoEnvio.value = pendentes.length == 1
            ? 'Enviando PDF...'
            : 'Enviando PDF ${i + 1} de ${pendentes.length}...';
        final result = await _chamadosService.enviarPdf(
          chamadoId: chamadoId,
          respostaId: campoId,
          pdf: pdf,
        );
        if (!result.success || result.data == null) return result.message;
        pdf.urlEnviada = result.data;
      }
      return null;
    } finally {
      _progressoEnvio.value = '';
    }
  }

  /// Litros validos por tanque, na ordem em que os tanques vieram da API.
  /// Tanque em branco ou zerado nao entra: a descarga so cita onde houve carga.
  List<Map<String, dynamic>> _lancamentosTanques(ChamadoCampoModel campo) {
    final atuais = litrosAtuais(campo);
    final lancamentos = <Map<String, dynamic>>[];
    for (final tanque in campo.tanques) {
      final litros = int.tryParse((atuais[tanque.tanqueId] ?? '').trim());
      if (litros == null || litros <= 0) continue;
      lancamentos.add({'tanqueId': tanque.tanqueId, 'litros': litros});
    }
    return lancamentos;
  }

  List<Map<String, dynamic>> _montarPayload() {
    final out = <Map<String, dynamic>>[];
    for (final campo in _campos) {
      if (campo.tipo == ChamadoCampoTipo.photo) {
        final deletions = _photoDeletions[campo.id] ?? <String>{};
        final uploads = _photoUploads[campo.id] ?? <UploadPhotoDto>[];
        if (deletions.isEmpty && uploads.isEmpty) continue;
        final entries = <Map<String, dynamic>>[];
        for (final foto in campo.fotos) {
          if (deletions.contains(foto.url)) {
            entries.add({'url': foto.url, 'action': 'delete'});
          } else {
            entries.add({'url': foto.url, 'action': null});
          }
        }
        for (final upload in uploads) {
          entries.add({
            'action': 'upload',
            'dadosUpload': {
              'nome': upload.nome,
              'tipo': upload.tipo,
              'base64': base64Encode(upload.bytes),
            },
          });
        }
        out.add({
          'id': campo.id,
          'tipo': campo.tipoRaw,
          'valorJson': entries,
        });
      } else if (campo.tipo == ChamadoCampoTipo.pdf) {
        final remocoes = _pdfRemocoes[campo.id] ?? <String>{};
        final novos = _pdfsNovos[campo.id] ?? <UploadPdfDto>[];
        if (remocoes.isEmpty && novos.isEmpty) continue;
        // Lista FINAL do campo: o Desktop grava exatamente estes PDFs e apaga
        // do Storage os que sairam.
        out.add({
          'id': campo.id,
          'tipo': campo.tipoRaw,
          'valorJson': [
            for (final arquivo in campo.arquivos)
              if (!remocoes.contains(arquivo.url)) {'url': arquivo.url},
            for (final pdf in novos)
              if (pdf.urlEnviada != null) {'url': pdf.urlEnviada},
          ],
        });
      } else if (campo.tipo == ChamadoCampoTipo.tanques) {
        final edits = _editsTanques[campo.id];
        if (edits == null || edits.isEmpty) continue;
        // Manda o estado completo, nao so o que mudou: a resposta substitui a
        // anterior inteira.
        out.add({
          'id': campo.id,
          'tipo': campo.tipoRaw,
          'valorJson': _lancamentosTanques(campo),
        });
      } else if (campo.tipo == ChamadoCampoTipo.funcionario) {
        if (!_editsFuncionario.containsKey(campo.id)) continue;
        final escolhido = _editsFuncionario[campo.id];
        // Vai so o id: o nome quem grava e o Desktop, a partir do cadastro.
        // Lista vazia limpa o campo.
        out.add({
          'id': campo.id,
          'tipo': campo.tipoRaw,
          'valorJson': [
            if (escolhido != null) {'id': escolhido.id},
          ],
        });
      } else {
        if (!_editsTexto.containsKey(campo.id)) continue;
        out.add({
          'id': campo.id,
          'tipo': campo.tipoRaw,
          'valorTexto': _editsTexto[campo.id],
        });
      }
    }
    return out;
  }
}
