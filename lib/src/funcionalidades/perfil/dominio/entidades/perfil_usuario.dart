import 'package:equatable/equatable.dart';

enum Sexo { masculino, feminino, outro }

class PerfilUsuario extends Equatable {
  final String id;
  final String nome;
  final String email;
  final String? fotoUrl;
  final double peso; // em kg
  final double altura; // em metros
  final DateTime? dataNascimento;
  final Sexo? sexo;

  const PerfilUsuario({
    required this.id,
    required this.nome,
    required this.email,
    this.fotoUrl,
    this.peso = 0.0,
    this.altura = 0.0,
    this.dataNascimento,
    this.sexo,
  });

  PerfilUsuario copyWith({
    String? id,
    String? nome,
    String? email,
    String? fotoUrl,
    double? peso,
    double? altura,
    DateTime? dataNascimento,
    Sexo? sexo,
  }) {
    return PerfilUsuario(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      email: email ?? this.email,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      peso: peso ?? this.peso,
      altura: altura ?? this.altura,
      dataNascimento: dataNascimento ?? this.dataNascimento,
      sexo: sexo ?? this.sexo,
    );
  }

  @override
  List<Object?> get props => [id, nome, email, fotoUrl, peso, altura, dataNascimento, sexo];
}
