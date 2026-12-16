class ApiRoutes {
  ApiRoutes._();

  static const _backendBaseUrl = 'https://www.posto360.app';

  static const _login = '$_backendBaseUrl/api/mobile/login';
  static const _honorary = '$_backendBaseUrl/api/mobile/horario-faltas-atrasos';
  static const _campanhas =
      '$_backendBaseUrl/api/mobile/produtos-incentivados/detalhes';
  static const _campanhasGerente =
      '$_backendBaseUrl/api/mobile/gerentes/produtos-incentivados/detalhes';
  static const _performanceIndividual =
      '$_backendBaseUrl/api/mobile/produtos-incentivados/performance-individual';
  static const _performanceEquipe =
      '$_backendBaseUrl/api/mobile/produtos-incentivados/performance-coletiva';
  static const _performanceEquipeGerente =
      '$_backendBaseUrl/api/mobile/produtos-incentivados/performance-coletiva-gerente';
  static const _cursos = '$_backendBaseUrl/api/mobile/ead/vendedor/cursos';
  static const _iniciarCurso =
      '$_backendBaseUrl/api/mobile/ead/vendedor/iniciar-curso';
  static const _aulas = '$_backendBaseUrl/api/mobile/ead/vendedor/aulas';
  static const _aulaConcluida =
      '$_backendBaseUrl/api/mobile/ead/vendedor/subir-visualizacao';
  static const _questionario =
      '$_backendBaseUrl/api/mobile/ead/vendedor/questionario';
  static const _questionarioResponder =
      '$_backendBaseUrl/api/mobile/ead/vendedor/questionario/responder';
  static const _dashboard = '$_backendBaseUrl/api/mobile/dashboard';
  static const _dashboardAvaliacoes =
      '$_backendBaseUrl/api/mobile/dashboard/avaliacoes';
  static const _dashboardRH = '$_backendBaseUrl/api/mobile/dashboard/rh';
  static const _dashboardFinanceiro =
      '$_backendBaseUrl/api/mobile/dashboard/financeiro';
  static const _dashboardCampanhas =
      '$_backendBaseUrl/api/mobile/dashboard/campanhas';
  static const _dashboardCampanhasGerente =
      '$_backendBaseUrl/api/mobile/gerentes/dashboard/campanhas';
  static const _dashboardCursos =
      '$_backendBaseUrl/api/mobile/dashboard/cursos';
  static const _dashboardChecklists =
      '$_backendBaseUrl/api/mobile/dashboard/checklist';
  static const _checklists =
      '$_backendBaseUrl/api/mobile/checklists/vendedor/disponiveis';
  static const _checklistFinalizadas =
      '$_backendBaseUrl/api/mobile/checklists/vendedor/finalizados';
  static const _checklistAnswers =
      '$_backendBaseUrl/api/mobile/checklists/vendedor/respostas';
  static const _iniciarChecklist =
      '$_backendBaseUrl/api/mobile/checklists/vendedor/iniciar-checklist';
  static const _finalizarChecklist =
      '$_backendBaseUrl/api/mobile/checklists/vendedor/finalizar-checklist';
  static const _subirResposta =
      '$_backendBaseUrl/api/mobile/checklists/vendedor/subir-resposta';
  static const _subirImagem =
      '$_backendBaseUrl/api/mobile/checklists/vendedor/subir-imagem';
  static const _subirFotoPerfil =
      '$_backendBaseUrl/api/mobile/subir-foto-perfil';
  static const _fechamentoCaixa =
      '$_backendBaseUrl/api/mobile/fechamento-caixa';
  static const _fechamentoCaixaDetalhes =
      '$_backendBaseUrl/api/mobile/fechamento-caixa/detalhes';
  static const _fechamentoCaixaCartoesDetalhes =
      '$_backendBaseUrl/api/mobile/fechamento-caixa/cartoes/detalhes';
  static const _registroPontosDetalhes =
      '$_backendBaseUrl/api/mobile/pontos/detalhes';
  static const _registroPontosPenalidades =
      '$_backendBaseUrl/api/mobile/pontos/penalidades';
  static const _procedimentos =
      '$_backendBaseUrl/api/mobile/procedimentos/vendedor';
  static const _procedimentosDetalhes =
      '$_backendBaseUrl/api/mobile/procedimentos/vendedor/detalhes';
  static const _gerentesDashboardEquipe =
      '$_backendBaseUrl/api/mobile/gerentes/dashboard/equipe';
  static const _gerentesEquipeDetalhes =
      '$_backendBaseUrl/api/mobile/gerentes/equipe/detalhes';
  static const _gerentesEquipeColaborador =
      '$_backendBaseUrl/api/mobile/gerentes/equipe/colaborador';
  static const _avaliacoesFeitas =
      '$_backendBaseUrl/api/mobile/avaliacoes/avaliado/avaliacoes-feitas';
  static const _avaliacoesCriterios =
      '$_backendBaseUrl/api/mobile/avaliacoes/avaliado/criterios';
  static const _avaliacoesAvaliadorFinalizadas =
      '$_backendBaseUrl/api/mobile/avaliacoes/avaliador/finalizadas';
  static const _avaliacoesAvaliadorPendentes =
      '$_backendBaseUrl/api/mobile/avaliacoes/avaliador/disponiveis';
  static const _avaliacoesAvaliadorUsuarios =
      '$_backendBaseUrl/api/mobile/avaliacoes/avaliador/usuarios';
  static const _avaliacoesDefinirUsuario =
      '$_backendBaseUrl/api/mobile/avaliacoes/avaliador/definir-usuario';
  static const _avaliacoesIniciar =
      '$_backendBaseUrl/api/mobile/avaliacoes/avaliador/iniciar';
  static const _avaliacoesAvaliadorCriterios =
      '$_backendBaseUrl/api/mobile/avaliacoes/avaliador/criterios';
  static const _avaliacoesConfirmarCriterio =
      '$_backendBaseUrl/api/mobile/avaliacoes/avaliador/atualizar-criterio';
  static const _avaliacoesConcluirAvaliation =
      '$_backendBaseUrl/api/mobile/avaliacoes/avaliador/finalizar';
  static const _chamadosAbertos =
      '$_backendBaseUrl/api/mobile/chamados/abertos';
  static const _chamadosCampos = '$_backendBaseUrl/api/mobile/chamados/campos';
  static const _chamadosDadosAbrir =
      '$_backendBaseUrl/api/mobile/chamados/dados-abrir-chamado';
  static const _chamadosAbrir =
      '$_backendBaseUrl/api/mobile/chamados/abrir-chamado';
  static const _chamadosAtualizarCampos =
      '$_backendBaseUrl/api/mobile/chamados/atualizar-campos';
  static const _chamadosUrlUploadPdf =
      '$_backendBaseUrl/api/mobile/chamados/url-upload-pdf';
  static const _motoristasDashboard =
      '$_backendBaseUrl/api/mobile/motorista/dashboard';

  static String login() => _login;
  static String honorario() => _honorary;
  static String campanhas() => _campanhas;
  static String campanhasGerente() => _campanhasGerente;
  static String performanceIndividual() => _performanceIndividual;
  static String performanceEquipe() => _performanceEquipe;
  static String performanceEquipeGerente() => _performanceEquipeGerente;
  static String cursos() => _cursos;
  static String iniciarCurso() => _iniciarCurso;
  static String aulas() => _aulas;
  static String aulaConcluida() => _aulaConcluida;
  static String questionario() => _questionario;
  static String questionarioResponder() => _questionarioResponder;
  static String dashboard() => _dashboard;
  static String dashboardAvaliacoes() => _dashboardAvaliacoes;
  static String dashboardRH() => _dashboardRH;
  static String dashboardFinanceiro() => _dashboardFinanceiro;
  static String dashboardCampanhas() => _dashboardCampanhas;
  static String dashboardCampanhasGerente() => _dashboardCampanhasGerente;
  static String dashboardCursos() => _dashboardCursos;
  static String dashboardChecklists() => _dashboardChecklists;
  static String checklists() => _checklists;
  static String checklistsFinalizadas() => _checklistFinalizadas;
  static String checklistAnswers() => _checklistAnswers;
  static String iniciarChecklist() => _iniciarChecklist;
  static String finalizarChecklist() => _finalizarChecklist;
  static String subirResposta() => _subirResposta;
  static String subirImagem() => _subirImagem;
  static String subirFotoPerfil() => _subirFotoPerfil;
  static String fechamentoCaixa() => _fechamentoCaixa;
  static String fechamentoCaixaDetalhes() => _fechamentoCaixaDetalhes;
  static String fechamentoCaixaCartoesDetalhes() =>
      _fechamentoCaixaCartoesDetalhes;
  static String registroPontosDetalhes() => _registroPontosDetalhes;
  static String registroPontosPenalidades() => _registroPontosPenalidades;
  static String procedimentos() => _procedimentos;
  static String procedimentosDetalhes() => _procedimentosDetalhes;
  static String gerentesDashboardEquipe() => _gerentesDashboardEquipe;
  static String gerentesEquipeDetalhes() => _gerentesEquipeDetalhes;
  static String gerentesEquipeColaborador() => _gerentesEquipeColaborador;
  static String avaliacoesAvaliadoFeitas() => _avaliacoesFeitas;
  static String avaliacoesCriterios() => _avaliacoesCriterios;
  static String avaliacoesAvaliadorFinalizadas() =>
      _avaliacoesAvaliadorFinalizadas;
  static String avaliacoesAvaliadorPendentes() => _avaliacoesAvaliadorPendentes;
  static String avaliacoesAvaliadorUsuarios() => _avaliacoesAvaliadorUsuarios;
  static String avaliacoesDefinirUsuario() => _avaliacoesDefinirUsuario;
  static String avaliacoesIniciar() => _avaliacoesIniciar;
  static String avaliacoesAvaliadorCriterios() => _avaliacoesAvaliadorCriterios;
  static String avaliacoesConfirmarCriterio() => _avaliacoesConfirmarCriterio;
  static String avaliacoesConcluirAvaliation() => _avaliacoesConcluirAvaliation;
  static String chamadosAbertos() => _chamadosAbertos;
  static String chamadosCampos() => _chamadosCampos;
  static String chamadosDadosAbrir() => _chamadosDadosAbrir;
  static String chamadosAbrir() => _chamadosAbrir;
  static String chamadosAtualizarCampos() => _chamadosAtualizarCampos;
  static String chamadosUrlUploadPdf() => _chamadosUrlUploadPdf;
  static String motoristasDashboard() => _motoristasDashboard;
}
