import 'package:material_ui/material_ui.dart';

import '../dados/banco.dart';
import '../tema.dart';
import '../util/formatar.dart';
import '../widgets/item_card.dart';
import 'detalhes_tela.dart';
import 'login_tela.dart';

/// Tela A5 / Tela 6: Perfil, com último acesso, anúncios e Sair.
class PerfilTela extends StatelessWidget {
  const PerfilTela({super.key});

  Future<void> _sair(BuildContext context) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sair'),
        content: const Text('Deseja sair da sua conta?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Cores.vermelho),
            child: const Text('Sair'),
          ),
        ],
      ),
    );
    if (confirmou != true || !context.mounted) return;
    await Banco.instancia.sair();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginTela()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final banco = Banco.instancia;
    return ListenableBuilder(
      listenable: banco,
      builder: (context, _) {
        final usuario = banco.usuarioAtual;
        if (usuario == null) return const SizedBox.shrink();
        final ultimo = banco.ultimoLogDe(usuario.uid);
        final itens = banco.meusItens(usuario.uid);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: Cores.azulClaro,
                  child: Text(usuario.iniciais,
                      style: const TextStyle(
                          color: Cores.azulTexto, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(usuario.nomeCurto,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                      Text(usuario.curso, style: const TextStyle(color: Colors.black54)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (ultimo != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F6F4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Último acesso: ${diaMes(ultimo.horaLogin)} às ${hora(ultimo.horaLogin)}\n'
                  'Dispositivo: ${capitalizar(ultimo.plataforma)} (${ultimo.dispositivo})',
                  style: const TextStyle(color: Colors.black87, height: 1.5),
                ),
              ),
            const SizedBox(height: 20),
            const Text('Meus anúncios',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            if (itens.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('Você ainda não publicou nenhum item.',
                    style: TextStyle(color: Colors.black54)),
              ),
            for (final item in itens)
              ItemCard(
                item: item,
                modoPerfil: true,
                aoTocar: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => DetalhesTela(itemId: item.id),
                )),
              ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => _sair(context),
              style: OutlinedButton.styleFrom(foregroundColor: Cores.vermelho),
              icon: const Icon(Icons.logout),
              label: const Text('Sair'),
            ),
          ],
        );
      },
    );
  }
}
