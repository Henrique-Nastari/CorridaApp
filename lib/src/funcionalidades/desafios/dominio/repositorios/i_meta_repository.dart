import '../entidades/meta.dart';

abstract class IMetaRepository {
  Future<void> salvarMeta(Meta meta);
  Future<List<Meta>> obterMetas();
  Future<void> atualizarProgresso(String metaId, double novoValor);
  Future<void> atualizarMeta(Meta meta); // Novo método
  Future<void> excluirMeta(String id);
}
