import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/auth/auth_provider.dart';
import 'package:huellitas_match/features/bienvenida/splash_screen.dart';
import 'package:huellitas_match/features/encuesta/encuesta_provider.dart';
import 'package:huellitas_match/features/favoritos/favoritos_provider.dart';
import 'package:huellitas_match/features/catalogo/catalogo_integrado_screen.dart';
import 'package:huellitas_match/core/theme/catalogo_theme.dart';
import 'package:huellitas_match/firebase_options.dart';
import 'package:huellitas_match/repositories/mascota_repository.dart';
import 'package:huellitas_match/features/auth/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final usarFirestore = !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.windows);

  if (usarFirestore) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  runApp(
    MyApp(
      repositorio: MascotaRepository(
        firestore: usarFirestore ? FirebaseFirestore.instance : null,
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.repositorio = const MascotaRepository()});

  final MascotaRepository repositorio;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => EncuestaProvider()),
        ChangeNotifierProvider(create: (_) => FavoritosProvider()),
      ],
      child: MaterialApp(
        title: 'Huellitas Match',
        debugShowCheckedModeBanner: false,
        theme: buildCatalogoTheme(),
        routes: {
          '/login': (_) => const LoginScreen(),
          '/catalogo': (_) => CatalogoIntegradoScreen(repositorio: repositorio),
        },
        builder: (context, child) => ColoredBox(
          color: CatalogoColors.fondo,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: child!,
            ),
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
