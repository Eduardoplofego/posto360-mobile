import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:posto360/modules/chamados/chamado_editar_controller.dart';
import 'package:posto360/modules/chamados/chamado_editar_page.dart';

import 'funcionario_apoio.dart';

/// Tela de onde a edicao e aberta, para o "salvar" ter para onde voltar.
class _Inicio extends StatelessWidget {
  const _Inicio();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TextButton(
          onPressed:
              () => Navigator.of(context).push(
                MaterialPageRoute<bool>(
                  builder: (_) => const ChamadoEditarPage(),
                ),
              ),
          child: const Text('abrir chamado'),
        ),
      ),
    );
  }
}

/// Abre a tela de edicao de verdade, com o controller de verdade e a API
/// trocada por um servico falso.
Future<ServiceFalso> _abrirTela(
  WidgetTester tester,
  Map<String, dynamic> campo,
) async {
  usarTelaDeCelular(tester);
  final service = ServiceFalso([campo]);
  Get.put(
    ChamadoEditarController(
      chamadoId: 1,
      chamadoArg: null,
      chamadosService: service,
    ),
  );
  await tester.pumpWidget(const MaterialApp(home: _Inicio()));
  await tester.tap(find.text('abrir chamado'));
  await tester.pumpAndSettle();
  return service;
}

void main() {
  tearDown(Get.reset);

  testWidgets('obrigatório: escolhe na tela, a pendência some e salva o id', (
    tester,
  ) async {
    final service = await _abrirTela(tester, campoFuncionario());

    expect(find.text('Responsável'), findsOneWidget);
    expect(find.text('OBRIGATÓRIO'), findsOneWidget);
    expect(find.text('1 campo obrigatório pendente'), findsOneWidget);
    expect(find.text('Escolha o funcionário'), findsOneWidget);
    expect(find.textContaining('não suportado'), findsNothing);

    // Sem escolher ninguem, o salvar e barrado.
    await tester.tap(find.text('Salvar respostas'));
    await tester.pump();
    expect(
      find.text('Preencha os campos obrigatórios: Responsável'),
      findsOneWidget,
    );
    expect(service.payloads, isEmpty);
    // O aviso fica 4 segundos por cima do botao de salvar: espera ele sair.
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(
      find.text('Preencha os campos obrigatórios: Responsável'),
      findsNothing,
    );

    await tester.tap(find.text('Escolha o funcionário'));
    await tester.pumpAndSettle();
    expect(find.text('Colaboradores da filial'), findsOneWidget);
    await tester.tap(find.text('João Pereira'));
    await tester.pumpAndSettle();

    // A tela reage a escolha: mostra o escolhido e tira a pendencia.
    expect(find.text('João Pereira'), findsOneWidget);
    expect(find.text('FRENTISTA'), findsOneWidget);
    expect(find.text('1 campo obrigatório pendente'), findsNothing);

    await tester.tap(find.text('Salvar respostas'));
    await tester.pumpAndSettle();

    expect(service.payloads.single, [
      {
        'id': 20,
        'tipo': 'funcionario',
        'valorJson': [
          {'id': 'u-joao'},
        ],
      },
    ]);
    // Voltou para a tela anterior, com o aviso de sucesso.
    expect(find.text('abrir chamado'), findsOneWidget);
    expect(find.text('Respostas salvas com sucesso.'), findsOneWidget);
  });

  testWidgets('opcional: limpar quem estava salvo manda a lista vazia', (
    tester,
  ) async {
    final service = await _abrirTela(
      tester,
      campoFuncionario(
        salvo: {'id': 'u-ana', 'nome': 'Ana Souza'},
        obrigatorio: false,
      ),
    );

    expect(find.text('Ana Souza'), findsOneWidget);
    expect(find.text('GERENTE'), findsOneWidget);

    await tester.tap(find.byTooltip('Limpar'));
    await tester.pumpAndSettle();
    expect(find.text('Ana Souza'), findsNothing);
    expect(find.text('Escolha o funcionário'), findsOneWidget);

    await tester.tap(find.text('Salvar respostas'));
    await tester.pumpAndSettle();

    expect(service.payloads.single, [
      {'id': 20, 'tipo': 'funcionario', 'valorJson': <dynamic>[]},
    ]);
    expect(find.text('Respostas salvas com sucesso.'), findsOneWidget);
  });

  testWidgets('sem mexer no campo, salvar não chama a API', (tester) async {
    final service = await _abrirTela(
      tester,
      campoFuncionario(salvo: {'id': 'u-ana', 'nome': 'Ana Souza'}),
    );

    await tester.tap(find.text('Salvar respostas'));
    await tester.pumpAndSettle();

    expect(service.payloads, isEmpty);
    expect(find.text('abrir chamado'), findsOneWidget);
  });
}
