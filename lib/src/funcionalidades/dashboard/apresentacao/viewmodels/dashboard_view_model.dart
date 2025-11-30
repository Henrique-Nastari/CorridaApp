import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../rastreamento/dominio/entidades/atividade.dart';
import '../../../rastreamento/dominio/repositorios/i_atividade_repository.dart';

enum PeriodoProgresso { hoje, semana, mes, ano }

class DashboardViewModel extends ChangeNotifier {
  final IAtividadeRepository _repository;

  DashboardViewModel(this._repository);

  List<Atividade> _atividades = [];
  bool _carregando = false;
  
  // Estado do Período Selecionado
  PeriodoProgresso _periodoSelecionado = PeriodoProgresso.hoje;
  PeriodoProgresso get periodoSelecionado => _periodoSelecionado;

  List<Atividade> get atividadesRecentes => _atividades.take(4).toList();
  bool get carregando => _carregando;

  // --- Métricas Filtradas ---
  
  // Retorna a lista filtrada baseada no período
  List<Atividade> get _atividadesDoPeriodo {
    final agora = DateTime.now();
    switch (_periodoSelecionado) {
      case PeriodoProgresso.hoje:
        return _atividades.where((a) => _eMesmoDia(a.dataInicio, agora)).toList();
      case PeriodoProgresso.semana:
        final inicioSemana = agora.subtract(Duration(days: agora.weekday - 1)); // Segunda
        final fimSemana = inicioSemana.add(const Duration(days: 6)); // Domingo
        return _atividades.where((a) {
          final d = a.dataInicio;
          return d.isAfter(inicioSemana.subtract(const Duration(days: 1))) && 
                 d.isBefore(fimSemana.add(const Duration(days: 1)));
        }).toList();
      case PeriodoProgresso.mes:
        return _atividades.where((a) => a.dataInicio.month == agora.month && a.dataInicio.year == agora.year).toList();
      case PeriodoProgresso.ano:
        return _atividades.where((a) => a.dataInicio.year == agora.year).toList();
    }
  }

  double get distanciaPeriodo {
    return _atividadesDoPeriodo.fold(0.0, (soma, a) => soma + a.distanciaPercorridaMetros);
  }

  double get caloriasPeriodo {
    return _atividadesDoPeriodo.fold(0.0, (soma, a) => soma + a.caloriasQueimadas);
  }

  Duration get tempoPeriodo {
    final segundos = _atividadesDoPeriodo.fold(0, (soma, a) => soma + a.duracao.inSeconds);
    return Duration(seconds: segundos);
  }

  // Método para alterar o período
  void selecionarPeriodo(PeriodoProgresso periodo) {
    _periodoSelecionado = periodo;
    notifyListeners();
  }

  // --- Métricas da Semana (Para o Gráfico - Mantém fixo) ---
  List<double> get dadosSemanais {
    final hoje = DateTime.now();
    final inicioSemana = hoje.subtract(Duration(days: hoje.weekday - 1));
    final fimSemana = inicioSemana.add(const Duration(days: 6));

    List<double> totais = List.filled(7, 0.0);

    for (var atividade in _atividades) {
      final data = atividade.dataInicio;
      if (data.isAfter(inicioSemana.subtract(const Duration(days: 1))) && 
          data.isBefore(fimSemana.add(const Duration(days: 1)))) {
        
        final index = data.weekday - 1;
        if (index >= 0 && index < 7) {
          totais[index] += (atividade.distanciaPercorridaMetros / 1000);
        }
      }
    }
    return totais;
  }

  double get totalKmSemana => dadosSemanais.fold(0.0, (a, b) => a + b);

  Future<void> carregarDados() async {
    _carregando = true;
    try {
      _atividades = await _repository.obterHistorico();
    } catch (e) {
      debugPrint('Erro ao carregar dashboard: $e');
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  bool _eMesmoDia(DateTime d1, DateTime d2) {
    return d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;
  }
}
