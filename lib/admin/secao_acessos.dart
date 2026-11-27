import 'package:material_ui/material_ui.dart';

import '../models/item.dart';
import '../models/log_acesso.dart';
import '../util/formatar.dart';
import 'admin_banco.dart';
import 'admin_painel_tela.dart';

/// Seção "Acessos": histórico do log com filtros por nome, data e plataforma.
class SecaoAcessos extends StatefulWidget {
  const SecaoAcessos({super.key});

  @override
  State<SecaoAcessos> createState() => _SecaoAcessosState();
}

class _SecaoAcessosState extends State<SecaoAcessos> {
  final _nome = TextEditingController();
  DateTime? _data;
  String? _plataforma;

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  static const _entradas = {
    'login_senha': 'Login (senha)',
    'login_google': 'Login (Google)',
    'cadastro': 'Cadastro',
    'sessao_salva': 'Sessão salva',
  };
  static const _saidas = {'logout': 'Sair', 'app_fechado': 'App fechado'};

  List<LogAcesso> _filtrar(List<LogAcesso> logs) {
    final nome = _nome.text.trim().toLowerCase();
    return logs.where((l) {
      if (nome.isNotEmpty && !l.usuarioNome.toLowerCase().contains(nome)) return false;
      if (_data != null && l.data != dataIso(_data!)) return false;
      if (_plataforma != null && l.plataforma != _plataforma) return false;
      return true;
    }).toList();
  }

  Future<void> _escolherData() async {
    final hoje = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _data ?? hoje,
      firstDate: DateTime(hoje.year - 1),
      lastDate: hoje,
    );
    if (d != null) setState(() => _data = d);
  }

  @override
  Widget build(BuildContext context) {
    final banco = AdminBanco.instancia;
    return ListenableBuilder(
      listenable: banco,
      builder: (context, _) {
        final hoje = dataIso(DateTime.now());
        final lista = _filtrar(banco.logs);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ---------- resumo ----------
            Row(children: [
              CartaoResumo(
                titulo: 'Acessos hoje',
                valor: '${banco.logs.where((l) => l.data == hoje).length}',
                icone: Icons.login,
              ),
              const SizedBox(width: 12),
              CartaoResumo(
                titulo: 'Sem logout registrado',
                valor: '${banco.logs.where((l) => l.horaLogout == null).length}',
                icone: Icons.timelapse,
              ),
              const SizedBox(width: 12),
              CartaoResumo(
                titulo: 'Usuários cadastrados',
                valor: '${banco.usuarios.length}',
                icone: Icons.people_outline,
              ),
              const SizedBox(width: 12),
              CartaoResumo(
                titulo: 'Itens abertos',
                valor: '${banco.itens.where((i) => i.status == StatusItem.aberto).length}',
                icone: Icons.inventory_2_outlined,
              ),
            ]),
            const SizedBox(height: 16),

            // ---------- filtros ----------
            CaixaBranca(
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 260,
                    child: TextField(
                      controller: _nome,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Nome do usuário',
                        prefixIcon: Icon(Icons.search),
                        isDense: true,
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(170, 48)),
                    onPressed: _escolherData,
                    icon: const Icon(Icons.calendar_today_outlined, size: 18),
                    label: Text(_data == null ? 'Qualquer data' : dataBr(_data!)),
                  ),
                  SizedBox(
                    width: 180,
                    child: DropdownButtonFormField<String?>(
                      initialValue: _plataforma,
                      decoration: const InputDecoration(labelText: 'Plataforma', isDense: true),
                      items: const [
                        DropdownMenuItem(value: null, child: Text('Todas')),
                        DropdownMenuItem(value: 'android', child: Text('Android')),
                        DropdownMenuItem(value: 'ios', child: Text('iOS')),
                        DropdownMenuItem(value: 'web', child: Text('Web')),
                      ],
                      onChanged: (v) => setState(() => _plataforma = v),
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      _nome.clear();
                      _data = null;
                      _plataforma = null;
                    }),
                    child: const Text('Limpar filtros'),
                  ),
                  Text('${lista.length} registro(s)',
                      style: const TextStyle(color: Colors.black54)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ---------- tabela ----------
            Expanded(
              child: TabelaRolavel(
                tabela: DataTable(
                  headingRowColor: const WidgetStatePropertyAll(Color(0xFFF0F2F8)),
                  columns: const [
                    DataColumn(label: Text('Nome do usuário')),
                    DataColumn(label: Text('Data')),
                    DataColumn(label: Text('Hora login')),
                    DataColumn(label: Text('Hora logout')),
                    DataColumn(label: Text('Entrada')),
                    DataColumn(label: Text('Saída')),
                    DataColumn(label: Text('Plataforma')),
                    DataColumn(label: Text('Dispositivo')),
                  ],
                  rows: [
                    for (final l in lista)
                      DataRow(cells: [
                        DataCell(Text(l.usuarioNome)),
                        DataCell(Text(dataBr(l.horaLogin))),
                        DataCell(Text(hora(l.horaLogin))),
                        DataCell(Text(l.horaLogout == null ? '—' : hora(l.horaLogout!))),
                        DataCell(Text(_entradas[l.entrada] ?? l.entrada)),
                        DataCell(Text(_saidas[l.saida] ?? '—')),
                        DataCell(Text(capitalizar(l.plataforma))),
                        DataCell(Text(l.dispositivo)),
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
