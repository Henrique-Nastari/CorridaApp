enum TipoAtividade {
  caminhada,
  corrida,
  ciclismo;

  String get nome {
    switch (this) {
      case TipoAtividade.caminhada:
        return 'Caminhada';
      case TipoAtividade.corrida:
        return 'Corrida';
      case TipoAtividade.ciclismo:
        return 'Ciclismo';
    }
  }
}
