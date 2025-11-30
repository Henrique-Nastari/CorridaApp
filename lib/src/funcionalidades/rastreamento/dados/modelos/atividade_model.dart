import 'package:cloud_firestore/cloud_firestore.dart';
import '../../dominio/entidades/atividade.dart';
import '../../dominio/entidades/ponto_rota.dart';
import '../../dominio/entidades/tipo_atividade.dart';

class AtividadeModel extends Atividade {
  const AtividadeModel({
    required super.id,
    required super.userId,
    required super.tipo,
    required super.dataInicio,
    super.dataFim,
    super.distanciaPercorridaMetros,
    super.caloriasQueimadas,
    super.rota,
  });

  factory AtividadeModel.fromEntity(Atividade atividade) {
    return AtividadeModel(
      id: atividade.id,
      userId: atividade.userId,
      tipo: atividade.tipo,
      dataInicio: atividade.dataInicio,
      dataFim: atividade.dataFim,
      distanciaPercorridaMetros: atividade.distanciaPercorridaMetros,
      caloriasQueimadas: atividade.caloriasQueimadas,
      rota: atividade.rota,
    );
  }

  factory AtividadeModel.fromMap(Map<String, dynamic> map, String documentId) {
    return AtividadeModel(
      id: documentId,
      userId: map['userId'] ?? '',
      tipo: TipoAtividade.values.firstWhere(
        (e) => e.name == map['tipo'],
        orElse: () => TipoAtividade.caminhada,
      ),
      dataInicio: (map['dataInicio'] as Timestamp).toDate(),
      dataFim: map['dataFim'] != null ? (map['dataFim'] as Timestamp).toDate() : null,
      distanciaPercorridaMetros: (map['distanciaPercorridaMetros'] as num?)?.toDouble() ?? 0.0,
      caloriasQueimadas: (map['caloriasQueimadas'] as num?)?.toDouble() ?? 0.0,
      rota: (map['rota'] as List<dynamic>?)?.map((p) => _pontoRotaFromMap(p)).toList() ?? [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'tipo': tipo.name,
      'dataInicio': Timestamp.fromDate(dataInicio),
      'dataFim': dataFim != null ? Timestamp.fromDate(dataFim!) : null,
      'distanciaPercorridaMetros': distanciaPercorridaMetros,
      'caloriasQueimadas': caloriasQueimadas,
      'rota': rota.map((p) => _pontoRotaToMap(p)).toList(),
    };
  }

  static PontoRota _pontoRotaFromMap(Map<String, dynamic> map) {
    return PontoRota(
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      timestamp: (map['timestamp'] as Timestamp).toDate(),
      altitude: (map['altitude'] as num?)?.toDouble() ?? 0.0,
      velocidade: (map['velocidade'] as num?)?.toDouble() ?? 0.0,
    );
  }

  static Map<String, dynamic> _pontoRotaToMap(PontoRota ponto) {
    return {
      'latitude': ponto.latitude,
      'longitude': ponto.longitude,
      'timestamp': Timestamp.fromDate(ponto.timestamp),
      'altitude': ponto.altitude,
      'velocidade': ponto.velocidade,
    };
  }
}
