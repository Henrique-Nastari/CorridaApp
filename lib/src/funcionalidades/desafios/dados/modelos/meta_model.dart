import 'package:cloud_firestore/cloud_firestore.dart';
import '../../dominio/entidades/meta.dart';

class MetaModel extends Meta {
  const MetaModel({
    required super.id,
    required super.userId,
    required super.titulo,
    required super.tipo,
    required super.valorAlvo,
    super.valorAtual,
    required super.dataInicio,
    required super.dataFim,
    super.concluida,
  });

  factory MetaModel.fromEntity(Meta meta) {
    return MetaModel(
      id: meta.id,
      userId: meta.userId,
      titulo: meta.titulo,
      tipo: meta.tipo,
      valorAlvo: meta.valorAlvo,
      valorAtual: meta.valorAtual,
      dataInicio: meta.dataInicio,
      dataFim: meta.dataFim,
      concluida: meta.concluida,
    );
  }

  factory MetaModel.fromMap(Map<String, dynamic> map, String id) {
    return MetaModel(
      id: id,
      userId: map['userId'] ?? '',
      titulo: map['titulo'] ?? '',
      tipo: TipoMeta.values.firstWhere(
        (e) => e.name == map['tipo'],
        orElse: () => TipoMeta.distancia,
      ),
      valorAlvo: (map['valorAlvo'] as num?)?.toDouble() ?? 0.0,
      valorAtual: (map['valorAtual'] as num?)?.toDouble() ?? 0.0,
      dataInicio: (map['dataInicio'] as Timestamp).toDate(),
      dataFim: (map['dataFim'] as Timestamp).toDate(),
      concluida: map['concluida'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'titulo': titulo,
      'tipo': tipo.name,
      'valorAlvo': valorAlvo,
      'valorAtual': valorAtual,
      'dataInicio': Timestamp.fromDate(dataInicio),
      'dataFim': Timestamp.fromDate(dataFim),
      'concluida': concluida,
    };
  }
}
