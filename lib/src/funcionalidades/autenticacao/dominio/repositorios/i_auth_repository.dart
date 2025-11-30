import 'package:firebase_auth/firebase_auth.dart';

abstract class IAuthRepository {
  Stream<User?> get user; // Ouve mudanças no estado de autenticação
  Future<User?> loginComEmailSenha(String email, String senha);
  Future<User?> cadastrarComEmailSenha(String email, String senha, String nome); // Adicionado parâmetro nome
  Future<User?> loginComGoogle();
  Future<void> logout();
}
