import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../../../../compartilhado/apresentacao/temas/app_colors.dart';
import '../../dominio/entidades/tipo_atividade.dart';
import '../viewmodels/rastreamento_view_model.dart';
import 'tela_detalhes_atividade.dart';

class TelaRastreamento extends StatefulWidget {
  const TelaRastreamento({super.key});

  @override
  State<TelaRastreamento> createState() => _TelaRastreamentoState();
}

class _TelaRastreamentoState extends State<TelaRastreamento> {
  GoogleMapController? _mapController;
  bool _carregandoLocalizacao = true;
  bool _seguindoUsuario = true;

  @override
  void initState() {
    super.initState();
    _buscarLocalizacaoInicial();
  }

  Future<void> _buscarLocalizacaoInicial() async {
    try {
      bool servicoHabilitado = await Geolocator.isLocationServiceEnabled();
      if (!servicoHabilitado) return;

      LocationPermission permissao = await Geolocator.checkPermission();
      if (permissao == LocationPermission.denied) {
        permissao = await Geolocator.requestPermission();
        if (permissao == LocationPermission.denied) return;
      }

      if (permissao == LocationPermission.deniedForever) return;

      Position posicao = await Geolocator.getCurrentPosition();

      _moverCamera(LatLng(posicao.latitude, posicao.longitude));
    } catch (e) {
      debugPrint('Erro ao buscar localização inicial: $e');
    } finally {
      if (mounted) {
        setState(() {
          _carregandoLocalizacao = false;
        });
      }
    }
  }

  void _moverCamera(LatLng destino) {
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: destino,
          zoom: 17,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RastreamentoViewModel>(
      builder: (context, viewModel, child) {
        if (_seguindoUsuario && 
            viewModel.atividadeAtual != null && 
            viewModel.atividadeAtual!.rota.isNotEmpty) {
          final ultimoPonto = viewModel.atividadeAtual!.rota.last;
          _moverCamera(LatLng(ultimoPonto.latitude, ultimoPonto.longitude));
        }

        return Scaffold(
          body: Stack(
            children: [
              // 1. MAPA
              Positioned.fill(
                child: Listener(
                  onPointerDown: (_) {
                    setState(() {
                      _seguindoUsuario = false;
                    });
                  },
                  child: GoogleMap(
                    initialCameraPosition: const CameraPosition(
                      target: LatLng(-23.5505, -46.6333),
                      zoom: 15,
                    ),
                    myLocationEnabled: true,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                    mapType: MapType.normal,
                    onMapCreated: (controller) {
                      _mapController = controller;
                      if (!_carregandoLocalizacao) {
                        _buscarLocalizacaoInicial();
                      }
                    },
                    polylines: {
                      if (viewModel.atividadeAtual != null &&
                          viewModel.atividadeAtual!.rota.isNotEmpty)
                        Polyline(
                          polylineId: const PolylineId('rota_atual'),
                          color: AppColors.neonCyan,
                          width: 6,
                          points: viewModel.atividadeAtual!.rota
                              .map((p) => LatLng(p.latitude, p.longitude))
                              .toList(),
                        ),
                    },
                  ),
                ),
              ),

              // Botão Voltar
              Positioned(
                top: MediaQuery.of(context).padding.top + 16,
                left: 16,
                child: _buildGlassButton(
                  icon: Icons.arrow_back_ios_new,
                  onPressed: () {
                    if (viewModel.status == StatusRastreamento.gravando) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Pause ou finalize a atividade antes de sair.")),
                      );
                    } else {
                      Navigator.pop(context);
                    }
                  },
                ),
              ),

              // Botão Centralizar GPS
              Positioned(
                top: MediaQuery.of(context).padding.top + 16,
                right: 16,
                child: _buildGlassButton(
                  icon: _seguindoUsuario ? Icons.gps_fixed : Icons.gps_not_fixed,
                  color: _seguindoUsuario ? AppColors.neonCyan : Colors.white,
                  onPressed: () {
                    setState(() {
                      _seguindoUsuario = true;
                    });
                    _buscarLocalizacaoInicial();
                  },
                ),
              ),

              // 2. CARD DE MÉTRICAS (Com Calorias)
              Positioned(
                top: MediaQuery.of(context).padding.top + 80,
                left: 16,
                right: 16,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white.withOpacity(0.1)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildMetricItem(
                            label: "TEMPO",
                            value: _formatarDuracao(viewModel.duracaoAtual),
                            color: AppColors.neonCyan,
                          ),
                          Container(height: 30, width: 1, color: Colors.white24),
                          _buildMetricItem(
                            label: "DISTÂNCIA",
                            value: (viewModel.atividadeAtual?.distanciaPercorridaMetros ?? 0.0).toStringAsFixed(0),
                            unit: "m",
                            color: AppColors.neonPink,
                          ),
                          Container(height: 30, width: 1, color: Colors.white24),
                          _buildMetricItem(
                            label: "CALORIAS",
                            value: (viewModel.atividadeAtual?.caloriasQueimadas ?? 0.0).toStringAsFixed(0),
                            unit: "kcal",
                            color: Colors.orangeAccent,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // 3. CONTROLES
              Positioned(
                bottom: 50,
                left: 0,
                right: 0,
                child: Center(
                  child: _buildControles(viewModel),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildControles(RastreamentoViewModel viewModel) {
    switch (viewModel.status) {
      case StatusRastreamento.ocioso:
        return GestureDetector(
          onTap: () => viewModel.iniciarAtividade(TipoAtividade.corrida),
          child: Container(
            height: 80,
            width: 80,
            decoration: BoxDecoration(
              color: AppColors.neonCyan,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.neonCyan.withOpacity(0.5),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: const Icon(
              Icons.play_arrow_rounded,
              size: 50,
              color: Colors.black,
            ),
          ),
        );

      case StatusRastreamento.gravando:
        return GestureDetector(
          onTap: viewModel.pausarAtividade,
          child: Container(
            height: 80,
            width: 80,
            decoration: BoxDecoration(
              color: Colors.orangeAccent,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.orangeAccent.withOpacity(0.5),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: const Icon(
              Icons.pause_rounded,
              size: 50,
              color: Colors.black,
            ),
          ),
        );

      case StatusRastreamento.pausado:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: viewModel.retomarAtividade,
              child: Container(
                height: 70,
                width: 70,
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryGreen.withOpacity(0.4),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: const Icon(Icons.play_arrow_rounded, size: 40, color: Colors.black),
              ),
            ),
            
            const SizedBox(width: 32),

            GestureDetector(
              onTap: () async {
                final atividadeFinalizada = viewModel.atividadeAtual;
                
                await viewModel.pararAtividade();
                
                if (mounted && atividadeFinalizada != null) {
                  Navigator.pop(context); 
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TelaDetalhesAtividade(
                        atividade: atividadeFinalizada.copyWith(dataFim: DateTime.now()),
                      ),
                    ),
                  );
                } else if (mounted) {
                   Navigator.pop(context);
                }
              },
              child: Container(
                height: 70,
                width: 70,
                decoration: BoxDecoration(
                  color: Colors.redAccent,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.redAccent.withOpacity(0.4),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: const Icon(Icons.stop_rounded, size: 40, color: Colors.white),
              ),
            ),
          ],
        );
    }
  }

  Widget _buildGlassButton({required IconData icon, required VoidCallback onPressed, Color color = Colors.white}) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(50),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(50),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricItem({
    required String label,
    required String value,
    String unit = "",
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: TextStyle(
                color: Colors.white,
                fontSize: 24, // Levemente reduzido para caber 3 itens
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(color: color.withOpacity(0.6), blurRadius: 15),
                ],
              ),
            ),
            if (unit.isNotEmpty)
              Text(
                unit,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ],
    );
  }

  String _formatarDuracao(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(d.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(d.inSeconds.remainder(60));
    return "${twoDigits(d.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
  }
}
