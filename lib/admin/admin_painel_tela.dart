import 'package:material_ui/material_ui.dart';

import '../tema.dart';
import 'admin_banco.dart';
import 'admin_login_tela.dart';
import 'secao_acessos.dart';
import 'secao_itens.dart';
import 'secao_usuarios.dart';

/// Painel do administrador: menu lateral + conteúdo.
class AdminPainelTela extends StatefulWidget {
  const AdminPainelTela({super.key});

  @override
  State<AdminPainelTela> createState() => _AdminPainelTelaState();
}

class _AdminPainelTelaState extends State<AdminPainelTela> {
  int _secao = 0;

  static const _titulos = ['Histórico de acessos', 'Usuários', 'Itens publicados'];

  Future<void> _sair() async {
    await AdminBanco.instancia.sair();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const AdminLoginTela()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final admin = AdminBanco.instancia.admin;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      body: Row(
        children: [
          // ---------- menu lateral ----------
          Container(
            width: 230,
            color: const Color(0xFF1F2A6B),
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Row(children: [
                  Icon(Icons.inventory_2_outlined, color: Colors.white),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text('Achados e Perdidos',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  ),
                ]),
                const Padding(
                  padding: EdgeInsets.only(left: 32, top: 2),
                  child: Text('Administração', style: TextStyle(color: Colors.white70, fontSize: 12)),
                ),
                const SizedBox(height: 28),
                _itemMenu(0, Icons.history, 'Acessos'),
                _itemMenu(1, Icons.people_outline, 'Usuários'),
                _itemMenu(2, Icons.inventory_outlined, 'Itens'),
                const Spacer(),
                Text(admin?.nomeCurto ?? '',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
                Text(admin?.email ?? '',
                    style: const TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _sair,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white38),
                    minimumSize: const Size.fromHeight(40),
                  ),
                  icon: const Icon(Icons.logout, size: 18),
                  label: const Text('Sair'),
                ),
              ],
            ),
          ),
          // ---------- conteúdo ----------
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 24, 28, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(_titulos[_secao],
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  Expanded(
                    child: switch (_secao) {
                      0 => const SecaoAcessos(),
                      1 => const SecaoUsuarios(),
                      _ => const SecaoItens(),
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemMenu(int indice, IconData icone, String texto) {
    final ativo = _secao == indice;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: ativo ? Colors.white.withValues(alpha: 0.14) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => setState(() => _secao = indice),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(children: [
              Icon(icone, color: ativo ? Colors.white : Colors.white70, size: 20),
              const SizedBox(width: 10),
              Text(texto,
                  style: TextStyle(
                      color: ativo ? Colors.white : Colors.white70,
                      fontWeight: ativo ? FontWeight.w600 : FontWeight.w400)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Cartão branco usado nas seções (filtros, tabelas, resumos).
class CaixaBranca extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const CaixaBranca({super.key, required this.child, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E2E2)),
      ),
      child: child,
    );
  }
}

/// Número grande com legenda (resumo do topo).
class CartaoResumo extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData icone;
  const CartaoResumo({super.key, required this.titulo, required this.valor, required this.icone});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: CaixaBranca(
        child: Row(children: [
          CircleAvatar(
            backgroundColor: Cores.azulClaro,
            child: Icon(icone, color: Cores.azulTexto),
          ),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(valor, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            Text(titulo, style: const TextStyle(color: Colors.black54, fontSize: 13)),
          ]),
        ]),
      ),
    );
  }
}

/// Tabela com rolagem nas duas direções.
class TabelaRolavel extends StatelessWidget {
  final DataTable tabela;
  const TabelaRolavel({super.key, required this.tabela});

  @override
  Widget build(BuildContext context) {
    return CaixaBranca(
      padding: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: c.maxWidth),
              child: tabela,
            ),
          ),
        ),
      ),
    );
  }
}
