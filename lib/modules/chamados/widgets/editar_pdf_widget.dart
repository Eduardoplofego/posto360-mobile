import 'dart:developer';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:posto360/modules/chamados/domain/models/chamado_campo_model.dart';
import 'package:posto360/modules/chamados/domain/models/upload_pdf_dto.dart';
import 'package:posto360/modules/chamados/widgets/campo_pdf_widget.dart';
import 'package:posto360/modules/core/domain/ui/posto_app_ui_configurations.dart';

/// Igual ao bucket `chamados-arquivos` e ao Desktop (TAMANHO_MAXIMO_PDF).
const tamanhoMaximoPdf = 20 * 1024 * 1024;

/// Campo `pdf` na edicao. Segue o padrao do campo de foto: PDF salvo e marcado
/// para remover (com desfazer), PDF novo fica so no aparelho ate salvar.
class EditarPdfWidget extends StatefulWidget {
  final ChamadoCampoModel campo;
  final List<UploadPdfDto> novos;
  final bool Function(String url) isMarcadoParaRemocao;
  final void Function(String url) onToggleRemocao;
  final void Function(List<UploadPdfDto> pdfs) onAdicionar;
  final void Function(int index) onRemoverNovo;

  const EditarPdfWidget({
    super.key,
    required this.campo,
    required this.novos,
    required this.isMarcadoParaRemocao,
    required this.onToggleRemocao,
    required this.onAdicionar,
    required this.onRemoverNovo,
  });

  @override
  State<EditarPdfWidget> createState() => _EditarPdfWidgetState();
}

class _EditarPdfWidgetState extends State<EditarPdfWidget> {
  bool _ocupado = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final arquivo in widget.campo.arquivos)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _linhaSalvo(arquivo.url, arquivo.nome),
          ),
        for (var i = 0; i < widget.novos.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _linhaNovo(widget.novos[i], i),
          ),
        OutlinedButton.icon(
          onPressed: _ocupado ? null : _escolherPdfs,
          icon: const Icon(Icons.attach_file_rounded, size: 18),
          label: const Text('Anexar PDF'),
          style: OutlinedButton.styleFrom(
            foregroundColor: PostoAppUiConfigurations.blueMediumColor,
            backgroundColor: Colors.white,
            side: BorderSide(
              color: PostoAppUiConfigurations.blueMediumColor.withValues(
                alpha: 0.4,
              ),
              width: 1.5,
            ),
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _linhaSalvo(String url, String nome) {
    final marcado = widget.isMarcadoParaRemocao(url);
    return PdfLinhaWidget(
      nome: nome,
      riscado: marcado,
      detalhe: marcado ? 'Será removido ao salvar' : null,
      onAbrir: () => abrirPdfDoChamado(nome: nome, url: url),
      acao: IconButton(
        onPressed: () => widget.onToggleRemocao(url),
        tooltip: marcado ? 'Desfazer' : 'Remover',
        icon: Icon(
          marcado ? Icons.undo_rounded : Icons.delete_outline_rounded,
          size: 20,
          color:
              marcado
                  ? PostoAppUiConfigurations.blueMediumColor
                  : const Color(0xFFB91C1C),
        ),
      ),
    );
  }

  Widget _linhaNovo(UploadPdfDto pdf, int index) {
    return PdfLinhaWidget(
      nome: pdf.nome,
      detalhe: _formatarTamanho(pdf.tamanho),
      selo: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        decoration: BoxDecoration(
          color: PostoAppUiConfigurations.blueMediumColor,
          borderRadius: BorderRadius.circular(100),
        ),
        child: const Text(
          'NOVO',
          style: TextStyle(
            color: Colors.white,
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
      ),
      onAbrir: () => abrirPdfDoChamado(nome: pdf.nome, path: pdf.path),
      acao: IconButton(
        onPressed: () => widget.onRemoverNovo(index),
        tooltip: 'Remover',
        icon: const Icon(
          Icons.close_rounded,
          size: 20,
          color: Color(0xFFB91C1C),
        ),
      ),
    );
  }

  /// Um toque por vez, como no campo de foto: um segundo picker aberto por
  /// cima do primeiro faz o sistema descartar o resultado.
  Future<void> _escolherPdfs() async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    try {
      final FilePickerResult? result;
      try {
        result = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: const ['pdf'],
          allowMultiple: true,
        );
      } on PlatformException catch (e, s) {
        log('Erro ao abrir seletor de PDF', error: e, stackTrace: s);
        _avisar('Não foi possível abrir os arquivos do aparelho.');
        return;
      }
      if (result == null || !mounted) return;

      final validos = <UploadPdfDto>[];
      final recusados = <String>[];
      for (final f in result.files) {
        final path = f.path;
        if (path == null || !f.name.toLowerCase().endsWith('.pdf')) {
          recusados.add('"${f.name}" não é um PDF.');
        } else if (f.size > tamanhoMaximoPdf) {
          recusados.add('"${f.name}" tem mais de 20 MB.');
        } else if (f.size == 0) {
          recusados.add('"${f.name}" está vazio.');
        } else if (_jaEscolhido(f.name, f.size)) {
          continue;
        } else {
          validos.add(UploadPdfDto(path: path, nome: f.name, tamanho: f.size));
        }
      }

      if (validos.isNotEmpty) widget.onAdicionar(validos);
      if (recusados.isNotEmpty) _avisar(recusados.join('\n'));
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  bool _jaEscolhido(String nome, int tamanho) =>
      widget.novos.any((p) => p.nome == nome && p.tamanho == tamanho);

  String _formatarTamanho(int bytes) {
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).ceil()} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1).replaceAll('.', ',')} MB';
  }

  void _avisar(String mensagem) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
      ),
    );
  }
}
