import 'dart:io';
import '../entidades/perfil_usuario.dart';

abstract class IPerfilRepository {
  Future<PerfilUsuario?> obterPerfil();
  Future<void> salvarPerfil(PerfilUsuario perfil);
  Future<String> uploadFotoPerfil(File imagem);
  Future<void> recarregarDadosAuth(); // Novo método para forçar atualização do User
}
