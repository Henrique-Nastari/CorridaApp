import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../rastreamento/dominio/entidades/atividade.dart';
import '../../../rastreamento/dominio/repositorios/i_atividade_repository.dart';

enum PeriodoRelatorio { semana, mes, ano }

class RelatoriosViewModel extends ChangeNotifier {
  final IAtividadeRepository _repository;

  RelatoriosViewModel(this._repository);

  List<Atividade> _todasAtividades = [];
  PeriodoRelatorio _periodoSelecionado = PeriodoRelatorio.semana;
  bool _carregando = false;

  PeriodoRelatorio get periodoSelecionado => _periodoSelecionado;
  bool get carregando => _carregando;

  // Métricas do período selecionado
  double totalKm = 0.0;
  double totalCalorias = 0.0;
  Duration totalTempo = Duration.zero;
  int totalAtividades = 0;

  // Dados para o gráfico (X: índice, Y: valor)
  List<double> dadosGrafico = [];
  List<String> labelsGrafico = [];

  void alterarPeriodo(PeriodoRelatorio novoPeriodo) {
    _periodoSelecionado = novoPeriodo;
    _processarDados();
    notifyListeners();
  }

  Future<void> carregarDados() async {
    _carregando = true;
    notifyListeners();

    try {
      _todasAtividades = await _repository.obterHistorico();
      _processarDados();
    } catch (e) {
      debugPrint('Erro ao carregar relatórios: $e');
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  void _processarDados() {
    final hoje = DateTime.now();
    List<Atividade> atividadesFiltradas = [];

    // Resetar métricas
    totalKm = 0.0;
    totalCalorias = 0.0;
    totalTempo = Duration.zero;
    totalAtividades = 0;
    dadosGrafico = [];
    labelsGrafico = [];

    switch (_periodoSelecionado) {
      case PeriodoRelatorio.semana:
        _processarSemana(hoje);
        break;
      case PeriodoRelatorio.mes:
        _processarMes(hoje);
        break;
      case PeriodoRelatorio.ano:
        _processarAno(hoje);
        break;
    }

    // Calcular totais das atividades filtradas (para os cards)
    // Nota: Os métodos _processar... já filtram e preenchem o gráfico, 
    // mas precisamos somar os totais gerais do período.
    
    // Lógica auxiliar para somar totais baseado no filtro de data
    DateTime dataCorte;
    if (_periodoSelecionado == PeriodoRelatorio.semana) {
      dataCorte = hoje.subtract(const Duration(days: 7));
    } else if (_periodoSelecionado == PeriodoRelatorio.mes) {
      dataCorte = DateTime(hoje.year, hoje.month, 1);
    } else {
      dataCorte = DateTime(hoje.year, 1, 1);
    }

    atividadesFiltradas = _todasAtividades.where((a) => a.dataInicio.isAfter(dataCorte)).toList();

    totalAtividades = atividadesFiltradas.length;
    totalKm = atividadesFiltradas.fold(0.0, (sum, item) => sum + (item.distanciaPercorridaMetros / 1000));
    totalCalorias = atividadesFiltradas.fold(0.0, (sum, item) => sum + item.caloriasQueimadas);
    final segundos = atividadesFiltradas.fold(0, (sum, item) => sum + item.duracao.inSeconds);
    totalTempo = Duration(seconds: segundos);
  }

  void _processarSemana(DateTime hoje) {
    // Últimos 7 dias
    dadosGrafico = List.filled(7, 0.0);
    labelsGrafico = List.filled(7, '');

    for (int i = 0; i < 7; i++) {
      // i=0 é hoje, i=6 é 6 dias atrás
      // Vamos inverter para o gráfico mostrar da esq(antigo) para dir(hoje)
      final diaAlvo = hoje.subtract(Duration(days: 6 - i));
      labelsGrafico[i] = DateFormat('E', 'pt_BR').format(diaAlvo); // Seg, Ter...

      double somaDia = 0.0;
      for (var a in _todasAtividades) {
        if (_eMesmoDia(a.dataInicio, diaAlvo)) {
          somaDia += (a.distanciaPercorridaMetros / 1000);
        }
      }
      dadosGrafico[i] = somaDia;
    }
  }

  void _processarMes(DateTime hoje) {
    // Agrupado por semanas do mês atual (simplificado em 4 semanas ou dias)
    // Vamos fazer por dias do mês para precisão ou agrupar em 4 blocos.
    // Para ficar bonito no gráfico, vamos agrupar em 4 semanas.
    
    dadosGrafico = List.filled(4, 0.0);
    labelsGrafico = ['Sem 1', 'Sem 2', 'Sem 3', 'Sem 4'];
    
    final inicioMes = DateTime(hoje.year, hoje.month, 1);

    for (var a in _todasAtividades) {
      if (a.dataInicio.year == hoje.year && a.dataInicio.month == hoje.month) {
        final dia = a.dataInicio.day;
        int indexSemana = (dia - 1) ~/ 7; // 0 a 4
        if (indexSemana > 3) indexSemana = 3; // Agrupa dias 29-31 na última barra
        
        dadosGrafico[indexSemana] += (a.distanciaPercorridaMetros / 1000);
      }
    }
  }

  void _processarAno(DateTime hoje) {
    // 12 Meses
    dadosGrafico = List.filled(12, 0.0);
    labelsGrafico = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];

    for (var a in _todasAtividades) {
      if (a.dataInicio.year == hoje.year) {
        final mesIndex = a.dataInicio.month - 1; // 0 a 11
        dadosGrafico[mesIndex] += (a.distanciaPercorridaMetros / 1000);
      }
    }
  }

  bool _eMesmoDia(DateTime d1, DateTime d2) {
    return d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;
  }
}
