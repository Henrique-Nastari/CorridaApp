import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'src/compartilhado/apresentacao/temas/app_colors.dart';
import 'src/funcionalidades/autenticacao/apresentacao/telas/tela_login.dart';
import 'src/funcionalidades/autenticacao/apresentacao/viewmodels/auth_view_model.dart';
import 'src/funcionalidades/autenticacao/dados/repositorios/firebase_auth_repository.dart';
import 'src/funcionalidades/autenticacao/dominio/repositorios/i_auth_repository.dart';
import 'src/funcionalidades/dashboard/apresentacao/telas/tela_dashboard.dart';
import 'src/funcionalidades/dashboard/apresentacao/viewmodels/dashboard_view_model.dart';
import 'src/funcionalidades/desafios/apresentacao/viewmodels/metas_view_model.dart';
import 'src/funcionalidades/desafios/dados/repositorios/firebase_meta_repository.dart';
import 'src/funcionalidades/desafios/dominio/repositorios/i_meta_repository.dart';
import 'src/funcionalidades/perfil/apresentacao/viewmodels/perfil_view_model.dart';
import 'src/funcionalidades/perfil/dados/repositorios/firebase_perfil_repository.dart';
import 'src/funcionalidades/perfil/dominio/repositorios/i_perfil_repository.dart';
import 'src/funcionalidades/rastreamento/apresentacao/viewmodels/rastreamento_view_model.dart';
import 'src/funcionalidades/rastreamento/dados/repositorios/firebase_atividade_repository.dart';
import 'src/funcionalidades/rastreamento/dominio/repositorios/i_atividade_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp();
  await initializeDateFormatting('pt_BR', null);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // --- REPOSITÓRIOS (Camada de Dados) ---
        Provider<IAuthRepository>(
          create: (_) => FirebaseAuthRepository(),
        ),
        Provider<IAtividadeRepository>(
          create: (_) => FirebaseAtividadeRepository(),
        ),
        Provider<IMetaRepository>(
          create: (_) => FirebaseMetaRepository(),
        ),
        Provider<IPerfilRepository>(
          create: (_) => FirebasePerfilRepository(),
        ),

        // --- VIEWMODELS (Camada de Apresentação) ---
        ChangeNotifierProvider(
          create: (context) => AuthViewModel(
            context.read<IAuthRepository>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => RastreamentoViewModel(
            context.read<IAtividadeRepository>(),
            context.read<IMetaRepository>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => DashboardViewModel(
            context.read<IAtividadeRepository>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => MetasViewModel(
            context.read<IMetaRepository>(),
          ),
        ),
        // CORREÇÃO: Injeção dos 3 repositórios necessários para o PerfilViewModel
        ChangeNotifierProvider(
          create: (context) => PerfilViewModel(
            context.read<IAtividadeRepository>(),
            context.read<IPerfilRepository>(),
            context.read<IMetaRepository>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'App de Corrida',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.system,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.light,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primaryGreen,
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: AppColors.backgroundLight,
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.backgroundLight,
            foregroundColor: Colors.black,
            elevation: 0,
          ),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.neonCyan,
            brightness: Brightness.dark,
          ),
          scaffoldBackgroundColor: Colors.black,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
        ),
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();
    
    if (authViewModel.usuario != null) {
      return const TelaDashboard();
    }
    
    return const TelaLogin();
  }
}
