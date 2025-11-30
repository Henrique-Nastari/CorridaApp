import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../compartilhado/apresentacao/temas/app_colors.dart';
import '../viewmodels/auth_view_model.dart';

class TelaCadastro extends StatefulWidget {
  const TelaCadastro({super.key});

  @override
  State<TelaCadastro> createState() => _TelaCadastroState();
}

class _TelaCadastroState extends State<TelaCadastro> {
  final _nomeController = TextEditingController(); 
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _confirmarSenhaController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Imagem de Fundo
          Positioned.fill(
            child: Image.network(
              'https://lh3.googleusercontent.com/aida-public/AB6AXuAUO87G2nD933XtsiJeIFcOxMGzAEHouOMFSCOEOuzeQ9itbfYM28y4lRa_4hdvcqLH-iaM6iHTJUh6r-IzhNBoyQ_Mxo57DOVdQn2c6WTv2L-Y56bT9XqkapclLowovLG6qtqOWINt_s8zCaOmiImYCSDfGIVPh0gpsSnAaY3sNfiYCJ_C9nXQMIjWxZEPobH836DtCkqobFYiUBWcYRT_n5jT3mUh8acqUWYIwNXDZXXBuLLjO9i70aMHh_AwVknO3FFj9VG1GPTm',
              fit: BoxFit.cover,
            ),
          ),

          // 2. Máscara Escura e Blur
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: Container(
                color: Colors.black.withOpacity(0.5),
              ),
            ),
          ),

          // 3. Conteúdo Principal
          SafeArea(
            child: Column(
              children: [
                // Header (Botão Voltar)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      borderRadius: BorderRadius.circular(50),
                      child: Container(
                        height: 48,
                        width: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.1),
                        ),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: const Center(
                            child: Icon(
                              Icons.arrow_back_ios_new,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Área Rolável
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Títulos
                            const Text(
                              'Criar sua Conta',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Junte-se a nós para monitorar sua jornada.',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[300],
                              ),
                            ),
                            const SizedBox(height: 32),

                            // Formulário
                            _buildGlassTextField(
                              controller: _nomeController,
                              hint: 'Nome completo',
                              icon: Icons.person_outline,
                              validator: (v) => v == null || v.isEmpty ? 'Informe seu nome' : null,
                            ),
                            const SizedBox(height: 16),
                            _buildGlassTextField(
                              controller: _emailController,
                              hint: 'seuemail@exemplo.com',
                              icon: Icons.email_outlined,
                              validator: (v) => v == null || v.isEmpty ? 'Informe seu e-mail' : null,
                            ),
                            const SizedBox(height: 16),
                            _buildGlassTextField(
                              controller: _senhaController,
                              hint: 'Crie uma senha forte',
                              icon: Icons.lock_outline,
                              obscureText: true,
                              validator: (v) => (v == null || v.length < 6) ? 'Mínimo 6 caracteres' : null,
                            ),
                            const SizedBox(height: 16),
                            _buildGlassTextField(
                              controller: _confirmarSenhaController,
                              hint: 'Confirme sua senha',
                              icon: Icons.lock_outline,
                              obscureText: true,
                              validator: (v) => v != _senhaController.text ? 'Senhas não conferem' : null,
                            ),

                            const SizedBox(height: 24),

                            if (authViewModel.erro != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 16.0),
                                child: Center(
                                  child: Text(
                                    authViewModel.erro!,
                                    style: const TextStyle(color: Colors.redAccent),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),

                            // Botão Criar Conta (Glow Cyan)
                            Container(
                              width: double.infinity,
                              height: 56,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.neonCyan.withOpacity(0.35),
                                    blurRadius: 20,
                                    spreadRadius: 0,
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                onPressed: authViewModel.carregando
                                    ? null
                                    : () async {
                                        if (_formKey.currentState!.validate()) {
                                          // CORREÇÃO: Agora passamos o nome digitado
                                          final sucesso = await authViewModel.cadastrar(
                                            _emailController.text,
                                            _senhaController.text,
                                            _nomeController.text, // Nome agora é passado
                                          );
                                          
                                          // Se o cadastro der certo, o AuthWrapper cuida do redirecionamento
                                          // O Navigator.pop aqui é redundante se o usuário for logado automaticamente, 
                                          // mas vamos manter para garantir que saia da tela de cadastro.
                                          if (sucesso && mounted) {
                                            Navigator.of(context).pop();
                                          }
                                        }
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.neonCyan, 
                                  foregroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  elevation: 0,
                                ),
                                child: authViewModel.carregando
                                    ? const CircularProgressIndicator(color: Colors.black)
                                    : const Text(
                                        'Criar Conta',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ),

                            const SizedBox(height: 24),

                            // Footer (Termos)
                            Center(
                              child: RichText(
                                textAlign: TextAlign.center,
                                text: TextSpan(
                                  style: TextStyle(
                                    color: Colors.grey[300],
                                    fontSize: 12,
                                    fontFamily: 'Poppins', 
                                  ),
                                  children: [
                                    const TextSpan(text: 'Ao criar sua conta, você concorda com nossos\n'),
                                    TextSpan(
                                      text: 'Termos de Uso',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w500,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                    const TextSpan(text: ' e '),
                                    TextSpan(
                                      text: 'Política de Privacidade',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w500,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                    const TextSpan(text: '.'),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassTextField({
    required TextEditingController controller,
    required String hint,
    IconData? icon,
    bool obscureText = false,
    String? Function(String?)? validator,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12), 
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: TextFormField(
          controller: controller,
          obscureText: obscureText,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400]), 
            filled: true,
            fillColor: Colors.white.withOpacity(0.05), 
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), 
            border: InputBorder.none, 
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.1)), 
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: AppColors.neonCyan.withOpacity(0.8), 
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.redAccent),
            ),
            prefixIcon: icon != null ? Icon(icon, color: Colors.grey[400], size: 20) : null,
          ),
          validator: validator,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _senhaController.dispose();
    _confirmarSenhaController.dispose();
    super.dispose();
  }
}
