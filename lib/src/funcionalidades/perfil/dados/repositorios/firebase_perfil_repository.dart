import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_storage/firebase_storage.dart'; // Removido para evitar erros
import 'package:flutter/foundation.dart';
import '../../dominio/entidades/perfil_usuario.dart';
import '../../dominio/repositorios/i_perfil_repository.dart';
import '../modelos/perfil_usuario_model.dart';

class FirebasePerfilRepository implements IPerfilRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  // final FirebaseStorage _storage; // Removido
  final String _collectionPath = 'usuarios';

  FirebasePerfilRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    // FirebaseStorage? storage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;
        // _storage = storage ?? FirebaseStorage.instance;

  String? get _userId => _auth.currentUser?.uid;

  @override
  Future<PerfilUsuario?> obterPerfil() async {
    if (_userId == null) return null;

    try {
      final doc = await _firestore.collection(_collectionPath).doc(_userId).get();
      
      if (doc.exists && doc.data() != null) {
        return PerfilUsuarioModel.fromMap(doc.data()!, doc.id);
      } else {
        // Cria perfil inicial se não existir
        final user = _auth.currentUser;
        if (user != null) {
          final novoPerfil = PerfilUsuario(
            id: user.uid,
            nome: user.displayName ?? 'Usuário',
            email: user.email ?? '',
            fotoUrl: user.photoURL,
          );
          // Tenta salvar o inicial
          try { await salvarPerfil(novoPerfil); } catch (_) {}
          return novoPerfil;
        }
      }
    } catch (e) {
      debugPrint("Erro ao obter perfil: $e");
    }
    return null;
  }

  @override
  Future<void> salvarPerfil(PerfilUsuario perfil) async {
    if (_userId == null) throw Exception('Usuário não autenticado');
    
    try {
      final model = PerfilUsuarioModel.fromEntity(perfil);
      // Salva os dados de texto no Firestore
      await _firestore.collection(_collectionPath).doc(_userId).set(
        model.toMap(),
        SetOptions(merge: true),
      );
      
      // Atualiza o cache do Auth
      if (perfil.nome.isNotEmpty) {
        await _auth.currentUser?.updateDisplayName(perfil.nome);
      }
      // Não tentamos atualizar fotoURL aqui se não houver storage
    } catch (e) {
      debugPrint("ERRO ao salvar perfil: $e");
      rethrow;
    }
  }

  @override
  Future<String> uploadFotoPerfil(File imagem) async {
    // DESATIVADO: Como não temos Storage no plano Spark/Configuração atual,
    // retornamos a foto atual ou lançamos um aviso simples.
    debugPrint("Upload de foto desativado: Storage não disponível no projeto.");
    
    // Retorna a URL atual ou null para não quebrar o fluxo
    return _auth.currentUser?.photoURL ?? '';
  }

  @override
  Future<void> recarregarDadosAuth() async {
    await _auth.currentUser?.reload();
  }
}
