import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

// Archivo generado con `flutterfire configure` (no se sube al repositorio).
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/tareas_screen.dart';
import 'services/auth_service.dart';
import 'services/conectividad_service.dart';
import 'services/tarea_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Caché local de Firestore: permite leer y guardar tareas sin conexión y
  // recuperarlas al cerrar y abrir la app. Al volver la red, Firestore
  // sincroniza automáticamente las escrituras pendientes.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  runApp(AgendaApp(
    auth: AuthService(),
    tareas: TareaService(),
    conectividad: ConectividadService(),
  ));
}

class AgendaApp extends StatelessWidget {
  const AgendaApp({
    super.key,
    required this.auth,
    required this.tareas,
    required this.conectividad,
  });

  final AuthService auth;
  final TareaService tareas;
  final ConectividadService conectividad;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Agenda académica',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF0F766E),
        useMaterial3: true,
      ),
      locale: const Locale('es'),
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // La sesión se conserva en el dispositivo: si el usuario ya inició
      // sesión, al reabrir la app (incluso sin internet) entra directo.
      home: StreamBuilder<User?>(
        stream: auth.cambiosDeSesion,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final usuario = snap.data;
          if (usuario == null) {
            return LoginScreen(auth: auth, conectividad: conectividad);
          }
          return TareasScreen(
            // La key fuerza a reconstruir la pantalla al cambiar de cuenta.
            key: ValueKey(usuario.uid),
            usuario: usuario,
            auth: auth,
            servicio: tareas,
            conectividad: conectividad,
          );
        },
      ),
    );
  }
}
