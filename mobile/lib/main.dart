import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/local/item_local_datasource.dart';
import 'data/datasources/local/session_storage.dart';
import 'data/datasources/remote/auth_remote_datasource.dart';
import 'data/datasources/remote/item_remote_datasource.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/item_repository.dart';
import 'services/connectivity_service.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/item_viewmodel.dart';
import 'views/screens/home_shell.dart';
import 'views/screens/login_screen.dart';
import 'views/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ItemLocalDataSource.init(); 

  final apiClient = ApiClient();
  final authRepository = AuthRepository(
    AuthRemoteDataSource(apiClient),
    SessionStorage(),
    apiClient,
  );
  final itemRepository = ItemRepository(
    ItemRemoteDataSource(apiClient),
    ItemLocalDataSource(),
  );
  final connectivity = ConnectivityService();
  final authViewModel = AuthViewModel(authRepository);
  final itemViewModel = ItemViewModel(itemRepository, connectivity);

  apiClient.onUnauthorized = () {
    authViewModel.logout(sessionExpired: true);
  };

  authViewModel.restoreSession();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: connectivity),
        ChangeNotifierProvider.value(value: authViewModel),
        ChangeNotifierProvider.value(value: itemViewModel),
      ],
      child: const PantryPalApp(),
    ),
  );
}

class PantryPalApp extends StatelessWidget {
  const PantryPalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PantryPal',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.watch<AuthViewModel>().status;
    switch (status) {
      case AuthStatus.unknown:
        return const SplashScreen();
      case AuthStatus.authenticated:
        return const HomeShell();
      case AuthStatus.unauthenticated:
        return const LoginScreen();
    }
  }
}
