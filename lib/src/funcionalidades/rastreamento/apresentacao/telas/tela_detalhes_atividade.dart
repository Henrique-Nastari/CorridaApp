import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../compartilhado/apresentacao/temas/app_colors.dart';
import '../../dominio/entidades/atividade.dart';

class TelaDetalhesAtividade extends StatelessWidget {
  final Atividade atividade;

  const TelaDetalhesAtividade({super.key, required this.atividade});

  String _gerarTituloAtividade() {
    final hora = atividade.dataInicio.hour;
    String periodo;
    
    if (hora >= 5 && hora < 12) {
      periodo = 'Matinal';
    } else if (hora >= 12 && hora < 18) {
      periodo = 'da Tarde';
    } else {
      periodo = 'Noturna';
    }

    return '${atividade.tipo.nome} $periodo';
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat("d 'de' MMMM, HH:mm", 'pt_BR');
    
    // Cores Dinâmicas
    final bgColor = AppColors.background(context);
    final surfaceColor = AppColors.surface(context);
    final textColor = AppColors.textPrimary(context);
    final textSecColor = AppColors.textSecondary(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    LatLng? center;
    if (atividade.rota.isNotEmpty) {
      double latSum = 0, lngSum = 0;
      for (var p in atividade.rota) {
        latSum += p.latitude;
        lngSum += p.longitude;
      }
      center = LatLng(latSum / atividade.rota.length, lngSum / atividade.rota.length);
    }

    final pontosGrafico = atividade.rota
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), (e.value.velocidade * 3.6))) 
        .toList();

    final tituloAtividade = _gerarTituloAtividade();

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new), // Cor automática do tema
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Detalhes da Atividade',
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        iconTheme: IconThemeData(color: textColor),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabeçalho
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tituloAtividade, 
                    style: TextStyle(
                      color: textColor,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dateFormat.format(atividade.dataInicio), 
                    style: TextStyle(color: AppColors.neonCyan, fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),

            // Mapa
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              height: 300,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: isDark ? Border.all(color: Colors.white.withOpacity(0.1)) : null,
                boxShadow: isDark ? null : [
                  BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 2))
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: center != null && atividade.rota.isNotEmpty
                    ? GoogleMap(
                        initialCameraPosition: CameraPosition(target: center, zoom: 15),
                        liteModeEnabled: true, 
                        zoomControlsEnabled: false,
                        myLocationEnabled: false,
                        polylines: {
                          Polyline(
                            polylineId: const PolylineId('rota'),
                            points: atividade.rota.map((p) => LatLng(p.latitude, p.longitude)).toList(),
                            color: AppColors.neonCyan,
                            width: 4,
                          ),
                        },
                      )
                    : Center(child: Text('Sem dados de mapa', style: TextStyle(color: textSecColor))),
              ),
            ),

            // Grid de Estatísticas
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.5,
                children: [
                  _buildStatBox('Distância', '${(atividade.distanciaPercorridaMetros / 1000).toStringAsFixed(2)} km', surfaceColor, textColor, textSecColor, isDark),
                  _buildStatBox('Tempo', '${atividade.duracao.inMinutes}:${(atividade.duracao.inSeconds % 60).toString().padLeft(2, '0')}', surfaceColor, textColor, textSecColor, isDark),
                  _buildStatBox('Calorias', '${atividade.caloriasQueimadas.toStringAsFixed(0)} kcal', surfaceColor, textColor, textSecColor, isDark),
                  _buildStatBox('Velocidade Média', '${atividade.velocidadeMediaKmH.toStringAsFixed(1)} km/h', surfaceColor, textColor, textSecColor, isDark),
                ],
              ),
            ),

            // Gráfico de Ritmo (Velocidade)
            if (pontosGrafico.isNotEmpty && pontosGrafico.length > 1)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ritmo (Velocidade)',
                      style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      height: 200,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(16),
                        border: isDark ? Border.all(color: Colors.white.withOpacity(0.1)) : null,
                        boxShadow: isDark ? null : [
                          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))
                        ],
                      ),
                      child: LineChart(
                        LineChartData(
                          gridData: const FlGridData(show: false),
                          titlesData: const FlTitlesData(show: false),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: pontosGrafico,
                              isCurved: true,
                              color: AppColors.neonCyan,
                              barWidth: 3,
                              dotData: const FlDotData(show: false),
                              belowBarData: BarAreaData(
                                show: true,
                                color: AppColors.neonCyan.withOpacity(0.2),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              bgColor,
              bgColor.withOpacity(0.0),
            ],
          ),
        ),
        child: SafeArea(
          child: ElevatedButton.icon(
            onPressed: () {
              final texto = 'Acabei de fazer uma $tituloAtividade! Percorri ${(atividade.distanciaPercorridaMetros / 1000).toStringAsFixed(2)} km em ${atividade.duracao.inMinutes} min. #CorridaApp';
              Share.share(texto);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.neonCyan,
              foregroundColor: Colors.black,
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            icon: const Icon(Icons.ios_share),
            label: const Text('Compartilhar Atividade', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }

  Widget _buildStatBox(String label, String value, Color bgColor, Color textColor, Color textSecColor, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: isDark ? Border.all(color: Colors.white.withOpacity(0.1)) : null,
        boxShadow: isDark ? null : [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(color: textSecColor, fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(color: textColor, fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
