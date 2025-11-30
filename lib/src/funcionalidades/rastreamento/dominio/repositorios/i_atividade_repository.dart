import '../entidades/atividade.dart';

/// Contrato para o repositório de atividades.
/// Define as operações que a camada de dados deve implementar.
abstract class IAtividadeRepository {
  /// Salva ou atualiza uma atividade no banco de dados.
  Future<void> salvarAtividade(Atividade atividade);

  /// Recupera todo o histórico de atividades.
  Future<List<Atividade>> obterHistorico();

  /// Recupera uma atividade específica pelo ID.
  Future<Atividade?> obterAtividadePorId(String id);
  
  /// Exclui uma atividade.
  Future<void> excluirAtividade(String id);
}
