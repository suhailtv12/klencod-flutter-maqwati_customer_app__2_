import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'providers/app_state.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: SupabaseConfig.projectUrl,
    anonKey: SupabaseConfig.anonKey,
  );
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState()..initializeData(),
      child: const MaqwatiCustomerApp(),
    ),
  );
}

class MaqwatiCustomerApp extends StatelessWidget {
  const MaqwatiCustomerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return MaterialApp(
      title: state.settings.appName,
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: state.primaryColor,
        textTheme: GoogleFonts.cairoTextTheme(),
        scaffoldBackgroundColor: const Color(0xFFF6F8F7),
      ),
      home: state.isLoggedIn
          ? const HomeShell()
          : LoginScreen(
              appName: state.settings.appName,
              logoUrl: state.settings.logoUrl,
              primaryColor: state.primaryColor,
              onLoginSuccess: () => state.fetchProfileAndOrders(),
            ),
    );
  }
}