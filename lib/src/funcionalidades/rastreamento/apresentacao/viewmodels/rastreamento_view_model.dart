import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uuid/uuid.dart';
import '../../dominio/entidades/atividade.dart';
import '../../dominio/entidades/ponto_rota.dart';
import '../../dominio/entidades/tipo_atividade.dart';
import '../../dominio/repositorios/i_atividade_repository.dart';
import '../../../desafios/dominio/repositorios/i_meta_repository.dart';
import '../../../desafios/dominio/entidades/meta.dart';

enum StatusRastreamento { ocioso, gravando, pausado }

class RastreamentoViewModel extends ChangeNotifier {
  final IAtividadeRepository _atividadeRepository;
  final IMetaRepository _metaRepository;
  final Uuid _uuid = const Uuid();

  StreamSubscription<Position>? _positionSubscription;
  Timer? _timer;

  RastreamentoViewModel(this._atividadeRepository, this._metaRepository);

  StatusRastreamento _status = StatusRastreamento.ocioso;
  StatusRastreamento get status => _status;

  Atividade? _atividadeAtual;
  Atividade? get atividadeAtual => _atividadeAtual;

  Duration _duracaoAtual = Duration.zero;
  Duration get duracaoAtual => _duracaoAtual;

  // Inicia uma nova atividade
  Future<void> iniciarAtividade(TipoAtividade tipo) async {
    bool servicoHabilitado = await Geolocator.isLocationServiceEnabled();
    if (!servicoHabilitado) {
      return Future.error('Serviço de localização desabilitado.');
    }

    LocationPermission permissao = await Geolocator.checkPermission();
    if (permissao == LocationPermission.denied) {
      permissao = await Geolocator.requestPermission();
      if (permissao == LocationPermission.denied) {
        return Future.error('Permissão de localização negada.');
      }
    }

    if (permissao == LocationPermission.deniedForever) {
      return Future.error('Permissão de localização negada permanentemente.');
    }

    _status = StatusRastreamento.gravando;
    _duracaoAtual = Duration.zero;
    
    _atividadeAtual = Atividade(
      id: _uuid.v4(),
      userId: '', 
      tipo: tipo,
      dataInicio: DateTime.now(),
      rota: [],
    );

    _iniciarTimer();
    _iniciarRastreamentoGPS();
    notifyListeners();
  }

  void _iniciarRastreamentoGPS() {
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5,
    );

    _positionSubscription = Geolocator.getPositionStream(locationSettings: locationSettings)
        .listen((Position position) {
      final ponto = PontoRota(
        latitude: position.latitude,
        longitude: position.longitude,
        timestamp: position.timestamp,
        altitude: position.altitude,
        velocidade: position.speed,
      );
      _atualizarLocalizacao(ponto);
    });
  }

  void pausarAtividade() {
    if (_status == StatusRastreamento.gravando) {
      _status = StatusRastreamento.pausado;
      _timer?.cancel();
      _positionSubscription?.pause();
      notifyListeners();
    }
  }

  void retomarAtividade() {
    if (_status == StatusRastreamento.pausado) {
      _status = StatusRastreamento.gravando;
      _iniciarTimer();
      _positionSubscription?.resume();
      notifyListeners();
    }
  }

  Future<void> pararAtividade() async {
    _timer?.cancel();
    _positionSubscription?.cancel();
    _status = StatusRastreamento.ocioso;

    if (_atividadeAtual != null) {
      final atividadeFinalizada = _atividadeAtual!.copyWith(
        dataFim: DateTime.now(),
      );

      try {
        await _atividadeRepository.salvarAtividade(atividadeFinalizada);
        await _atualizarMetas(atividadeFinalizada);
      } catch (e) {
        debugPrint("Erro ao salvar atividade ou atualizar metas: $e");
      }
      
      _atividadeAtual = null;
    }
    
    notifyListeners();
  }

  Future<void> _atualizarMetas(Atividade atividade) async {
    try {
      final metas = await _metaRepository.obterMetas();
      
      for (var meta in metas) {
        if (meta.concluida) continue;
        if (meta.dataFim.isBefore(atividade.dataInicio)) continue;

        double progressoAdicional = 0.0;

        switch (meta.tipo) {
          case TipoMeta.distancia:
            progressoAdicional = atividade.distanciaPercorridaMetros / 1000.0; 
            break;
          case TipoMeta.calorias:
            progressoAdicional = atividade.caloriasQueimadas;
            break;
          case TipoMeta.tempo:
            progressoAdicional = atividade.duracao.inMinutes.toDouble();
            break;
        }

        if (progressoAdicional > 0) {
          final novoValor = meta.valorAtual + progressoAdicional;
          
          // Verifica se concluiu
          final bool concluiuAgora = novoValor >= meta.valorAlvo;
          
          // Atualiza o objeto completo
          final metaAtualizada = meta.copyWith(
            valorAtual: novoValor,
            concluida: concluiuAgora,
          );

          // Usa o método de atualizarMeta para salvar tudo (incluindo flag concluida)
          await _metaRepository.atualizarMeta(metaAtualizada);
        }
      }
    } catch (e) {
      debugPrint('Erro ao atualizar progresso das metas: $e');
    }
  }

  void _atualizarLocalizacao(PontoRota ponto) {
    if (_status != StatusRastreamento.gravando || _atividadeAtual == null) return;

    final novaRota = List<PontoRota>.from(_atividadeAtual!.rota)..add(ponto);
    
    double novaDistancia = _atividadeAtual!.distanciaPercorridaMetros;
    if (_atividadeAtual!.rota.isNotEmpty) {
      final ultimoPonto = _atividadeAtual!.rota.last;
      final dist = Geolocator.distanceBetween(
        ultimoPonto.latitude,
        ultimoPonto.longitude,
        ponto.latitude,
        ponto.longitude,
      );
      novaDistancia += dist;
    }

    _atividadeAtual = _atividadeAtual!.copyWith(
      rota: novaRota,
      distanciaPercorridaMetros: novaDistancia,
      caloriasQueimadas: (novaDistancia / 1000) * 60, 
    );

    notifyListeners();
  }

  void _iniciarTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_atividadeAtual != null) {
        _duracaoAtual += const Duration(seconds: 1);
        notifyListeners();
      }
    });
  }
  
  @override
  void dispose() {
    _timer?.cancel();
    _positionSubscription?.cancel();
    super.dispose();
  }
}
