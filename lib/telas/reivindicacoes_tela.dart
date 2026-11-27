import 'package:material_ui/material_ui.dart';

import '../dados/banco.dart';
import '../models/reivindicacao.dart';
import '../tema.dart';
import '../util/formatar.dart';
import '../widgets/etiqueta.dart';

/// Tela 7: Reivindicações recebidas (só o autor do item vê).
class ReivindicacoesTela extends StatelessWidget {
  final String itemId;
  const ReivindicacoesTela({super.key, required this.itemId});

  Etiqueta _etiqueta(String status) => switch (status) {
        StatusReivindicacao.aceita => const Etiqueta(
            texto: 'Aceita', fundo: Cores.verdeClaro, cor: Cores.verdeTexto),
        StatusReivindicacao.recusada => const Etiqueta(
            texto: 'Recusada', fundo: Cores.cinzaClaro, cor: Cores.cinzaTexto),
        _ => const Etiqueta(
            texto: 'Pendente', fundo: Cores.amareloClaro, cor: Cores.amareloTexto),
      };

  Future<void> _aceitar(BuildContext context, Reivindicacao r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Aceitar pedido'),
        content: Text('Aceitar o pedido de ${r.solicitanteNome}? '
            'Os outros pedidos pendentes deste item serão recusados.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Aceitar')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final avisos = ScaffoldMessenger.of(context);
    try {
      await Banco.instancia.aceitar(r.id);
      avisos.showSnackBar(const SnackBar(content: Text('Reivindicação aceita.')));
    } catch (e) {
      avisos.showSnackBar(const SnackBar(content: Text('Não foi possível aceitar.')));
    }
  }

  Future<void> _recusar(BuildContext context, Reivindicacao r) async {
    final avisos = ScaffoldMessenger.of(context);
    try {
      await Banco.instancia.recusar(r.id);
      avisos.showSnackBar(const SnackBar(content: Text('Reivindicação recusada.')));
    } catch (e) {
      avisos.showSnackBar(const SnackBar(content: Text('Não foi possível recusar.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final banco = Banco.instancia;
    return Scaffold(
      appBar: AppBar(title: const Text('Reivindicações')),
      body: ListenableBuilder(
        listenable: banco,
        builder: (context, _) {
          final item = banco.item(itemId);
          final lista = banco.reivindicacoesDoItem(itemId);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('${item?.titulo ?? ''} · ${lista.length} '
                  '${lista.length == 1 ? 'pedido' : 'pedidos'}',
                  style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 12),
              if (lista.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: Text('Ninguém reivindicou este item ainda.',
                      textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
                ),
              for (final r in lista)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE2E2E2)),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(children: [
                        Expanded(
                          child: Text(r.solicitanteNome,
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                        ),
                        _etiqueta(r.status),
                      ]),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF6F6F4),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('“${r.mensagem}”',
                            style: const TextStyle(fontStyle: FontStyle.italic)),
                      ),
                      const SizedBox(height: 6),
                      Text('${diaMes(r.criadoEm)} · ${hora(r.criadoEm)}',
                          style: const TextStyle(fontSize: 12, color: Colors.black54)),
                      if (r.status == StatusReivindicacao.pendente) ...[
                        const SizedBox(height: 10),
                        Row(children: [
                          Expanded(
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: Cores.verde,
                                minimumSize: const Size.fromHeight(40),
                              ),
                              onPressed: () => _aceitar(context, r),
                              child: const Text('Aceitar'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Cores.vermelho,
                                minimumSize: const Size.fromHeight(40),
                              ),
                              onPressed: () => _recusar(context, r),
                              child: const Text('Recusar'),
                            ),
                          ),
                        ]),
                      ],
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
