import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:posto360/modules/chamados/domain/models/chamado_campo_model.dart';
import 'package:posto360/modules/chamados/domain/models/chamado_funcionario_model.dart';
import 'package:posto360/modules/chamados/widgets/campo_funcionario_widget.dart';
import 'package:posto360/modules/chamados/widgets/editar_funcionario_widget.dart';

import 'funcionario_apoio.dart';

const _ana = ChamadoFuncionarioModel(
  id: 'u-ana',
  nome: 'Ana Souza',
  tipo: 'GERENTE',
);

ChamadoCampoModel _campo({
  List<Map<String, dynamic>> ativos = ativosDaFilial,
  String? placeholder,
  Map<String, dynamic>? salvo,
}) => ChamadoCampoModel.fromMap(
  campoFuncionario(
    salvo: salvo,
    obrigatorio: false,
    placeholder: placeholder,
    ativos: ativos,
  ),
);

/// Monta o campo numa tela e devolve a lista do que ele avisou em `onChanged`.
/// A tela guarda a escolha, como o controller faz no app.
Future<List<ChamadoFuncionarioModel?>> _montar(
  WidgetTester tester, {
  ChamadoCampoModel? campo,
  ChamadoFuncionarioModel? inicial,
}) async {
  usarTelaDeCelular(tester);
  final avisos = <ChamadoFuncionarioModel?>[];
  var selecionado = inicial;
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder:
              (context, setState) => EditarFuncionarioWidget(
                campo: campo ?? _campo(),
                selecionado: selecionado,
                onChanged: (f) {
                  avisos.add(f);
                  setState(() => selecionado = f);
                },
              ),
        ),
      ),
    ),
  );
  return avisos;
}

const _tituloLista = 'Colaboradores da filial';

void main() {
  testWidgets('vazio convida a escolher e abre a lista da filial', (
    tester,
  ) async {
    await _montar(tester);
    expect(find.text('Escolha o funcionário'), findsOneWidget);
    expect(find.text(_tituloLista), findsNothing);

    await tester.tap(find.text('Escolha o funcionário'));
    await tester.pumpAndSettle();

    expect(find.text(_tituloLista), findsOneWidget);
    expect(find.text('Ana Souza'), findsOneWidget);
    expect(find.text('João Pereira'), findsOneWidget);
    expect(find.text('Zeca Lima'), findsOneWidget);
    expect(find.text('GERENTE'), findsOneWidget);
    expect(find.text('FRENTISTA'), findsOneWidget);
  });

  testWidgets('escolher fecha a lista e avisa quem foi escolhido', (
    tester,
  ) async {
    final avisos = await _montar(tester);
    await tester.tap(find.text('Escolha o funcionário'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('João Pereira'));
    await tester.pumpAndSettle();

    expect(avisos.single?.id, 'u-joao');
    expect(find.text(_tituloLista), findsNothing);
    // O campo passa a mostrar o escolhido, com o cargo.
    expect(find.text('João Pereira'), findsOneWidget);
    expect(find.text('FRENTISTA'), findsOneWidget);
    expect(find.text('Escolha o funcionário'), findsNothing);
  });

  testWidgets('a busca ignora acento e maiúsculas e acha pelo cargo', (
    tester,
  ) async {
    await _montar(tester);
    await tester.tap(find.text('Escolha o funcionário'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'JOAO');
    await tester.pump();
    expect(find.text('João Pereira'), findsOneWidget);
    expect(find.text('Ana Souza'), findsNothing);
    expect(find.text('Zeca Lima'), findsNothing);

    await tester.enterText(find.byType(TextField), 'gerente');
    await tester.pump();
    expect(find.text('Ana Souza'), findsOneWidget);
    expect(find.text('João Pereira'), findsNothing);

    await tester.enterText(find.byType(TextField), 'ninguem');
    await tester.pump();
    expect(find.text('Nenhum colaborador encontrado'), findsOneWidget);
    expect(find.byType(FuncionarioLinhaWidget), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    expect(find.byType(FuncionarioLinhaWidget), findsNWidgets(3));
  });

  testWidgets('escolhe pelo resultado da busca', (tester) async {
    final avisos = await _montar(tester);
    await tester.tap(find.text('Escolha o funcionário'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'zeca');
    await tester.pump();
    await tester.tap(find.text('Zeca Lima'));
    await tester.pumpAndSettle();

    expect(avisos.single?.id, 'u-zeca');
    expect(find.text(_tituloLista), findsNothing);
  });

  testWidgets('a lista marca quem já está escolhido', (tester) async {
    await _montar(tester, inicial: _ana);
    expect(find.text('Ana Souza'), findsOneWidget);
    expect(find.text('GERENTE'), findsOneWidget);

    await tester.tap(find.text('Ana Souza'));
    await tester.pumpAndSettle();

    expect(find.text(_tituloLista), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
  });

  testWidgets('limpar avisa null e o campo volta a convidar', (tester) async {
    final avisos = await _montar(tester, inicial: _ana);

    await tester.tap(find.byTooltip('Limpar'));
    await tester.pumpAndSettle();

    expect(avisos, [null]);
    expect(find.text('Escolha o funcionário'), findsOneWidget);
    expect(find.text(_tituloLista), findsNothing);
  });

  testWidgets('fechar a lista sem escolher não muda nada', (tester) async {
    final avisos = await _montar(tester, inicial: _ana);
    await tester.tap(find.text('Ana Souza'));
    await tester.pumpAndSettle();

    // Toque fora da lista, na area escura.
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    expect(find.text(_tituloLista), findsNothing);
    expect(avisos, isEmpty);
    expect(find.text('Ana Souza'), findsOneWidget);
  });

  testWidgets('quem saiu da lista aparece como fora da lista de ativos', (
    tester,
  ) async {
    final campo = _campo(salvo: {'id': 'u-saiu', 'nome': 'Carlos Antigo'});
    await _montar(tester, campo: campo, inicial: campo.funcionario);

    expect(find.text('Carlos Antigo'), findsOneWidget);
    expect(find.text('Fora da lista de ativos'), findsOneWidget);

    // Na lista so entram os ativos; ele nao pode ser escolhido de novo.
    await tester.tap(find.text('Carlos Antigo'));
    await tester.pumpAndSettle();
    expect(find.text(_tituloLista), findsOneWidget);
    expect(find.text('Carlos Antigo'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsNothing);
  });

  testWidgets('filial sem colaboradores mostra o aviso e não abre lista', (
    tester,
  ) async {
    await _montar(tester, campo: _campo(ativos: const []));
    expect(
      find.text('Esta filial não tem colaboradores ativos'),
      findsOneWidget,
    );
    expect(find.text('Escolha o funcionário'), findsNothing);

    await tester.tap(find.text('Esta filial não tem colaboradores ativos'));
    await tester.pumpAndSettle();
    expect(find.text(_tituloLista), findsNothing);
  });

  testWidgets('usa o placeholder do template quando existe', (tester) async {
    await _montar(tester, campo: _campo(placeholder: 'Quem atendeu?'));
    expect(find.text('Quem atendeu?'), findsOneWidget);
    expect(find.text('Escolha o funcionário'), findsNothing);
  });

  testWidgets('leitura mostra o escolhido ou que não há ninguém', (
    tester,
  ) async {
    Future<void> mostrar(ChamadoCampoModel campo) => tester.pumpWidget(
      MaterialApp(home: Scaffold(body: CampoFuncionarioWidget(campo: campo))),
    );

    await mostrar(_campo());
    expect(find.text('Nenhum funcionário escolhido'), findsOneWidget);

    await mostrar(_campo(salvo: {'id': 'u-joao', 'nome': 'João Pereira'}));
    expect(find.text('João Pereira'), findsOneWidget);
    expect(find.text('FRENTISTA'), findsOneWidget);
    expect(find.text('J'), findsOneWidget);

    // Quem saiu da lista: so o nome que ficou salvo, sem cargo.
    await mostrar(_campo(salvo: {'id': 'u-saiu', 'nome': 'Carlos Antigo'}));
    expect(find.text('Carlos Antigo'), findsOneWidget);
    expect(find.text('Fora da lista de ativos'), findsNothing);
  });
}
