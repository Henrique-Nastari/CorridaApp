import 'package:equatable/equatable.dart';

/// Representa um ponto geográfico capturado durante a atividade.
class PontoRota extends Equatable {
  final double latitude;
  final double longitude;
  final DateTime timestamp;
  final double altitude;
  final double velocidade; // Em m/s

  const PontoRota({
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    this.altitude = 0.0,
    this.velocidade = 0.0,
  });

  @override
  List<Object?> get props => [latitude, longitude, timestamp, altitude, velocidade];
}
