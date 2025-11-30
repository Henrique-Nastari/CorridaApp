import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../compartilhado/apresentacao/temas/app_colors.dart';
import '../../../rastreamento/apresentacao/telas/tela_rastreamento.dart';
import '../../../rastreamento/dominio/entidades/atividade.dart';
import '../../../rastreamento/dominio/entidades/tipo_atividade.dart';
import '../../../rastreamento/dominio/entidades/ponto_rota.dart';
import '../../../autenticacao/apresentacao/viewmodels/auth_view_model.dart';
import '../viewmodels/dashboard_view_model.dart';
import '../../../desafios/apresentacao/telas/tela_metas.dart';
import '../../../perfil/apresentacao/telas/tela_perfil.dart';
import '../../../rastreamento/apresentacao/telas/tela_detalhes_atividade.dart';

class TelaDashboard extends StatefulWidget {
  const TelaDashboard({super.key});

  @override
  State<TelaDashboard> createState() => _TelaDashboardState();
}

class _TelaDashboardState extends State<TelaDashboard> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardViewModel>().carregarDados();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();
    final dashboardViewModel = context.watch<DashboardViewModel>();
    
    final user = authViewModel.usuario;
    final nomeUsuario = user?.displayName?.split(' ').first ?? 'Corredor';
    final photoUrl = user?.photoURL;

    final bgColor = AppColors.background(context);
    final surfaceColor = AppColors.surface(context);
    final textColor = AppColors.textPrimary(context);
    final textSecColor = AppColors.textSecondary(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Calcula maxY do gráfico
    double maxValorSemana = 0;
    if (dashboardViewModel.dadosSemanais.isNotEmpty) {
      maxValorSemana = dashboardViewModel.dadosSemanais.reduce((curr, next) => curr > next ? curr : next);
    }
    final maxY = (maxValorSemana > 0 ? maxValorSemana : 5.0) * 1.2;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.only(top: 48, bottom: 16, left: 16, right: 16),
                  decoration: BoxDecoration(
                    color: bgColor.withOpacity(0.95),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            height: 48,
                            width: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              image: DecorationImage(
                                image: NetworkImage(photoUrl ?? 'https://i.pravatar.cc/150?img=11'),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: Icon(Icons.refresh, color: textSecColor),
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Atualizando dados...'),
                                      duration: Duration(milliseconds: 800),
                                    ),
                                  );
                                  dashboardViewModel.carregarDados();
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.logout, color: Colors.redAccent),
                                tooltip: "Sair",
                                onPressed: () => authViewModel.logout(),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Bom dia, $nomeUsuario!',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                ),

                // Seção de Progresso com Filtro
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Seu Progresso',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      // Botão de Filtro (Dropdown simplificado visualmente)
                      Container(
                        height: 32,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          color: surfaceColor,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: textSecColor.withOpacity(0.2)),
                        ),
                        child: DropdownButton<PeriodoProgresso>(
                          value: dashboardViewModel.periodoSelecionado,
                          underline: const SizedBox(),
                          icon: Icon(Icons.arrow_drop_down, color: textColor),
                          style: TextStyle(color: textColor, fontSize: 14, fontWeight: FontWeight.w600),
                          dropdownColor: surfaceColor,
                          items: const [
                            DropdownMenuItem(value: PeriodoProgresso.hoje, child: Text('Hoje')),
                            DropdownMenuItem(value: PeriodoProgresso.semana, child: Text('Semana')),
                            DropdownMenuItem(value: PeriodoProgresso.mes, child: Text('Mês')),
                            DropdownMenuItem(value: PeriodoProgresso.ano, child: Text('Ano')),
                          ],
                          onChanged: (PeriodoProgresso? newValue) {
                            if (newValue != null) {
                              dashboardViewModel.selecionarPeriodo(newValue);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Cards de Progresso (Valores Dinâmicos)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: dashboardViewModel.carregando 
                      ? const Center(child: CircularProgressIndicator())
                      : Row(
                    children: [
                      _buildProgressCard(
                        title: 'Calorias',
                        // CORRIGIDO: caloriasPeriodo
                        value: dashboardViewModel.caloriasPeriodo.toStringAsFixed(0),
                        unit: 'kcal',
                        icon: Icons.local_fire_department,
                        color: const Color(0xFFF9A8D4),
                        // Ajuste a meta conforme o período se quiser, aqui fixo 500 para exemplo
                        percent: (dashboardViewModel.caloriasPeriodo / 500).clamp(0.0, 1.0),
                        bgColor: surfaceColor,
                        textColor: textColor,
                        textSecColor: textSecColor,
                      ),
                      const SizedBox(width: 12),
                      _buildProgressCard(
                        title: 'Distância',
                        // CORRIGIDO: distanciaPeriodo (convertendo m -> km)
                        value: (dashboardViewModel.distanciaPeriodo / 1000).toStringAsFixed(1),
                        unit: 'km',
                        icon: Icons.straighten,
                        color: const Color(0xFF67E8F9),
                        percent: (dashboardViewModel.distanciaPeriodo / 5000).clamp(0.0, 1.0),
                        bgColor: surfaceColor,
                        textColor: textColor,
                        textSecColor: textSecColor,
                      ),
                      const SizedBox(width: 12),
                      _buildProgressCard(
                        title: 'Tempo',
                        // CORRIGIDO: tempoPeriodo
                        value: dashboardViewModel.tempoPeriodo.inMinutes.toString(),
                        unit: 'min',
                        icon: Icons.timer,
                        color: const Color(0xFF34C759),
                        percent: (dashboardViewModel.tempoPeriodo.inMinutes / 60).clamp(0.0, 1.0),
                        bgColor: surfaceColor,
                        textColor: textColor,
                        textSecColor: textSecColor,
                      ),
                    ],
                  ),
                ),

                // Resumo Semanal
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Text(
                    'Resumo Semanal',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                
                // Gráfico Semanal
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: isDark ? null : [
                      BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Km',
                        style: TextStyle(color: textSecColor, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${dashboardViewModel.totalKmSemana.toStringAsFixed(1)} km',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 140,
                        child: BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: maxY,
                            barTouchData: BarTouchData(enabled: false),
                            titlesData: FlTitlesData(
                              show: true,
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    const titles = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];
                                    if (value < 0 || value >= titles.length) return const SizedBox();
                                    
                                    final diaHojeIndex = DateTime.now().weekday - 1;
                                    final isHoje = value.toInt() == diaHojeIndex;

                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        titles[value.toInt()],
                                        style: TextStyle(
                                          color: isHoje ? const Color(0xFF67E8F9) : textSecColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            ),
                            gridData: const FlGridData(show: false),
                            borderData: FlBorderData(show: false),
                            barGroups: dashboardViewModel.dadosSemanais.asMap().entries.map((entry) {
                              final index = entry.key;
                              final valor = entry.value;
                              final isHoje = index == (DateTime.now().weekday - 1);
                              return _makeGroupData(index, valor, maxY: maxY, isSelected: isHoje, isDark: isDark);
                            }).toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Atividades Recentes
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Text(
                    'Atividades Recentes',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: dashboardViewModel.atividadesRecentes.isEmpty
                      ? [Text("Nenhuma atividade recente.", style: TextStyle(color: textSecColor))]
                      : dashboardViewModel.atividadesRecentes.map((atividade) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => TelaDetalhesAtividade(atividade: atividade),
                                  ),
                                );
                              },
                              child: _buildActivityItem(atividade, surfaceColor, textColor, textSecColor, isDark),
                            ),
                          );
                        }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Bottom Navigation
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  height: 80,
                  decoration: BoxDecoration(
                    color: bgColor.withOpacity(0.8),
                    border: Border(top: BorderSide(color: textSecColor.withOpacity(0.1))),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildNavItem(Icons.dashboard, 'Dashboard', 0, textColor, textSecColor),
                      
                      GestureDetector(
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const TelaRastreamento()),
                          );
                          if (mounted) {
                            dashboardViewModel.carregarDados();
                          }
                        },
                        child: Container(
                          height: 56,
                          width: 56,
                          decoration: BoxDecoration(
                            color: const Color(0xFF67E8F9),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF67E8F9).withOpacity(0.4),
                                blurRadius: 15,
                                spreadRadius: 0,
                              ),
                            ],
                          ),
                          child: Icon(Icons.play_arrow, size: 32, color: isDark ? const Color(0xFF1C1C1E) : Colors.white),
                        ),
                      ),
                      
                      _buildNavItem(Icons.emoji_events, 'Metas', 1, textColor, textSecColor),
                      _buildNavItem(Icons.person, 'Perfil', 2, textColor, textSecColor),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  BarChartGroupData _makeGroupData(int x, double y, {required double maxY, bool isSelected = false, required bool isDark}) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: isSelected ? const Color(0xFF67E8F9) : const Color(0xFF67E8F9).withOpacity(0.3),
          width: 12,
          borderRadius: BorderRadius.circular(4),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: maxY,
            color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressCard({
    required String title,
    required String value,
    required String unit,
    required IconData icon,
    required Color color,
    required double percent,
    required Color bgColor,
    required Color textColor,
    required Color textSecColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: isDark ? null : [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(color: textSecColor, fontSize: 12, fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: value,
                    style: TextStyle(color: textColor, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  TextSpan(
                    text: ' $unit',
                    style: TextStyle(color: textSecColor, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: percent,
                backgroundColor: textSecColor.withOpacity(0.1),
                color: color,
                minHeight: 6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(Atividade atividade, Color bgColor, Color textColor, Color textSecColor, bool isDark) {
    final iconData = atividade.tipo == TipoAtividade.corrida 
        ? Icons.directions_run 
        : (atividade.tipo == TipoAtividade.ciclismo ? Icons.directions_bike : Icons.directions_walk);
        
    final color = atividade.tipo == TipoAtividade.corrida 
        ? const Color(0xFF67E8F9) 
        : (atividade.tipo == TipoAtividade.ciclismo ? const Color(0xFFF9A8D4) : const Color(0xFF34C759));

    LatLng? center;
    if (atividade.rota.isNotEmpty) {
      double latSum = 0;
      double lngSum = 0;
      for (var p in atividade.rota) {
        latSum += p.latitude;
        lngSum += p.longitude;
      }
      center = LatLng(latSum / atividade.rota.length, lngSum / atividade.rota.length);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDark ? null : [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 56,
            width: 56,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(iconData, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  atividade.tipo.nome,
                  style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  DateFormat('dd/MM - HH:mm').format(atividade.dataInicio),
                  style: TextStyle(color: textSecColor, fontSize: 14),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "${(atividade.distanciaPercorridaMetros / 1000).toStringAsFixed(2)} km",
                style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                "${atividade.duracao.inMinutes} min",
                style: TextStyle(color: textSecColor, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(width: 12),
          
          if (center != null && atividade.rota.isNotEmpty)
            SizedBox(
              height: 60,
              width: 70,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: OverflowBox(
                  minHeight: 150,
                  maxHeight: 150,
                  minWidth: 70,
                  maxWidth: 70,
                  alignment: Alignment.topCenter,
                  child: GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: center,
                      zoom: 14,
                    ),
                    liteModeEnabled: true,
                    zoomControlsEnabled: false,
                    scrollGesturesEnabled: false,
                    rotateGesturesEnabled: false,
                    tiltGesturesEnabled: false,
                    myLocationEnabled: false,
                    polylines: {
                      Polyline(
                        polylineId: PolylineId(atividade.id),
                        points: atividade.rota.map((p) => LatLng(p.latitude, p.longitude)).toList(),
                        color: color,
                        width: 3,
                      )
                    },
                  ),
                ),
              ),
            )
          else
            Container(
              height: 60,
              width: 70,
              decoration: BoxDecoration(
                color: textSecColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.map, color: textSecColor),
            ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index, Color textColor, Color textSecColor) {
    final isSelected = _selectedIndex == index;
    final color = isSelected ? const Color(0xFF67E8F9) : textSecColor;
    
    if (label == '') return const SizedBox(width: 48); 

    return GestureDetector(
      onTap: () {
        if (index == 1) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TelaMetas()),
          );
        } else if (index == 2) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TelaPerfil()),
          );
        } else {
          setState(() => _selectedIndex = index);
        }
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
