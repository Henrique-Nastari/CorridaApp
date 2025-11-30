import 'package:equatable/equatable.dart';
import 'ponto_rota.dart';
import 'tipo_atividade.dart';

class Atividade extends Equatable {
  final String id;
  final String userId; // ID do usuário dono da atividade
  final TipoAtividade tipo;
  final DateTime dataInicio;
  final DateTime? dataFim;
  final double distanciaPercorridaMetros;
  final double caloriasQueimadas;
  final List<PontoRota> rota;

  const Atividade({
    required this.id,
    required this.userId,
    required this.tipo,
    required this.dataInicio,
    this.dataFim,
    this.distanciaPercorridaMetros = 0.0,
    this.caloriasQueimadas = 0.0,
    this.rota = const [],
  });

  /// Calcula a duração atual da atividade.
  Duration get duracao {
    final fim = dataFim ?? DateTime.now();
    return fim.difference(dataInicio);
  }

  /// Verifica se a atividade já foi finalizada.
  bool get estaFinalizada => dataFim != null;

  /// Velocidade média em km/h
  double get velocidadeMediaKmH {
    if (duracao.inSeconds == 0) return 0.0;
    // Distância em km / Tempo em horas
    return (distanciaPercorridaMetros / 1000) / (duracao.inSeconds / 3600);
  }

  /// Cria uma cópia da atividade com novos valores (útil para atualizações de estado imutáveis)
  Atividade copyWith({
    String? id,
    String? userId,
    TipoAtividade? tipo,
    DateTime? dataInicio,
    DateTime? dataFim,
    double? distanciaPercorridaMetros,
    double? caloriasQueimadas,
    List<PontoRota>? rota,
  }) {
    return Atividade(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      tipo: tipo ?? this.tipo,
      dataInicio: dataInicio ?? this.dataInicio,
      dataFim: dataFim ?? this.dataFim,
      distanciaPercorridaMetros:
          distanciaPercorridaMetros ?? this.distanciaPercorridaMetros,
      caloriasQueimadas: caloriasQueimadas ?? this.caloriasQueimadas,
      rota: rota ?? this.rota,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        tipo,
        dataInicio,
        dataFim,
        distanciaPercorridaMetros,
        caloriasQueimadas,
        rota,
      ];
}
