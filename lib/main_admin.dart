import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'admin/admin_banco.dart';
import 'admin/admin_login_tela.dart';
import 'admin/admin_painel_tela.dart';
import 'firebase_options.dart';
import 'tema.dart';

/// Porta de entrada da ÁREA DO ADMINISTRADOR (página web para desktop).
///
/// Rodar:  flutter run -d chrome -t lib/main_admin.dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Admin · Achados e Perdidos',
      debugShowCheckedModeBanner: false,
      theme: temaApp(),
      home: FutureBuilder<bool>(
        future: AdminBanco.instancia.verificarSessao(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          return snap.data! ? const AdminPainelTela() : const AdminLoginTela();
        },
      ),
    );
  }
}
