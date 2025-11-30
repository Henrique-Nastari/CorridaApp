import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../compartilhado/apresentacao/temas/app_colors.dart';
import '../../dominio/entidades/meta.dart';
import '../viewmodels/metas_view_model.dart';

class TelaMetas extends StatefulWidget {
  const TelaMetas({super.key});

  @override
  State<TelaMetas> createState() => _TelaMetasState();
}

class _TelaMetasState extends State<TelaMetas> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MetasViewModel>().carregarMetas();
    });
  }

  @override
  Widget build(BuildContext context) {
    final metasViewModel = context.watch<MetasViewModel>();
    
    final bgColor = AppColors.background(context);
    final surfaceColor = AppColors.surface(context);
    final textColor = AppColors.textPrimary(context);
    final textSecColor = AppColors.textSecondary(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Minhas Metas', // Renomeado para ser mais específico
          style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
        ),
        centerTitle: true,
        iconTheme: IconThemeData(color: textColor),
      ),
      body: Stack(
        children: [
          // Fundo
          Positioned.fill(
            child: Container(
              color: bgColor,
            ),
          ),
          
          // Lista de Metas
          metasViewModel.carregando
              ? const Center(child: CircularProgressIndicator())
              : metasViewModel.metasAtivas.isEmpty // Alterado de 'metas' para 'metasAtivas'
                  ? _buildEmptyState(textColor, textSecColor)
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                      itemCount: metasViewModel.metasAtivas.length, // Alterado de 'metas' para 'metasAtivas'
                      itemBuilder: (context, index) {
                        final meta = metasViewModel.metasAtivas[index]; // Alterado de 'metas' para 'metasAtivas'
                        return _buildMetaCard(meta, metasViewModel, surfaceColor, textColor, textSecColor, isDark);
                      },
                    ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarDialogCriarOuEditarMeta(context),
        backgroundColor: AppColors.neonCyan,
        label: const Text('Nova Meta', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }

  Widget _buildEmptyState(Color textColor, Color textSecColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.emoji_events_outlined, size: 80, color: textSecColor.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(
            'Nenhuma meta ativa',
            style: TextStyle(color: textColor.withOpacity(0.8), fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            'Crie um desafio para se motivar!',
            style: TextStyle(color: textSecColor, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaCard(Meta meta, MetasViewModel viewModel, Color surfaceColor, Color textColor, Color textSecColor, bool isDark) {
    Color corProgresso;
    IconData icone;

    switch (meta.tipo) {
      case TipoMeta.distancia:
        corProgresso = const Color(0xFF67E8F9); // Cyan
        icone = Icons.straighten;
        break;
      case TipoMeta.calorias:
        corProgresso = const Color(0xFFF9A8D4); // Pink
        icone = Icons.local_fire_department;
        break;
      case TipoMeta.tempo:
        corProgresso = const Color(0xFF34C759); // Green
        icone = Icons.timer;
        break;
    }

    return Dismissible(
      key: Key(meta.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text("Excluir Meta?"),
              content: const Text("Tem certeza que deseja excluir este desafio?"),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text("CANCELAR"),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                  child: const Text("EXCLUIR"),
                ),
              ],
            );
          },
        );
      },
      onDismissed: (_) => viewModel.excluirMeta(meta.id),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.redAccent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: GestureDetector(
        // Removemos o onTap aqui para evitar conflito, a edição é só pelo botão de lápis
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: isDark ? null : [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))
            ],
            border: isDark ? Border.all(color: Colors.white.withOpacity(0.05)) : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: corProgresso.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(icone, color: corProgresso, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            meta.titulo,
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'Até ${DateFormat('dd/MM').format(meta.dataFim)}',
                            style: TextStyle(color: textSecColor, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    icon: Icon(Icons.edit, color: textSecColor, size: 20),
                    onPressed: () => _mostrarDialogCriarOuEditarMeta(context, meta: meta),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${(meta.progressoPercentual * 100).toStringAsFixed(0)}%',
                    style: TextStyle(
                      color: corProgresso,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '${meta.valorAtual.toStringAsFixed(1)} / ${meta.valorAlvo.toStringAsFixed(1)}',
                    style: TextStyle(color: textSecColor, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: meta.progressoPercentual,
                  backgroundColor: textSecColor.withOpacity(0.1),
                  color: corProgresso,
                  minHeight: 8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _mostrarDialogCriarOuEditarMeta(BuildContext context, {Meta? meta}) {
    final isEditing = meta != null;
    final tituloController = TextEditingController(text: meta?.titulo);
    final valorController = TextEditingController(text: meta?.valorAlvo.toString());
    
    TipoMeta tipoSelecionado = meta?.tipo ?? TipoMeta.distancia;
    DateTime dataFimSelecionada = meta?.dataFim ?? DateTime.now().add(const Duration(days: 7));
    
    final surfaceColor = AppColors.surface(context);
    final textColor = AppColors.textPrimary(context);
    final textSecColor = AppColors.textSecondary(context);
    final inputFill = Theme.of(context).brightness == Brightness.dark 
        ? Colors.white.withOpacity(0.05) 
        : Colors.grey.withOpacity(0.1);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEditing ? 'Editar Meta' : 'Nova Meta', // Ajustado texto
                    style: TextStyle(color: textColor, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: tituloController,
                    style: TextStyle(color: textColor),
                    decoration: InputDecoration(
                      labelText: 'Título da Meta',
                      labelStyle: TextStyle(color: textSecColor),
                      filled: true,
                      fillColor: inputFill,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<TipoMeta>(
                    value: tipoSelecionado,
                    dropdownColor: surfaceColor,
                    style: TextStyle(color: textColor),
                    decoration: InputDecoration(
                      labelText: 'Tipo',
                      labelStyle: TextStyle(color: textSecColor),
                      filled: true,
                      fillColor: inputFill,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: TipoMeta.values.map((tipo) {
                      return DropdownMenuItem(
                        value: tipo,
                        child: Text(tipo.name.toUpperCase(), style: TextStyle(color: textColor)),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => tipoSelecionado = val!),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: valorController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: textColor),
                    decoration: InputDecoration(
                      labelText: 'Valor Alvo (km, kcal ou min)',
                      labelStyle: TextStyle(color: textSecColor),
                      filled: true,
                      fillColor: inputFill,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        final titulo = tituloController.text;
                        final valor = double.tryParse(valorController.text);

                        if (titulo.isNotEmpty && valor != null && valor > 0) {
                          if (isEditing) {
                            context.read<MetasViewModel>().editarMeta(
                                  meta,
                                  titulo: titulo,
                                  tipo: tipoSelecionado,
                                  valorAlvo: valor,
                                  dataFim: dataFimSelecionada,
                                );
                          } else {
                            context.read<MetasViewModel>().criarMeta(
                                  titulo: titulo,
                                  tipo: tipoSelecionado,
                                  valorAlvo: valor,
                                  dataFim: dataFimSelecionada,
                                );
                          }
                          Navigator.pop(context);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.neonCyan,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text(isEditing ? 'SALVAR ALTERAÇÕES' : 'CRIAR META', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
