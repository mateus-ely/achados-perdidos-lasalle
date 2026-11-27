import 'package:material_ui/material_ui.dart';

import '../dados/banco.dart';
import '../models/item.dart';
import '../tema.dart';
import '../util/formatar.dart';
import '../widgets/etiqueta.dart';
import '../widgets/foto_item.dart';
import 'reivindicacoes_tela.dart';

/// Tela 5: Detalhes do item.
/// - Quem não é o autor: "É meu!" (item encontrado) ou "Encontrei!" (item perdido).
/// - O autor: "Ver reivindicações" e "Marcar como devolvido".
class DetalhesTela extends StatelessWidget {
  final String itemId;
  const DetalhesTela({super.key, required this.itemId});

  Future<void> _reivindicar(BuildContext context, Item item) async {
    final controller = TextEditingController();
    final perdido = item.tipo == TipoItem.perdido;
    final mensagem = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(perdido ? 'Encontrei!' : 'É meu!'),
        content: TextField(
          controller: controller,
          autofocus: true,
          minLines: 2,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: perdido
                ? 'Ex.: Achei perto da cantina, está comigo.'
                : 'Ex.: A garrafa tem um adesivo do Nirvana.',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(90, 40)),
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Enviar'),
          ),
        ],
      ),
    );
    if (mensagem == null || !context.mounted) return;

    final avisos = ScaffoldMessenger.of(context);
    if (mensagem.trim().isEmpty) {
      avisos.showSnackBar(const SnackBar(content: Text('Escreva uma mensagem para o autor.')));
      return;
    }
    try {
      await Banco.instancia.reivindicar(item.id, mensagem);
      avisos.showSnackBar(const SnackBar(content: Text('Pedido enviado ao autor.')));
    } on ErroAcesso catch (e) {
      avisos.showSnackBar(SnackBar(content: Text(e.mensagem)));
    } catch (e) {
      avisos.showSnackBar(const SnackBar(content: Text('Não foi possível enviar o pedido.')));
    }
  }

  Future<void> _marcarDevolvido(BuildContext context, Item item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Marcar como devolvido'),
        content: const Text('O item sai da lista de itens abertos do feed. Confirmar?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirmar')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final avisos = ScaffoldMessenger.of(context);
    try {
      await Banco.instancia.marcarDevolvido(item.id);
      avisos.showSnackBar(const SnackBar(content: Text('Item marcado como devolvido.')));
    } catch (e) {
      avisos.showSnackBar(const SnackBar(content: Text('Não foi possível atualizar o item.')));
    }
  }

  Widget _linha(IconData icone, String texto) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(children: [
          Icon(icone, size: 18, color: Colors.black54),
          const SizedBox(width: 6),
          Expanded(child: Text(texto, style: const TextStyle(color: Colors.black87))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final banco = Banco.instancia;
    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes')),
      body: ListenableBuilder(
        listenable: banco,
        builder: (context, _) {
          final item = banco.item(itemId);
          final usuario = banco.usuarioAtual;
          if (item == null || usuario == null) {
            return const Center(child: Text('Item não encontrado.'));
          }
          final souAutor = item.autorId == usuario.uid;
          final perdido = item.tipo == TipoItem.perdido;
          final jaPedi = banco.jaReivindicou(item.id, usuario.uid);
          final pendentes = banco.pendentesDoItem(item.id);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              FotoItem(item: item, altura: 220),
              const SizedBox(height: 14),
              Wrap(spacing: 6, children: [
                Etiqueta.tipo(item.tipo),
                Etiqueta.status(item.status),
              ]),
              const SizedBox(height: 10),
              Text(item.titulo,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              if (item.descricao.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(item.descricao, style: const TextStyle(color: Colors.black54, height: 1.4)),
              ],
              const SizedBox(height: 14),
              _linha(Icons.sell_outlined, capitalizar(item.categoria)),
              _linha(Icons.place_outlined, capitalizar(item.local)),
              _linha(Icons.calendar_today_outlined,
                  '${diaMes(item.data)} · Publicado por ${souAutor ? 'você' : item.autorNome}'),
              const SizedBox(height: 18),

              // ---------- quem NÃO é o autor ----------
              if (!souAutor && item.status == StatusItem.aberto)
                FilledButton(
                  onPressed: jaPedi ? null : () => _reivindicar(context, item),
                  child: Text(jaPedi
                      ? 'Pedido enviado, aguardando o autor'
                      : (perdido ? 'Encontrei!' : 'É meu!')),
                ),
              if (!souAutor && item.status != StatusItem.aberto)
                const Text('Este item não está mais aberto para pedidos.',
                    textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),

              // ---------- o autor ----------
              if (souAutor) ...[
                OutlinedButton.icon(
                  icon: const Icon(Icons.inbox_outlined),
                  label: Text('Ver reivindicações ($pendentes)'),
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => ReivindicacoesTela(itemId: item.id),
                  )),
                ),
                const SizedBox(height: 10),
                if (item.status != StatusItem.devolvido)
                  OutlinedButton(
                    onPressed: () => _marcarDevolvido(context, item),
                    child: const Text('Marcar como devolvido'),
                  ),
              ],
              if (souAutor && item.status == StatusItem.devolvido)
                const Text('Item devolvido. 🎉',
                    textAlign: TextAlign.center, style: TextStyle(color: Cores.verdeTexto)),
            ],
          );
        },
      ),
    );
  }
}
