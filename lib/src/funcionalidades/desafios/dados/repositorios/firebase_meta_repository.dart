import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../dominio/entidades/meta.dart';
import '../../dominio/repositorios/i_meta_repository.dart';
import '../modelos/meta_model.dart';

class FirebaseMetaRepository implements IMetaRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final String _collectionPath = 'metas';

  FirebaseMetaRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  String? get _userId => _auth.currentUser?.uid;

  @override
  Future<void> salvarMeta(Meta meta) async {
    if (_userId == null) throw Exception('Usuário não autenticado');

    final metaComUser = meta.copyWith(userId: _userId);
    final model = MetaModel.fromEntity(metaComUser);
    
    await _firestore.collection(_collectionPath).doc(model.id).set(model.toMap());
  }

  @override
  Future<List<Meta>> obterMetas() async {
    if (_userId == null) return [];

    final snapshot = await _firestore
        .collection(_collectionPath)
        .where('userId', isEqualTo: _userId)
        .orderBy('dataFim', descending: false)
        .get();

    return snapshot.docs
        .map((doc) => MetaModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  @override
  Future<void> atualizarProgresso(String metaId, double novoValor) async {
    await _firestore.collection(_collectionPath).doc(metaId).update({
      'valorAtual': novoValor,
    });
  }

  @override
  Future<void> atualizarMeta(Meta meta) async {
    // Reusa o método de salvar, pois o set() com o mesmo ID sobrescreve o documento
    // mantendo o comportamento de atualização completa.
    // Mas vamos garantir que o userId não mude acidentalmente.
    if (_userId == null) throw Exception('Usuário não autenticado');
    
    final metaComUser = meta.copyWith(userId: _userId);
    final model = MetaModel.fromEntity(metaComUser);
    
    await _firestore.collection(_collectionPath).doc(model.id).set(model.toMap());
  }

  @override
  Future<void> excluirMeta(String id) async {
    await _firestore.collection(_collectionPath).doc(id).delete();
  }
}
