import 'package:flutter_test/flutter_test.dart';
import 'package:posto360/modules/chamados/chamado_editar_controller.dart';
import 'package:posto360/modules/chamados/domain/models/chamado_campo_model.dart';
import 'package:posto360/modules/chamados/domain/models/chamado_funcionario_model.dart';

import 'funcionario_apoio.dart';

Future<(ChamadoEditarController, ServiceFalso)> _montar(
  List<Map<String, dynamic>> campos,
) async {
  final service = ServiceFalso(campos);
  final controller = ChamadoEditarController(
    chamadoId: 1,
    chamadoArg: null,
    chamadosService: service,
  );
  await controller.onReady();
  return (controller, service);
}

ChamadoFuncionarioModel _daLista(ChamadoCampoModel campo, String id) =>
    campo.funcionarios.firstWhere((f) => f.id == id);

void main() {
  group('modelo', () {
    test('lê a lista da filial e o colaborador salvo, com o cargo', () async {
      final (controller, _) = await _montar([
        campoFuncionario(salvo: {'id': 'u-joao', 'nome': 'João Pereira'}),
      ]);
      final campo = controller.campos.single;

      expect(campo.tipo, ChamadoCampoTipo.funcionario);
      expect(campo.funcionarios.map((f) => f.nome), [
        'Ana Souza',
        'João Pereira',
        'Zeca Lima',
      ]);
      expect(campo.funcionarios.first.tipo, 'GERENTE');
      expect(campo.funcionarios.last.tipo, isNull);

      // O salvo vem so com id e nome; o cargo sai da lista da filial.
      expect(campo.funcionario?.id, 'u-joao');
      expect(campo.funcionario?.nome, 'João Pereira');
      expect(campo.funcionario?.tipo, 'FRENTISTA');
      expect(campo.hasResposta, isTrue);

      // O que vem em valorJson nao pode virar foto.
      expect(campo.fotos, isEmpty);
      expect(campo.arquivos, isEmpty);
    });

    test('campo vazio não tem resposta', () async {
      final (controller, _) = await _montar([campoFuncionario()]);
      final campo = controller.campos.single;
      expect(campo.funcionario, isNull);
      expect(campo.hasResposta, isFalse);
    });

    test('quem saiu da lista continua no campo, com o nome salvo', () async {
      final (controller, _) = await _montar([
        campoFuncionario(salvo: {'id': 'u-saiu', 'nome': 'Carlos Antigo'}),
      ]);
      final campo = controller.campos.single;

      expect(campo.funcionario?.id, 'u-saiu');
      expect(campo.funcionario?.nome, 'Carlos Antigo');
      expect(campo.funcionario?.tipo, isNull);
      expect(campo.funcionarios.any((f) => f.id == 'u-saiu'), isFalse);
      expect(campo.hasResposta, isTrue);
      expect(controller.campoPendente(campo), isFalse);
    });

    test('ignora itens sem id e fica só com o primeiro válido', () async {
      final campo = ChamadoCampoModel.fromMap({
        'id': 20,
        'tipo': 'funcionario',
        'descricao': 'Responsável',
        'obrigatorio': false,
        'ordem': 1,
        'valorTexto': null,
        'valorJson': [
          {'id': '', 'nome': 'Sem id'},
          'solto',
          {'id': 'u-zeca', 'nome': 'Zeca Lima'},
          {'id': 'u-ana', 'nome': 'Ana Souza'},
        ],
        'funcionarios': [
          ...ativosDaFilial,
          {'nome': 'Sem id na lista', 'tipo': 'FRENTISTA'},
          'solto',
        ],
      });

      expect(campo.funcionario?.id, 'u-zeca');
      expect(campo.funcionarios, hasLength(3));
    });

    test('sem a chave funcionarios (resposta antiga) não quebra', () async {
      final campo = ChamadoCampoModel.fromMap({
        'id': 20,
        'tipo': 'funcionario',
        'descricao': 'Responsável',
        'obrigatorio': false,
        'ordem': 1,
        'valorTexto': null,
        'valorJson': null,
      });

      expect(campo.funcionarios, isEmpty);
      expect(campo.funcionario, isNull);
    });

    test('nome vazio ganha um texto para mostrar', () {
      final semNome = ChamadoFuncionarioModel.fromMap({'id': 'u-x'});
      expect(semNome.nome, isEmpty);
      expect(semNome.nomeExibicao, 'Colaborador sem nome');

      final comNome = ChamadoFuncionarioModel.fromMap({
        'id': 'u-x',
        'nome': '  Maria  ',
        'tipo': '  ',
      });
      expect(comNome.nome, 'Maria');
      expect(comNome.nomeExibicao, 'Maria');
      expect(comNome.tipo, isNull);
    });
  });

  group('obrigatório', () {
    test('fica pendente até escolher alguém e bloqueia o salvar', () async {
      final (controller, service) = await _montar([campoFuncionario()]);
      final campo = controller.campos.single;
      expect(controller.campoPendente(campo), isTrue);

      final r = await controller.salvar();
      expect(r.ok, isFalse);
      expect(r.error, 'Preencha os campos obrigatórios: Responsável');
      expect(service.payloads, isEmpty);

      controller.setFuncionario(campo, _daLista(campo, 'u-ana'));
      expect(controller.campoPendente(campo), isFalse);
      expect(controller.funcionarioAtual(campo)?.id, 'u-ana');
    });

    test('limpar quem estava salvo deixa pendente e não salva', () async {
      final (controller, service) = await _montar([
        campoFuncionario(salvo: {'id': 'u-ana', 'nome': 'Ana Souza'}),
      ]);
      final campo = controller.campos.single;
      expect(controller.campoPendente(campo), isFalse);

      controller.setFuncionario(campo, null);
      expect(controller.funcionarioAtual(campo), isNull);
      expect(controller.campoPendente(campo), isTrue);

      final r = await controller.salvar();
      expect(r.ok, isFalse);
      expect(service.payloads, isEmpty);
    });

    test('opcional vazio não fica pendente', () async {
      final (controller, _) = await _montar([
        campoFuncionario(obrigatorio: false),
      ]);
      expect(controller.campoPendente(controller.campos.single), isFalse);
    });
  });

  group('salvar', () {
    test('manda só o id do escolhido em valorJson', () async {
      final (controller, service) = await _montar([campoFuncionario()]);
      final campo = controller.campos.single;
      controller.setFuncionario(campo, _daLista(campo, 'u-joao'));

      final r = await controller.salvar();
      expect(r.ok, isTrue);
      expect(service.payloads.single, [
        {
          'id': 20,
          'tipo': 'funcionario',
          'valorJson': [
            {'id': 'u-joao'},
          ],
        },
      ]);
    });

    test('trocar o colaborador manda o novo', () async {
      final (controller, service) = await _montar([
        campoFuncionario(salvo: {'id': 'u-ana', 'nome': 'Ana Souza'}),
      ]);
      final campo = controller.campos.single;
      controller.setFuncionario(campo, _daLista(campo, 'u-zeca'));

      expect((await controller.salvar()).ok, isTrue);
      expect(service.payloads.single.single['valorJson'], [
        {'id': 'u-zeca'},
      ]);
    });

    test('limpar um campo opcional manda a lista vazia', () async {
      final (controller, service) = await _montar([
        campoFuncionario(
          salvo: {'id': 'u-ana', 'nome': 'Ana Souza'},
          obrigatorio: false,
        ),
      ]);
      final campo = controller.campos.single;
      controller.setFuncionario(campo, null);
      expect(controller.temAlteracoes(), isTrue);

      expect((await controller.salvar()).ok, isTrue);
      expect(service.payloads.single, [
        {'id': 20, 'tipo': 'funcionario', 'valorJson': <dynamic>[]},
      ]);
    });

    test('sem mexer no campo, ele não vai no payload', () async {
      final (controller, service) = await _montar([
        campoFuncionario(salvo: {'id': 'u-ana', 'nome': 'Ana Souza'}),
      ]);
      expect(controller.temAlteracoes(), isFalse);

      expect((await controller.salvar()).ok, isTrue);
      expect(service.payloads, isEmpty);
    });

    test('voltar para quem já estava salvo não é alteração', () async {
      final (controller, service) = await _montar([
        campoFuncionario(salvo: {'id': 'u-ana', 'nome': 'Ana Souza'}),
      ]);
      final campo = controller.campos.single;

      controller.setFuncionario(campo, _daLista(campo, 'u-zeca'));
      expect(controller.temAlteracoes(), isTrue);
      controller.setFuncionario(campo, _daLista(campo, 'u-ana'));
      expect(controller.temAlteracoes(), isFalse);
      expect(controller.funcionarioAtual(campo)?.id, 'u-ana');

      expect((await controller.salvar()).ok, isTrue);
      expect(service.payloads, isEmpty);
    });

    test('limpar um campo que já estava vazio não é alteração', () async {
      final (controller, service) = await _montar([
        campoFuncionario(obrigatorio: false),
      ]);
      final campo = controller.campos.single;

      controller.setFuncionario(campo, _daLista(campo, 'u-ana'));
      controller.setFuncionario(campo, null);
      expect(controller.temAlteracoes(), isFalse);

      expect((await controller.salvar()).ok, isTrue);
      expect(service.payloads, isEmpty);
    });

    test('depois de salvar, vale o que a API devolveu', () async {
      final (controller, service) = await _montar([campoFuncionario()]);
      final campo = controller.campos.single;
      controller.setFuncionario(campo, _daLista(campo, 'u-joao'));

      // A API passa a devolver o campo ja gravado.
      service.campos = [
        campoFuncionario(salvo: {'id': 'u-joao', 'nome': 'João Pereira'}),
      ];
      expect((await controller.salvar()).ok, isTrue);

      final recarregado = controller.campos.single;
      expect(recarregado.funcionario?.id, 'u-joao');
      expect(controller.funcionarioAtual(recarregado)?.tipo, 'FRENTISTA');
      expect(controller.temAlteracoes(), isFalse);
    });

    test('erro da API volta para a tela e a escolha não se perde', () async {
      final (controller, service) = await _montar([campoFuncionario()]);
      final campo = controller.campos.single;
      controller.setFuncionario(campo, _daLista(campo, 'u-joao'));
      service.erroAoAtualizar =
          'O funcionário escolhido não está entre os colaboradores ativos '
          'da filial do chamado.';

      final r = await controller.salvar();
      expect(r.ok, isFalse);
      expect(r.error, service.erroAoAtualizar);
      expect(controller.isSaving, isFalse);
      expect(controller.funcionarioAtual(campo)?.id, 'u-joao');
      expect(controller.temAlteracoes(), isTrue);
    });

    test('vai junto com os outros campos do chamado', () async {
      final (controller, service) = await _montar([
        {
          'id': 10,
          'tipo': 'text',
          'descricao': 'Observação',
          'obrigatorio': false,
          'ordem': 1,
          'valorTexto': null,
          'valorJson': null,
        },
        campoFuncionario(),
      ]);
      final campo = controller.campos.last;
      controller.setValorTexto(10, 'Trocar a lâmpada');
      controller.setFuncionario(campo, _daLista(campo, 'u-ana'));

      expect((await controller.salvar()).ok, isTrue);
      expect(service.payloads.single, [
        {'id': 10, 'tipo': 'text', 'valorTexto': 'Trocar a lâmpada'},
        {
          'id': 20,
          'tipo': 'funcionario',
          'valorJson': [
            {'id': 'u-ana'},
          ],
        },
      ]);
    });
  });
}
