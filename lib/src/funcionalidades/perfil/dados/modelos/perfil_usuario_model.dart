import 'package:cloud_firestore/cloud_firestore.dart';
import '../../dominio/entidades/perfil_usuario.dart';

class PerfilUsuarioModel extends PerfilUsuario {
  const PerfilUsuarioModel({
    required super.id,
    required super.nome,
    required super.email,
    super.fotoUrl,
    super.peso,
    super.altura,
    super.dataNascimento,
    super.sexo,
  });

  factory PerfilUsuarioModel.fromEntity(PerfilUsuario perfil) {
    return PerfilUsuarioModel(
      id: perfil.id,
      nome: perfil.nome,
      email: perfil.email,
      fotoUrl: perfil.fotoUrl,
      peso: perfil.peso,
      altura: perfil.altura,
      dataNascimento: perfil.dataNascimento,
      sexo: perfil.sexo,
    );
  }

  factory PerfilUsuarioModel.fromMap(Map<String, dynamic> map, String id) {
    return PerfilUsuarioModel(
      id: id,
      nome: map['nome'] ?? '',
      email: map['email'] ?? '',
      fotoUrl: map['fotoUrl'],
      peso: (map['peso'] as num?)?.toDouble() ?? 0.0,
      altura: (map['altura'] as num?)?.toDouble() ?? 0.0,
      dataNascimento: map['dataNascimento'] != null 
          ? (map['dataNascimento'] as Timestamp).toDate() 
          : null,
      sexo: map['sexo'] != null 
          ? Sexo.values.firstWhere(
              (e) => e.name == map['sexo'], 
              orElse: () => Sexo.outro
            ) 
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nome': nome,
      'email': email,
      'fotoUrl': fotoUrl,
      'peso': peso,
      'altura': altura,
      'dataNascimento': dataNascimento != null ? Timestamp.fromDate(dataNascimento!) : null,
      'sexo': sexo?.name,
    };
  }
}
