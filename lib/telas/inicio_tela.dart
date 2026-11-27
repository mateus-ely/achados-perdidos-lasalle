import 'package:material_ui/material_ui.dart';

import '../dados/banco.dart';
import '../tema.dart';
import 'feed_tela.dart';
import 'novo_item_tela.dart';
import 'perfil_tela.dart';

/// Estrutura principal depois do login: Início (feed) e Perfil,
/// com o botão "+" no meio da barra de baixo.
///
/// Também observa o "ciclo de vida" do app para o log de acesso:
/// fechou/minimizou -> fecha o log; voltou -> abre um novo.
class InicioTela extends StatefulWidget {
  const InicioTela({super.key});

  @override
  State<InicioTela> createState() => _InicioTelaState();
}

class _InicioTelaState extends State<InicioTela> with WidgetsBindingObserver {
  int _aba = 0; // 0 = Início, 1 = Perfil

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final banco = Banco.instancia;
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      banco.appFechado();
    } else if (state == AppLifecycleState.resumed) {
      banco.appVoltou();
    }
  }

  Future<void> _novoItem() async {
    final publicou = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const NovoItemTela()),
    );
    if (publicou == true && mounted) {
      setState(() => _aba = 0);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Item publicado.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _aba,
          children: const [FeedTela(), PerfilTela()],
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        height: 68,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              tooltip: 'Início',
              icon: Icon(_aba == 0 ? Icons.home : Icons.home_outlined,
                  color: _aba == 0 ? Cores.azul : Colors.black54),
              onPressed: () => setState(() => _aba = 0),
            ),
            SizedBox(
              width: 56,
              height: 44,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(56, 44),
                ),
                onPressed: _novoItem,
                child: const Icon(Icons.add),
              ),
            ),
            IconButton(
              tooltip: 'Perfil',
              icon: Icon(_aba == 1 ? Icons.person : Icons.person_outline,
                  color: _aba == 1 ? Cores.azul : Colors.black54),
              onPressed: () => setState(() => _aba = 1),
            ),
          ],
        ),
      ),
    );
  }
}
