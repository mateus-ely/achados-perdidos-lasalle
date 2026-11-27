import 'package:material_ui/material_ui.dart';

import '../models/item.dart';
import '../tema.dart';
import '../util/formatar.dart';
import '../widgets/etiqueta.dart';
import '../widgets/foto_item.dart';
import 'admin_banco.dart';
import 'admin_painel_tela.dart';

/// Seção "Itens": todas as publicações, com opção de remover as indevidas.
class SecaoItens extends StatefulWidget {
  const SecaoItens({super.key});

  @override
  State<SecaoItens> createState() => _SecaoItensState();
}

class _SecaoItensState extends State<SecaoItens> {
  String _busca = '';
  String? _status;

  Future<void> _remover(Item item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover publicação'),
        content: Text('Remover "${item.titulo}" de ${item.autorNome}? '
            'As reivindicações deste item também serão apagadas. '
            'Isso não pode ser desfeito.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Cores.vermelho),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final avisos = ScaffoldMessenger.of(context);
    try {
      await AdminBanco.instancia.removerItem(item.id);
      avisos.showSnackBar(const SnackBar(content: Text('Publicação removida.')));
    } catch (e) {
      avisos.showSnackBar(const SnackBar(content: Text('Não foi possível remover.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final banco = AdminBanco.instancia;
    return ListenableBuilder(
      listenable: banco,
      builder: (context, _) {
        final texto = _busca.trim().toLowerCase();
        final lista = banco.itens.where((i) {
          if (_status != null && i.status != _status) return false;
          if (texto.isNotEmpty &&
              !i.titulo.toLowerCase().contains(texto) &&
              !i.autorNome.toLowerCase().contains(texto)) {
            return false;
          }
          return true;
        }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CaixaBranca(
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 300,
                    child: TextField(
                      onChanged: (v) => setState(() => _busca = v),
                      decoration: const InputDecoration(
                        labelText: 'Buscar por título ou autor',
                        prefixIcon: Icon(Icons.search),
                        isDense: true,
                      ),
                    ),
                  ),
                  for (final (valor, rotulo) in const [
                    (null, 'Todos'),
                    (StatusItem.aberto, 'Abertos'),
                    (StatusItem.reivindicado, 'Reivindicados'),
                    (StatusItem.devolvido, 'Devolvidos'),
                  ])
                    ChoiceChip(
                      label: Text(rotulo),
                      selected: _status == valor,
                      showCheckmark: false,
                      selectedColor: Cores.azulClaro,
                      onSelected: (_) => setState(() => _status = valor),
                    ),
                  Text('${lista.length} item(ns)', style: const TextStyle(color: Colors.black54)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: TabelaRolavel(
                tabela: DataTable(
                  dataRowMinHeight: 64,
                  dataRowMaxHeight: 64,
                  headingRowColor: const WidgetStatePropertyAll(Color(0xFFF0F2F8)),
                  columns: const [
                    DataColumn(label: Text('Foto')),
                    DataColumn(label: Text('Título')),
                    DataColumn(label: Text('Tipo')),
                    DataColumn(label: Text('Status')),
                    DataColumn(label: Text('Categoria')),
                    DataColumn(label: Text('Local')),
                    DataColumn(label: Text('Autor')),
                    DataColumn(label: Text('Publicado em')),
                    DataColumn(label: Text('Ações')),
                  ],
                  rows: [
                    for (final i in lista)
                      DataRow(cells: [
                        DataCell(FotoItem(item: i, largura: 48, altura: 48)),
                        DataCell(Text(i.titulo)),
                        DataCell(Etiqueta.tipo(i.tipo)),
                        DataCell(Etiqueta.status(i.status)),
                        DataCell(Text(capitalizar(i.categoria))),
                        DataCell(Text(capitalizar(i.local))),
                        DataCell(Text(i.autorNome)),
                        DataCell(Text(dataBr(i.criadoEm))),
                        DataCell(TextButton.icon(
                          onPressed: () => _remover(i),
                          style: TextButton.styleFrom(foregroundColor: Cores.vermelho),
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: const Text('Remover'),
                        )),
                      ]),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }
}
