import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../compartilhado/apresentacao/temas/app_colors.dart';
import '../../dominio/entidades/perfil_usuario.dart';
import '../viewmodels/perfil_view_model.dart';
import '../../../autenticacao/apresentacao/viewmodels/auth_view_model.dart'; // Importar AuthViewModel

class TelaEditarPerfil extends StatefulWidget {
  const TelaEditarPerfil({super.key});

  @override
  State<TelaEditarPerfil> createState() => _TelaEditarPerfilState();
}

class _TelaEditarPerfilState extends State<TelaEditarPerfil> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nomeController;
  late TextEditingController _pesoController;
  late TextEditingController _alturaController;
  late TextEditingController _dataNascimentoController;
  
  DateTime? _dataNascimentoSelecionada;
  Sexo? _sexoSelecionado;

  @override
  void initState() {
    super.initState();
    final perfil = context.read<PerfilViewModel>().perfil;
    
    _nomeController = TextEditingController(text: perfil?.nome ?? '');
    _pesoController = TextEditingController(text: perfil?.peso.toString() ?? '');
    _alturaController = TextEditingController(text: perfil?.altura.toString() ?? '');
    
    _dataNascimentoSelecionada = perfil?.dataNascimento;
    _dataNascimentoController = TextEditingController(
      text: _dataNascimentoSelecionada != null 
          ? DateFormat('dd/MM/yyyy').format(_dataNascimentoSelecionada!) 
          : ''
    );
    
    _sexoSelecionado = perfil?.sexo;
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _pesoController.dispose();
    _alturaController.dispose();
    _dataNascimentoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final perfilViewModel = context.watch<PerfilViewModel>();
    final perfil = perfilViewModel.perfil;
    
    final bgColor = AppColors.background(context);
    final textColor = AppColors.textPrimary(context);
    final textSecColor = AppColors.textSecondary(context);
    final inputFill = Theme.of(context).brightness == Brightness.dark 
        ? Colors.white.withOpacity(0.05) 
        : Colors.grey.withOpacity(0.1);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Text('Editar Perfil', style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        centerTitle: true,
        iconTheme: IconThemeData(color: textColor),
      ),
      body: perfilViewModel.carregando
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Foto de Perfil
                    GestureDetector(
                      onTap: () async {
                        await perfilViewModel.atualizarFotoPerfil();
                        // Recarrega o Auth após atualizar a foto
                        if (mounted) {
                          context.read<AuthViewModel>().recarregarUsuario();
                        }
                      },
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            height: 120,
                            width: 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.neonCyan, width: 2),
                              image: DecorationImage(
                                image: NetworkImage(perfil?.fotoUrl ?? 'https://i.pravatar.cc/150?img=11'),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.neonCyan,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt, size: 20, color: Colors.black),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    _buildTextField(
                      controller: _nomeController,
                      label: 'Nome Completo',
                      textColor: textColor,
                      labelColor: textSecColor,
                      fillColor: inputFill,
                      icon: Icons.person_outline,
                      validator: (v) => v == null || v.isEmpty ? 'Informe seu nome' : null,
                    ),
                    const SizedBox(height: 16),
                    
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _pesoController,
                            label: 'Peso (kg)',
                            textColor: textColor,
                            labelColor: textSecColor,
                            fillColor: inputFill,
                            icon: Icons.monitor_weight_outlined,
                            keyboardType: TextInputType.number,
                            validator: (v) => double.tryParse(v ?? '') == null ? 'Inválido' : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildTextField(
                            controller: _alturaController,
                            label: 'Altura (m)',
                            textColor: textColor,
                            labelColor: textSecColor,
                            fillColor: inputFill,
                            icon: Icons.height,
                            keyboardType: TextInputType.number,
                            validator: (v) => double.tryParse(v ?? '') == null ? 'Inválido' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Data de Nascimento
                    GestureDetector(
                      onTap: _selecionarData,
                      child: AbsorbPointer(
                        child: _buildTextField(
                          controller: _dataNascimentoController,
                          label: 'Data de Nascimento',
                          textColor: textColor,
                          labelColor: textSecColor,
                          fillColor: inputFill,
                          icon: Icons.calendar_today,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Sexo
                    DropdownButtonFormField<Sexo>(
                      value: _sexoSelecionado,
                      dropdownColor: AppColors.surface(context),
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        labelText: 'Sexo',
                        labelStyle: TextStyle(color: textSecColor),
                        prefixIcon: Icon(Icons.people_outline, color: textSecColor),
                        filled: true,
                        fillColor: inputFill,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.neonCyan, width: 2),
                        ),
                      ),
                      items: Sexo.values.map((sexo) {
                        return DropdownMenuItem(
                          value: sexo,
                          child: Text(sexo.name.toUpperCase()),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _sexoSelecionado = val),
                    ),
                    
                    const SizedBox(height: 40),
                    
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _salvarPerfil,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.neonCyan,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: const Text('SALVAR ALTERAÇÕES', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required Color textColor,
    required Color labelColor,
    required Color fillColor,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      style: TextStyle(color: textColor),
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: labelColor),
        prefixIcon: Icon(icon, color: labelColor),
        filled: true,
        fillColor: fillColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.neonCyan, width: 2),
        ),
      ),
      validator: validator,
    );
  }

  Future<void> _selecionarData() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dataNascimentoSelecionada ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppColors.neonCyan,
              onPrimary: Colors.black,
              surface: const Color(0xFF2C2C2E),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null) {
      setState(() {
        _dataNascimentoSelecionada = picked;
        _dataNascimentoController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  void _salvarPerfil() async {
    if (_formKey.currentState!.validate()) {
      final nome = _nomeController.text;
      final peso = double.tryParse(_pesoController.text) ?? 0.0;
      final altura = double.tryParse(_alturaController.text) ?? 0.0;

      await context.read<PerfilViewModel>().salvarPerfil(
        nome: nome,
        peso: peso,
        altura: altura,
        dataNascimento: _dataNascimentoSelecionada,
        sexo: _sexoSelecionado,
      );

      if (mounted) {
        // FORÇA A ATUALIZAÇÃO DO DASHBOARD (AUTH)
        await context.read<AuthViewModel>().recarregarUsuario();
        
        Navigator.pop(context);
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Perfil atualizado com sucesso!')),
        );
      }
    }
  }
}
