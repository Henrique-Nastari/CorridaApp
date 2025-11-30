import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../dominio/entidades/atividade.dart';
import '../../dominio/repositorios/i_atividade_repository.dart';
import '../modelos/atividade_model.dart';

class FirebaseAtividadeRepository implements IAtividadeRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final String _collectionPath = 'atividades';

  FirebaseAtividadeRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  String? get _userId => _auth.currentUser?.uid;

  @override
  Future<void> salvarAtividade(Atividade atividade) async {
    if (_userId == null) throw Exception('Usuário não autenticado');

    final atividadeComUser = atividade.copyWith(userId: _userId);
    final model = AtividadeModel.fromEntity(atividadeComUser);
    
    await _firestore
        .collection(_collectionPath)
        .doc(model.id)
        .set(model.toMap());
  }

  @override
  Future<List<Atividade>> obterHistorico() async {
    if (_userId == null) return [];

    // VOLTEI COM O ORDERBY: Isso exige um índice composto no Firestore
    final snapshot = await _firestore
        .collection(_collectionPath)
        .where('userId', isEqualTo: _userId)
        .orderBy('dataInicio', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => AtividadeModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  @override
  Future<Atividade?> obterAtividadePorId(String id) async {
    final doc = await _firestore.collection(_collectionPath).doc(id).get();

    if (doc.exists && doc.data() != null) {
      final atividade = AtividadeModel.fromMap(doc.data()!, doc.id);
      if (atividade.userId == _userId) {
        return atividade;
      }
    }
    return null;
  }

  @override
  Future<void> excluirAtividade(String id) async {
    await _firestore.collection(_collectionPath).doc(id).delete();
  }
}
