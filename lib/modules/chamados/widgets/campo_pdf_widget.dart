import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:posto360/modules/chamados/domain/models/chamado_campo_model.dart';
import 'package:posto360/modules/core/domain/ui/posto_app_ui_configurations.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

/// Abre um PDF do chamado dentro do app: pela URL (ja salvo) ou pelo arquivo
/// no aparelho (escolhido e ainda nao salvo).
void abrirPdfDoChamado({required String nome, String? url, String? path}) {
  Get.to(
    () => _PdfViewerPage(nome: nome, url: url, path: path),
    fullscreenDialog: true,
  );
}

/// Campo `pdf` na tela de detalhe: lista os PDFs salvos; tocar abre.
class CampoPdfWidget extends StatelessWidget {
  final ChamadoCampoModel campo;

  const CampoPdfWidget({super.key, required this.campo});

  @override
  Widget build(BuildContext context) {
    if (campo.arquivos.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.description_outlined,
              size: 20,
              color: PostoAppUiConfigurations.darkGreyColor,
            ),
            const SizedBox(width: 8),
            Text(
              'Nenhum PDF anexado',
              style: TextStyle(
                fontSize: 13,
                color: PostoAppUiConfigurations.darkGreyColor,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (final arquivo in campo.arquivos)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: PdfLinhaWidget(
              nome: arquivo.nome,
              onAbrir:
                  () => abrirPdfDoChamado(nome: arquivo.nome, url: arquivo.url),
            ),
          ),
      ],
    );
  }
}

/// Uma linha de PDF: icone, nome (toque abre), detalhe opcional e uma acao
/// opcional a direita. Usada na leitura e na edicao.
class PdfLinhaWidget extends StatelessWidget {
  final String nome;
  final VoidCallback onAbrir;
  final String? detalhe;
  final bool riscado;
  final Widget? selo;
  final Widget? acao;

  const PdfLinhaWidget({
    super.key,
    required this.nome,
    required this.onAbrir,
    this.detalhe,
    this.riscado = false,
    this.selo,
    this.acao,
  });

  @override
  Widget build(BuildContext context) {
    final cor =
        riscado
            ? PostoAppUiConfigurations.darkGreyColor
            : PostoAppUiConfigurations.textDarkColor;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onAbrir,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color:
                  riscado ? const Color(0xFFB91C1C) : const Color(0xFFE5E7EB),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.picture_as_pdf_outlined,
                size: 22,
                color:
                    riscado
                        ? PostoAppUiConfigurations.darkGreyColor
                        : const Color(0xFFB91C1C),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: cor,
                        decoration: riscado ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (detalhe != null || selo != null) ...[
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          if (selo != null) ...[
                            selo!,
                            const SizedBox(width: 6),
                          ],
                          if (detalhe != null)
                            Flexible(
                              child: Text(
                                detalhe!,
                                style: TextStyle(
                                  fontSize: 11,
                                  color:
                                      riscado
                                          ? const Color(0xFFB91C1C)
                                          : PostoAppUiConfigurations
                                              .darkGreyColor,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              acao ??
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(
                      Icons.open_in_new_rounded,
                      size: 18,
                      color: PostoAppUiConfigurations.blueMediumColor,
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PdfViewerPage extends StatelessWidget {
  final String nome;
  final String? url;
  final String? path;

  const _PdfViewerPage({required this.nome, this.url, this.path});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          nome,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body:
          path != null
              ? SfPdfViewer.file(
                File(path!),
                onDocumentLoadFailed: (d) => _falhou(context, d),
              )
              : SfPdfViewer.network(
                url ?? '',
                onDocumentLoadFailed: (d) => _falhou(context, d),
              ),
    );
  }

  /// Navigator.pop e nao Get.back: o Get.back tenta fechar snackbar antes de
  /// navegar (ver editar_photo_widget.dart).
  void _falhou(BuildContext context, PdfDocumentLoadFailedDetails details) {
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).maybePop();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Não foi possível abrir o PDF. ${details.description}'),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
      ),
    );
  }
}
