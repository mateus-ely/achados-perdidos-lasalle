import 'package:material_ui/material_ui.dart';

import '../dados/banco.dart';
import '../widgets/logo.dart';
import 'inicio_tela.dart';
import 'login_tela.dart';

/// Tela A1: verifica se há sessão salva e decide para onde ir.
class AberturaTela extends StatefulWidget {
  const AberturaTela({super.key});

  @override
  State<AberturaTela> createState() => _AberturaTelaState();
}

class _AberturaTelaState extends State<AberturaTela> {
  @override
  void initState() {
    super.initState();
    _verificar();
  }

  Future<void> _verificar() async {
    final usuario = await Banco.instancia.verificarSessao();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => usuario != null ? const InicioTela() : const LoginTela(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Logo(tamanhoIcone: 64),
            SizedBox(height: 32),
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Verificando sessão...', style: TextStyle(color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}
