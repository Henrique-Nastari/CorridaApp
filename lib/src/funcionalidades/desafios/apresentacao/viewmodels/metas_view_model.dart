import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../dominio/entidades/meta.dart';
import '../../dominio/repositorios/i_meta_repository.dart';

class MetasViewModel extends ChangeNotifier {
  final IMetaRepository _repository;
  final Uuid _uuid = const Uuid();

  MetasViewModel(this._repository);

  List<Meta> _metas = [];
  
  // Retorna todas as metas (útil para histórico se precisar)
  List<Meta> get todasMetas => _metas;

  // Retorna apenas metas NÃO concluídas para a tela de desafios ativos
  List<Meta> get metasAtivas => _metas.where((m) => !m.concluida && m.valorAtual < m.valorAlvo).toList();

  bool _carregando = false;
  bool get carregando => _carregando;

  Future<void> carregarMetas() async {
    _carregando = true;
    notifyListeners();

    try {
      _metas = await _repository.obterMetas();
    } catch (e) {
      debugPrint('Erro ao carregar metas: $e');
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<void> criarMeta({
    required String titulo,
    required TipoMeta tipo,
    required double valorAlvo,
    required DateTime dataFim,
  }) async {
    final novaMeta = Meta(
      id: _uuid.v4(),
      userId: '', 
      titulo: titulo,
      tipo: tipo,
      valorAlvo: valorAlvo,
      dataInicio: DateTime.now(),
      dataFim: dataFim,
    );

    try {
      await _repository.salvarMeta(novaMeta);
      _metas = List.from(_metas)..add(novaMeta);
      notifyListeners();
    } catch (e) {
      debugPrint('Erro ao criar meta: $e');
    }
  }

  Future<void> editarMeta(Meta metaOriginal, {
    String? titulo,
    TipoMeta? tipo,
    double? valorAlvo,
    DateTime? dataFim,
  }) async {
    final metaEditada = metaOriginal.copyWith(
      titulo: titulo,
      tipo: tipo,
      valorAlvo: valorAlvo,
      dataFim: dataFim,
    );

    try {
      await _repository.atualizarMeta(metaEditada);
      
      final index = _metas.indexWhere((m) => m.id == metaOriginal.id);
      if (index != -1) {
        final novaLista = List<Meta>.from(_metas);
        novaLista[index] = metaEditada;
        _metas = novaLista;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Erro ao editar meta: $e');
    }
  }

  Future<void> excluirMeta(String id) async {
    try {
      await _repository.excluirMeta(id);
      _metas = List.from(_metas)..removeWhere((m) => m.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Erro ao excluir meta: $e');
    }
  }
}
