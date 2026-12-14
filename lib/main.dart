import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/menu_provider.dart';
import 'providers/nav_controller.dart';
import 'screens/auth_screen.dart';
import 'screens/main_shell.dart';
import 'services/api_client.dart';
import 'services/cafe_api.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(BrewCafeApp(prefs: prefs));
}

class BrewCafeApp extends StatefulWidget {
  final SharedPreferences prefs;
  const BrewCafeApp({super.key, required this.prefs});

  @override
  State<BrewCafeApp> createState() => _BrewCafeAppState();
}

class _BrewCafeAppState extends State<BrewCafeApp> {
  // Created once so hot reload keeps the logged-in client.
  final ApiClient client = ApiClient();
  late final CafeApi api = CafeApi(client);

  @override
  Widget build(BuildContext context) {
    final prefs = widget.prefs;
    return MultiProvider(
      providers: [
        Provider<CafeApi>.value(value: api),
        ChangeNotifierProvider(create: (_) => AuthProvider(api, client, prefs)..init()),
        ChangeNotifierProvider(create: (_) => CartProvider(api)),
        ChangeNotifierProvider(create: (_) => MenuProvider(api)),
        ChangeNotifierProvider(create: (_) => NavController()),
      ],
      child: MaterialApp(
        title: 'Brew Café',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final status = context.select<AuthProvider, AuthStatus>((a) => a.status);
    switch (status) {
      case AuthStatus.unknown:
        return const Scaffold(
            body: Center(child: CircularProgressIndicator(color: AppColors.primary)));
      case AuthStatus.signedOut:
        return const AuthScreen();
      case AuthStatus.signedIn:
        // Fresh MainShell per login so menu/cart reload for the new user.
        return const MainShell();
    }
  }
}
