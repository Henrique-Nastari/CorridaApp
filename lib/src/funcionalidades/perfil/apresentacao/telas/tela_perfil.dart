import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../../../../compartilhado/apresentacao/temas/app_colors.dart';
import '../../../autenticacao/apresentacao/viewmodels/auth_view_model.dart';
import '../viewmodels/perfil_view_model.dart';
import 'tela_editar_perfil.dart';
import '../../../rastreamento/dominio/entidades/atividade.dart';
import '../../../rastreamento/dominio/entidades/tipo_atividade.dart';
import '../../../rastreamento/apresentacao/telas/tela_detalhes_atividade.dart';
import '../../../desafios/dominio/entidades/meta.dart';

class TelaPerfil extends StatefulWidget {
  const TelaPerfil({super.key});

  @override
  State<TelaPerfil> createState() => _TelaPerfilState();
}

class _TelaPerfilState extends State<TelaPerfil> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PerfilViewModel>().carregarDados();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();
    final perfilViewModel = context.watch<PerfilViewModel>();
    final user = authViewModel.usuario;
    final perfil = perfilViewModel.perfil;

    // Cores Dinâmicas
    final bgColor = AppColors.background(context);
    final surfaceColor = AppColors.surface(context);
    final textColor = AppColors.textPrimary(context);
    final textSecColor = AppColors.textSecondary(context);
    final primaryColor = AppColors.neonCyan;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: bgColor,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              backgroundColor: bgColor.withOpacity(0.9),
              title: Text('Perfil', style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
              centerTitle: true,
              pinned: true,
              iconTheme: IconThemeData(color: textColor),
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.redAccent),
                  onPressed: () => authViewModel.logout(),
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: Column(
                children: [
                  // Profile Header
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        // Foto e Info
                        Column(
                          children: [
                            Container(
                              height: 120,
                              width: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: primaryColor, width: 2),
                                image: DecorationImage(
                                  image: NetworkImage(perfil?.fotoUrl ?? user?.photoURL ?? 'https://i.pravatar.cc/150?img=11'),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              perfil?.nome ?? user?.displayName ?? 'Corredor',
                              style: TextStyle(color: textColor, fontSize: 22, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '@${user?.email?.split('@')[0] ?? 'usuario'}',
                              style: TextStyle(color: textSecColor, fontSize: 16),
                            ),
                            const SizedBox(height: 8),
                            if (perfil != null && (perfil.peso > 0 || perfil.altura > 0))
                              Text(
                                '${perfil.altura}m • ${perfil.peso}kg',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: textSecColor, fontSize: 14),
                              )
                            else
                              Text(
                                'Amante de atividades ao ar livre. Superando limites.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: textSecColor, fontSize: 14),
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        
                        // Botão Editar
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const TelaEditarPerfil()),
                              ).then((_) {
                                context.read<PerfilViewModel>().carregarDados();
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: textColor,
                              side: BorderSide(color: textSecColor.withOpacity(0.3)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Editar Perfil'),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Stats Row
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      children: [
                        _buildStatItem(
                          perfilViewModel.totalAtividades.toString(),
                          'Atividades',
                          surfaceColor, textColor, textSecColor, isDark
                        ),
                        const SizedBox(width: 12),
                        _buildStatItem(
                          '${perfilViewModel.totalKm.toStringAsFixed(1)} km',
                          'Distância',
                          surfaceColor, textColor, textSecColor, isDark
                        ),
                        const SizedBox(width: 12),
                        _buildStatItem(
                          '${perfilViewModel.totalCalorias.toStringAsFixed(0)}',
                          'Calorias',
                          surfaceColor, textColor, textSecColor, isDark
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
            SliverPersistentHeader(
              delegate: _SliverAppBarDelegate(
                TabBar(
                  controller: _tabController,
                  labelColor: primaryColor,
                  unselectedLabelColor: textSecColor,
                  indicatorColor: primaryColor,
                  tabs: const [
                    Tab(text: 'Atividades'),
                    Tab(text: 'Conquistas'),
                  ],
                ),
                bgColor,
              ),
              pinned: true,
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            // Aba 1: Feed de Atividades
            _buildActivitiesList(perfilViewModel.atividades, surfaceColor, primaryColor, textColor, textSecColor, isDark),
            
            // Aba 2: Conquistas (Agora sim conectada!)
            _buildAchievementsList(perfilViewModel.metasConcluidas, surfaceColor, textColor, textSecColor, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label, Color bgColor, Color textColor, Color textSecColor, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          border: isDark ? Border.all(color: Colors.white.withOpacity(0.05)) : null,
          boxShadow: isDark ? null : [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))
          ],
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              label,
              style: TextStyle(color: textSecColor, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivitiesList(List<Atividade> atividades, Color surfaceColor, Color primaryColor, Color textColor, Color textSecColor, bool isDark) {
    if (atividades.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.directions_run, size: 60, color: textSecColor.withOpacity(0.3)),
            const SizedBox(height: 16),
            Text("Nenhuma atividade ainda.", style: TextStyle(color: textSecColor)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: atividades.length,
      itemBuilder: (context, index) {
        final atividade = atividades[index];
        
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TelaDetalhesAtividade(atividade: atividade),
                ),
              );
            },
            child: _buildActivityCard(atividade, surfaceColor, primaryColor, textColor, textSecColor, isDark),
          ),
        );
      },
    );
  }

  Widget _buildAchievementsList(List<Meta> metas, Color surfaceColor, Color textColor, Color textSecColor, bool isDark) {
    if (metas.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.emoji_events_outlined, size: 60, color: textSecColor.withOpacity(0.3)),
            const SizedBox(height: 16),
            Text("Nenhuma conquista desbloqueada ainda.", style: TextStyle(color: textSecColor)),
            Text("Complete suas metas para ganhar troféus!", style: TextStyle(color: textSecColor.withOpacity(0.7), fontSize: 12)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: metas.length,
      itemBuilder: (context, index) {
        final meta = metas[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark 
                  ? [const Color(0xFF2C2C2E), const Color(0xFF3D3D40)] 
                  : [Colors.white, Colors.grey[100]!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: isDark ? [
              BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 2))
            ] : [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))
            ],
            border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.3), width: 1), // Borda dourada
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD700).withOpacity(0.2), // Fundo dourado suave
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.emoji_events, color: Color(0xFFFFD700), size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meta.titulo,
                      style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Conquista Desbloqueada!',
                      style: TextStyle(color: const Color(0xFFFFD700), fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Alvo atingido: ${meta.valorAlvo}',
                      style: TextStyle(color: textSecColor, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActivityCard(Atividade atividade, Color surfaceColor, Color primaryColor, Color textColor, Color textSecColor, bool isDark) {
    final iconData = atividade.tipo == TipoAtividade.corrida 
        ? Icons.directions_run 
        : (atividade.tipo == TipoAtividade.ciclismo ? Icons.directions_bike : Icons.directions_walk);
    
    final hora = atividade.dataInicio.hour;
    String periodo = (hora >= 5 && hora < 12) ? 'Matinal' : (hora >= 12 && hora < 18 ? 'da Tarde' : 'Noturna');
    final title = '${atividade.tipo.nome} $periodo';
    final stats = '${(atividade.distanciaPercorridaMetros / 1000).toStringAsFixed(2)} km · ${atividade.duracao.inMinutes} min';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: isDark ? [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 2))
        ] : [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(iconData, color: primaryColor, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          atividade.tipo.nome,
                          style: TextStyle(color: primaryColor, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      stats,
                      style: TextStyle(color: textSecColor, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('dd/MM/yyyy HH:mm').format(atividade.dataInicio),
                      style: TextStyle(color: textSecColor.withOpacity(0.7), fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                height: 60,
                width: 60,
                decoration: BoxDecoration(
                  color: textSecColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.map, color: textSecColor),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: textSecColor.withOpacity(0.1), height: 1),
          const SizedBox(height: 8),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(Icons.share, size: 20, color: textSecColor),
                onPressed: () {
                  Share.share('Confira minha atividade: $title - $stats');
                },
              ),
              
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Text(
                      'Ver Detalhes',
                      style: TextStyle(color: primaryColor, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_forward, size: 14, color: primaryColor),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;
  final Color _backgroundColor;

  _SliverAppBarDelegate(this._tabBar, this._backgroundColor);

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: _backgroundColor,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
