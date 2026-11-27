import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'telas/abertura_tela.dart';
import 'tema.dart';

Future<void> main() async {
  // Liga o Firebase antes de abrir a primeira tela.
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const AchadosPerdidosApp());
}

class AchadosPerdidosApp extends StatelessWidget {
  const AchadosPerdidosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Achados e Perdidos',
      debugShowCheckedModeBanner: false,
      theme: temaApp(),
      home: const AberturaTela(),
    );
  }
}
