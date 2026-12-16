import 'package:flutter/material.dart';
import 'package:posto360/modules/chamados/domain/models/chamado_campo_model.dart';
import 'package:posto360/modules/chamados/domain/models/chamado_funcionario_model.dart';
import 'package:posto360/modules/chamados/widgets/campo_funcionario_widget.dart';
import 'package:posto360/modules/core/domain/ui/posto_app_ui_configurations.dart';
import 'package:posto360/modules/core/domain/utils/status_text.dart';

/// Campo `funcionario` na edicao: mostra quem esta escolhido e abre a lista
/// dos colaboradores ativos da filial do chamado para escolher um.
class EditarFuncionarioWidget extends StatefulWidget {
  final ChamadoCampoModel campo;

  /// Quem esta escolhido agora: o que veio salvo ou o que o usuario trocou
  /// nesta sessao.
  final ChamadoFuncionarioModel? selecionado;

  /// Recebe o colaborador escolhido, ou null quando o usuario limpa o campo.
  final ValueChanged<ChamadoFuncionarioModel?> onChanged;

  const EditarFuncionarioWidget({
    super.key,
    required this.campo,
    required this.selecionado,
    required this.onChanged,
  });

  @override
  State<EditarFuncionarioWidget> createState() =>
      _EditarFuncionarioWidgetState();
}

class _EditarFuncionarioWidgetState extends State<EditarFuncionarioWidget> {
  List<ChamadoFuncionarioModel> get _funcionarios => widget.campo.funcionarios;

  @override
  Widget build(BuildContext context) {
    final selecionado = widget.selecionado;
    final temLista = _funcionarios.isNotEmpty;

    if (selecionado == null && !temLista) {
      return const _Aviso(label: 'Esta filial não tem colaboradores ativos');
    }

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: temLista ? _escolher : null,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: double.infinity,
          padding:
              selecionado == null
                  ? const EdgeInsets.symmetric(horizontal: 12, vertical: 12)
                  : const EdgeInsets.fromLTRB(12, 4, 0, 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: selecionado == null ? _vazio() : _escolhido(selecionado),
        ),
      ),
    );
  }

  Widget _vazio() {
    final placeholder = (widget.campo.placeholder ?? '').trim();
    return Row(
      children: [
        Icon(
          Icons.person_search_outlined,
          size: 18,
          color: PostoAppUiConfigurations.darkGreyColor,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            placeholder.isEmpty ? 'Escolha o funcionário' : placeholder,
            style: TextStyle(
              fontSize: 14,
              color: PostoAppUiConfigurations.darkGreyColor,
            ),
          ),
        ),
        Icon(
          Icons.expand_more_rounded,
          size: 20,
          color: PostoAppUiConfigurations.darkGreyColor,
        ),
      ],
    );
  }

  Widget _escolhido(ChamadoFuncionarioModel selecionado) {
    // Quem ja estava salvo e saiu da filial (ou foi desligado) nao vem mais na
    // lista, mas continua no campo ate o usuario trocar ou limpar.
    final foraDaLista = !_funcionarios.any((f) => f.id == selecionado.id);
    return Row(
      children: [
        Expanded(
          child: FuncionarioLinhaWidget(
            funcionario: selecionado,
            detalhe: foraDaLista ? 'Fora da lista de ativos' : selecionado.tipo,
          ),
        ),
        IconButton(
          onPressed: () => widget.onChanged(null),
          tooltip: 'Limpar',
          icon: Icon(
            Icons.close_rounded,
            size: 20,
            color: PostoAppUiConfigurations.darkGreyColor,
          ),
        ),
      ],
    );
  }

  Future<void> _escolher() async {
    final escolhido = await showModalBottomSheet<ChamadoFuncionarioModel>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder:
          (sheetContext) => _ListaFuncionariosSheet(
            funcionarios: _funcionarios,
            selecionadoId: widget.selecionado?.id,
          ),
    );
    if (escolhido != null && mounted) widget.onChanged(escolhido);
  }
}

class _ListaFuncionariosSheet extends StatefulWidget {
  final List<ChamadoFuncionarioModel> funcionarios;
  final String? selecionadoId;

  const _ListaFuncionariosSheet({
    required this.funcionarios,
    required this.selecionadoId,
  });

  @override
  State<_ListaFuncionariosSheet> createState() =>
      _ListaFuncionariosSheetState();
}

class _ListaFuncionariosSheetState extends State<_ListaFuncionariosSheet> {
  String _busca = '';

  /// Nome e cargo em minusculas e sem acento, na mesma ordem da lista, para a
  /// busca achar "joao" em "João" e tambem filtrar pelo cargo.
  late final List<String> _chaves = [
    for (final f in widget.funcionarios)
      StatusText.normalize('${f.nome} ${f.tipo ?? ''}'),
  ];

  List<ChamadoFuncionarioModel> get _filtrados {
    final busca = StatusText.normalize(_busca);
    if (busca.isEmpty) return widget.funcionarios;
    return [
      for (var i = 0; i < widget.funcionarios.length; i++)
        if (_chaves[i].contains(busca)) widget.funcionarios[i],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final filtrados = _filtrados;
    return Padding(
      // Sobe a lista junto com o teclado quando a busca ganha foco.
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.8),
        // Material e nao Container com cor: o efeito de toque das linhas e
        // desenhado no Material mais proximo e sumiria atras de um Container.
        child: Material(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Colaboradores da filial',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: PostoAppUiConfigurations.textDarkColor,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  onChanged: (v) => setState(() => _busca = v),
                  textInputAction: TextInputAction.search,
                  autocorrect: false,
                  style: TextStyle(
                    fontSize: 14,
                    color: PostoAppUiConfigurations.textDarkColor,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Buscar por nome ou cargo',
                    isDense: true,
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: PostoAppUiConfigurations.darkGreyColor,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: PostoAppUiConfigurations.blueMediumColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Flexible(
                  child:
                      filtrados.isEmpty
                          ? Padding(
                            padding: EdgeInsets.fromLTRB(
                              0,
                              24,
                              0,
                              24 + media.viewPadding.bottom,
                            ),
                            child: Text(
                              'Nenhum colaborador encontrado',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: PostoAppUiConfigurations.darkGreyColor,
                              ),
                            ),
                          )
                          : ListView.builder(
                            shrinkWrap: true,
                            padding: EdgeInsets.only(
                              bottom: 12 + media.viewPadding.bottom,
                            ),
                            itemCount: filtrados.length,
                            itemBuilder:
                                (context, index) => _linha(filtrados[index]),
                          ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _linha(ChamadoFuncionarioModel funcionario) {
    final selecionado = funcionario.id == widget.selecionadoId;
    return InkWell(
      // Navigator.pop e nao Get.back: o Get.back tenta fechar snackbar antes
      // de navegar e quebra o toque (ver editar_photo_widget.dart).
      onTap: () => Navigator.of(context).pop(funcionario),
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: FuncionarioLinhaWidget(
                funcionario: funcionario,
                detalhe: funcionario.tipo,
              ),
            ),
            if (selecionado) ...[
              const SizedBox(width: 8),
              Icon(
                Icons.check_rounded,
                size: 20,
                color: PostoAppUiConfigurations.blueMediumColor,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Aviso extends StatelessWidget {
  final String label;

  const _Aviso({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 14,
            color: PostoAppUiConfigurations.darkGreyColor,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontStyle: FontStyle.italic,
                color: PostoAppUiConfigurations.darkGreyColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
