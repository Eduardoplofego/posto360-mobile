import 'package:flutter/material.dart';
import 'package:posto360/modules/chamados/domain/models/chamado_campo_model.dart';
import 'package:posto360/modules/chamados/domain/models/chamado_funcionario_model.dart';
import 'package:posto360/modules/core/domain/ui/posto_app_ui_configurations.dart';

/// Campo `funcionario` na tela de detalhe: mostra o colaborador escolhido.
class CampoFuncionarioWidget extends StatelessWidget {
  final ChamadoCampoModel campo;

  const CampoFuncionarioWidget({super.key, required this.campo});

  @override
  Widget build(BuildContext context) {
    final funcionario = campo.funcionario;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child:
          funcionario == null
              ? Text(
                'Nenhum funcionário escolhido',
                style: TextStyle(
                  fontSize: 14,
                  color: PostoAppUiConfigurations.darkGreyColor,
                ),
              )
              : FuncionarioLinhaWidget(
                funcionario: funcionario,
                detalhe: funcionario.tipo,
              ),
    );
  }
}

/// Uma linha de colaborador: inicial do nome, nome e, embaixo, um detalhe (em
/// geral o cargo). Usada na leitura, na edicao e na lista de escolha.
class FuncionarioLinhaWidget extends StatelessWidget {
  final ChamadoFuncionarioModel funcionario;
  final String? detalhe;

  const FuncionarioLinhaWidget({
    super.key,
    required this.funcionario,
    this.detalhe,
  });

  @override
  Widget build(BuildContext context) {
    final nome = funcionario.nomeExibicao;
    return Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: PostoAppUiConfigurations.lightPurpleColor,
          child: Text(
            nome.characters.first.toUpperCase(),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: PostoAppUiConfigurations.blueMediumColor,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                nome,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: PostoAppUiConfigurations.textDarkColor,
                ),
              ),
              if (detalhe != null) ...[
                const SizedBox(height: 2),
                Text(
                  detalhe!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: PostoAppUiConfigurations.darkGreyColor,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
