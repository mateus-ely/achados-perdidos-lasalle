import 'package:material_ui/material_ui.dart';

import '../tema.dart';
import '../util/formatar.dart';
import '../widgets/etiqueta.dart';
import 'admin_banco.dart';
import 'admin_painel_tela.dart';

/// Seção "Usuários": lista de quem tem conta no app.
class SecaoUsuarios extends StatefulWidget {
  const SecaoUsuarios({super.key});

  @override
  State<SecaoUsuarios> createState() => _SecaoUsuariosState();
}

class _SecaoUsuariosState extends State<SecaoUsuarios> {
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final banco = AdminBanco.instancia;
    return ListenableBuilder(
      listenable: banco,
      builder: (context, _) {
        final texto = _busca.trim().toLowerCase();
        final lista = banco.usuarios
            .where((u) =>
                texto.isEmpty ||
                u.nome.toLowerCase().contains(texto) ||
                u.email.contains(texto))
            .toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CaixaBranca(
              child: Row(children: [
                SizedBox(
                  width: 320,
                  child: TextField(
                    onChanged: (v) => setState(() => _busca = v),
                    decoration: const InputDecoration(
                      labelText: 'Buscar por nome ou e-mail',
                      prefixIcon: Icon(Icons.search),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Text('${lista.length} usuário(s)', style: const TextStyle(color: Colors.black54)),
              ]),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: TabelaRolavel(
                tabela: DataTable(
                  headingRowColor: const WidgetStatePropertyAll(Color(0xFFF0F2F8)),
                  columns: const [
                    DataColumn(label: Text('Nome')),
                    DataColumn(label: Text('E-mail')),
                    DataColumn(label: Text('Curso')),
                    DataColumn(label: Text('Perfil')),
                    DataColumn(label: Text('Último acesso')),
                    DataColumn(label: Text('Cadastrado em')),
                    DataColumn(label: Text('Itens publicados'), numeric: true),
                  ],
                  rows: [
                    for (final u in lista)
                      DataRow(cells: [
                        DataCell(Text(u.nome)),
                        DataCell(Text(u.email)),
                        DataCell(Text(u.curso)),
                        DataCell(u.perfil == 'admin'
                            ? const Etiqueta(
                                texto: 'Admin', fundo: Cores.azulClaro, cor: Cores.azulTexto)
                            : const Etiqueta(
                                texto: 'Usuário', fundo: Cores.cinzaClaro, cor: Cores.cinzaTexto)),
                        DataCell(Text(u.ultimoAcesso == null
                            ? '—'
                            : '${dataBr(u.ultimoAcesso!)} ${hora(u.ultimoAcesso!)}')),
                        DataCell(Text(u.criadoEm == null ? '—' : dataBr(u.criadoEm!))),
                        DataCell(Text('${banco.itens.where((i) => i.autorId == u.uid).length}')),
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
