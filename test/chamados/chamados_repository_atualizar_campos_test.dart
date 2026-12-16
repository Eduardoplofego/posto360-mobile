import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:posto360/modules/chamados/infra/repositories/chamados_repository_impl.dart';
import 'package:posto360/modules/core/domain/rest_client/posto_rest_client.dart';

/// Cliente HTTP que nao sai para a rede: devolve a resposta combinada e guarda
/// o que o repositorio mandou.
class _ClienteFalso extends PostoRestClient {
  final int status;
  final String statusText;
  final dynamic corpoDaResposta;

  String? urlChamada;
  dynamic corpoEnviado;

  _ClienteFalso({
    required this.status,
    required this.statusText,
    this.corpoDaResposta,
  });

  @override
  Future<Response<T>> post<T>(
    String? url,
    dynamic body, {
    String? contentType,
    Map<String, String>? headers,
    Map<String, dynamic>? query,
    Decoder<T>? decoder,
    Progress? uploadProgress,
  }) async {
    urlChamada = url;
    corpoEnviado = body;
    return Response<T>(
      statusCode: status,
      statusText: statusText,
      body: corpoDaResposta as T?,
    );
  }
}

const _campos = [
  {
    'id': 20,
    'tipo': 'funcionario',
    'valorJson': [
      {'id': 'u-joao'},
    ],
  },
];

void main() {
  test('manda o chamado e os campos como recebeu', () async {
    final cliente = _ClienteFalso(
      status: 200,
      statusText: 'OK',
      corpoDaResposta: {'message': 'Campos atualizados com sucesso!'},
    );
    final repo = ChamadosRepositoryImpl(postoRestClient: cliente);

    final r = await repo.atualizarCampos(chamadoId: 7, campos: _campos);

    expect(r.success, isTrue);
    expect(
      cliente.urlChamada,
      endsWith('/api/mobile/chamados/atualizar-campos'),
    );
    expect(cliente.corpoEnviado, {'chamadoId': 7, 'campos': _campos});
  });

  test('recusa do Desktop: mostra a explicação que veio em message', () async {
    const explicacao =
        'O funcionário escolhido não está entre os colaboradores ativos da '
        'filial do chamado.';
    final repo = ChamadosRepositoryImpl(
      postoRestClient: _ClienteFalso(
        status: 400,
        statusText: 'Bad Request',
        corpoDaResposta: {'message': explicacao},
      ),
    );

    final r = await repo.atualizarCampos(chamadoId: 7, campos: _campos);

    expect(r.success, isFalse);
    expect(r.message, explicacao);
  });

  test('erro 500 com message também mostra a message', () async {
    final repo = ChamadosRepositoryImpl(
      postoRestClient: _ClienteFalso(
        status: 500,
        statusText: 'Internal Server Error',
        corpoDaResposta: {
          'message':
              'Algo deu errado ao tentar atualizar campos. Tente novamente.',
        },
      ),
    );

    final r = await repo.atualizarCampos(chamadoId: 7, campos: _campos);

    expect(r.success, isFalse);
    expect(
      r.message,
      'Algo deu errado ao tentar atualizar campos. Tente novamente.',
    );
  });

  test('erro sem message cai no texto genérico', () async {
    for (final corpo in [
      null,
      'Bad Request',
      <String, dynamic>{},
      {'message': '  '},
      {'message': null},
    ]) {
      final repo = ChamadosRepositoryImpl(
        postoRestClient: _ClienteFalso(
          status: 400,
          statusText: 'Bad Request',
          corpoDaResposta: corpo,
        ),
      );

      final r = await repo.atualizarCampos(chamadoId: 7, campos: _campos);

      expect(r.success, isFalse, reason: 'corpo: $corpo');
      expect(
        r.message,
        'Erro 400 ao atualizar campos: Bad Request',
        reason: 'corpo: $corpo',
      );
    }
  });
}
