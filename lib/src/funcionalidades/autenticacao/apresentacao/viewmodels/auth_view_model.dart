import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../dominio/repositorios/i_auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  final IAuthRepository _authRepository;

  User? _usuario;
  User? get usuario => _usuario;

  bool _carregando = false;
  bool get carregando => _carregando;

  String? _erro;
  String? get erro => _erro;

  AuthViewModel(this._authRepository) {
    // Ouve mudanças na autenticação (login/logout)
    _authRepository.user.listen((user) {
      _usuario = user;
      notifyListeners();
    });
  }

  Future<bool> login(String email, String senha) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      await _authRepository.loginComEmailSenha(email, senha);
      return true;
    } catch (e) {
      _erro = e.toString();
      return false;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  // Atualizado para receber o nome e passá-lo ao repositório
  Future<bool> cadastrar(String email, String senha, String nome) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      // Passa o nome para o repositório
      await _authRepository.cadastrarComEmailSenha(email, senha, nome);
      
      // Força o recarregamento do usuário para garantir que o nome apareça
      await recarregarUsuario();
      
      return true;
    } catch (e) {
      _erro = e.toString();
      return false;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<bool> loginComGoogle() async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      final user = await _authRepository.loginComGoogle();
      if (user != null) {
        return true;
      }
      return false;
    } catch (e) {
      _erro = e.toString();
      return false;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
  }

  // Novo método para forçar a atualização da UI
  Future<void> recarregarUsuario() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await user.reload();
      _usuario = FirebaseAuth.instance.currentUser; // Pega a instância atualizada
      notifyListeners();
    }
  }
}
