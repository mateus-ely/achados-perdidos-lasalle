import 'package:material_ui/material_ui.dart';

import '../dados/banco.dart';
import '../models/item.dart';
import '../tema.dart';
import '../util/formatar.dart';
import '../widgets/item_card.dart';
import 'detalhes_tela.dart';

/// Tela 3: Início (feed) com abas, busca e filtros.
class FeedTela extends StatefulWidget {
  const FeedTela({super.key});

  @override
  State<FeedTela> createState() => _FeedTelaState();
}

class _FeedTelaState extends State<FeedTela> {
  String _tipo = TipoItem.encontrado;
  String _busca = '';
  String? _categoria;
  String? _local;

  int get _qtdFiltros => (_categoria != null ? 1 : 0) + (_local != null ? 1 : 0);

  Future<void> _abrirFiltros() async {
    String? categoria = _categoria;
    String? local = _local;

    final aplicar = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Filtros', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            DropdownButtonFormField<String?>(
              initialValue: categoria,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Categoria'),
              items: [
                const DropdownMenuItem(value: null, child: Text('Todas')),
                for (final c in categorias)
                  DropdownMenuItem(value: c, child: Text(capitalizar(c))),
              ],
              onChanged: (v) => categoria = v,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              initialValue: local,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Local no campus'),
              items: [
                const DropdownMenuItem(value: null, child: Text('Todos')),
                for (final l in locais) DropdownMenuItem(value: l, child: Text(capitalizar(l))),
              ],
              onChanged: (v) => local = v,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      categoria = null;
                      local = null;
                      Navigator.pop(context, true);
                    },
                    child: const Text('Limpar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Aplicar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (aplicar == true) {
      setState(() {
        _categoria = categoria;
        _local = local;
      });
    }
  }

  Widget _aba(String texto, String tipo) {
    final ativo = _tipo == tipo;
    return ChoiceChip(
      label: Text(texto),
      selected: ativo,
      showCheckmark: false,
      selectedColor: Cores.azulClaro,
      labelStyle: TextStyle(color: ativo ? Cores.azulTexto : Colors.black87),
      side: BorderSide(color: ativo ? Cores.azulClaro : Cores.borda),
      onSelected: (_) => setState(() => _tipo = tipo),
    );
  }

  @override
  Widget build(BuildContext context) {
    final banco = Banco.instancia;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Início', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          TextField(
            onChanged: (v) => setState(() => _busca = v),
            decoration: const InputDecoration(
              hintText: 'Buscar item...',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              _aba('Encontrados', TipoItem.encontrado),
              _aba('Perdidos', TipoItem.perdido),
              ActionChip(
                avatar: const Icon(Icons.filter_alt_outlined, size: 18),
                label: Text(_qtdFiltros == 0 ? 'Filtros' : 'Filtros ($_qtdFiltros)'),
                side: const BorderSide(color: Cores.borda),
                onPressed: _abrirFiltros,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListenableBuilder(
              listenable: banco,
              builder: (context, _) {
                final itens = banco.feed(
                  tipo: _tipo,
                  busca: _busca,
                  categoria: _categoria,
                  local: _local,
                );
                if (itens.isEmpty) {
                  return const Center(
                    child: Text('Nenhum item encontrado.',
                        style: TextStyle(color: Colors.black54)),
                  );
                }
                return ListView.builder(
                  itemCount: itens.length,
                  itemBuilder: (context, i) => ItemCard(
                    item: itens[i],
                    aoTocar: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => DetalhesTela(itemId: itens[i].id),
                    )),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
