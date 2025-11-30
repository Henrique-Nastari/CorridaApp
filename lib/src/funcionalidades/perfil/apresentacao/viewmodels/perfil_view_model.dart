import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../rastreamento/dominio/repositorios/i_atividade_repository.dart';
import '../../../rastreamento/dominio/entidades/atividade.dart';
import '../../dominio/entidades/perfil_usuario.dart';
import '../../dominio/repositorios/i_perfil_repository.dart';
import '../../../desafios/dominio/repositorios/i_meta_repository.dart';
import '../../../desafios/dominio/entidades/meta.dart';

class PerfilViewModel extends ChangeNotifier {
  final IAtividadeRepository _atividadeRepository;
  final IPerfilRepository _perfilRepository;
  final IMetaRepository _metaRepository; // Injeção do repositório de metas
  final ImagePicker _picker = ImagePicker();

  PerfilViewModel(
    this._atividadeRepository,
    this._perfilRepository,
    this._metaRepository,
  );

  PerfilUsuario? _perfil;
  PerfilUsuario? get perfil => _perfil;

  List<Atividade> _atividades = [];
  List<Atividade> get atividades => _atividades;

  List<Meta> _metasConcluidas = [];
  List<Meta> get metasConcluidas => _metasConcluidas;

  double _totalKm = 0.0;
  double get totalKm => _totalKm;

  double _totalCalorias = 0.0;
  double get totalCalorias => _totalCalorias;

  Duration _totalTempo = Duration.zero;
  Duration get totalTempo => _totalTempo;

  int _totalAtividades = 0;
  int get totalAtividades => _totalAtividades;

  bool _carregando = false;
  bool get carregando => _carregando;

  Future<void> carregarDados() async {
    _carregando = true;
    notifyListeners();

    try {
      // 1. Carrega histórico
      _atividades = await _atividadeRepository.obterHistorico();
      _calcularTotais();
      
      // 2. Carrega perfil
      _perfil = await _perfilRepository.obterPerfil();

      // 3. Carrega Metas e filtra as concluídas
      final todasMetas = await _metaRepository.obterMetas();
      _metasConcluidas = todasMetas.where((m) {
        // Consideramos concluída se o valor atual atingiu o alvo
        // ou se a flag concluída estiver true (caso implementemos lógica de marcar no banco)
        return m.concluida || m.valorAtual >= m.valorAlvo;
      }).toList();

    } catch (e) {
      debugPrint('Erro ao carregar perfil: $e');
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<void> salvarPerfil({
    required String nome,
    required double peso,
    required double altura,
    DateTime? dataNascimento,
    Sexo? sexo,
  }) async {
    if (_perfil == null) return;

    final novoPerfil = _perfil!.copyWith(
      nome: nome,
      peso: peso,
      altura: altura,
      dataNascimento: dataNascimento,
      sexo: sexo,
    );

    try {
      await _perfilRepository.salvarPerfil(novoPerfil);
      await _perfilRepository.recarregarDadosAuth();
      _perfil = novoPerfil;
      notifyListeners();
    } catch (e) {
      debugPrint('Erro ao salvar perfil: $e');
    }
  }

  Future<void> atualizarFotoPerfil() async {
    try {
      final XFile? imagem = await _picker.pickImage(source: ImageSource.gallery);
      
      if (imagem != null) {
        _carregando = true;
        notifyListeners();

        final file = File(imagem.path);
        final url = await _perfilRepository.uploadFotoPerfil(file);
        
        if (_perfil != null) {
          final novoPerfil = _perfil!.copyWith(fotoUrl: url);
          await _perfilRepository.salvarPerfil(novoPerfil);
          await _perfilRepository.recarregarDadosAuth();
          _perfil = novoPerfil;
        }
      }
    } catch (e) {
      debugPrint('Erro ao atualizar foto: $e');
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  void _calcularTotais() {
    _totalAtividades = _atividades.length;
    _totalKm = _atividades.fold(0.0, (sum, item) => sum + (item.distanciaPercorridaMetros / 1000));
    _totalCalorias = _atividades.fold(0.0, (sum, item) => sum + item.caloriasQueimadas);
    final segundosTotais = _atividades.fold(0, (sum, item) => sum + item.duracao.inSeconds);
    _totalTempo = Duration(seconds: segundosTotais);
  }
}
