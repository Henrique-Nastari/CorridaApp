import 'package:equatable/equatable.dart';

enum TipoMeta { distancia, calorias, tempo }

class Meta extends Equatable {
  final String id;
  final String userId; // Adicionado
  final String titulo;
  final TipoMeta tipo;
  final double valorAlvo;
  final double valorAtual;
  final DateTime dataInicio;
  final DateTime dataFim;
  final bool concluida;

  const Meta({
    required this.id,
    required this.userId,
    required this.titulo,
    required this.tipo,
    required this.valorAlvo,
    this.valorAtual = 0.0,
    required this.dataInicio,
    required this.dataFim,
    this.concluida = false,
  });

  double get progressoPercentual {
    if (valorAlvo <= 0) return 0.0;
    final percent = valorAtual / valorAlvo;
    return percent > 1.0 ? 1.0 : percent;
  }

  int get diasRestantes {
    final diff = dataFim.difference(DateTime.now()).inDays;
    return diff < 0 ? 0 : diff;
  }

  Meta copyWith({
    String? id,
    String? userId,
    String? titulo,
    TipoMeta? tipo,
    double? valorAlvo,
    double? valorAtual,
    DateTime? dataInicio,
    DateTime? dataFim,
    bool? concluida,
  }) {
    return Meta(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      titulo: titulo ?? this.titulo,
      tipo: tipo ?? this.tipo,
      valorAlvo: valorAlvo ?? this.valorAlvo,
      valorAtual: valorAtual ?? this.valorAtual,
      dataInicio: dataInicio ?? this.dataInicio,
      dataFim: dataFim ?? this.dataFim,
      concluida: concluida ?? this.concluida,
    );
  }

  @override
  List<Object?> get props => [id, userId, titulo, tipo, valorAlvo, valorAtual, dataInicio, dataFim, concluida];
}
