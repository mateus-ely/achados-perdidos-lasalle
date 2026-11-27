import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/banco.dart';
import '../models/item.dart';
import '../tema.dart';
import '../util/formatar.dart';

/// Tela 4: Publicar um item encontrado ou perdido.
/// Volta para a tela anterior com `true` quando o item é publicado.
class NovoItemTela extends StatefulWidget {
  const NovoItemTela({super.key});

  @override
  State<NovoItemTela> createState() => _NovoItemTelaState();
}

class _NovoItemTelaState extends State<NovoItemTela> {
  final _titulo = TextEditingController();
  final _descricao = TextEditingController();
  String _tipo = TipoItem.encontrado;
  String? _categoria;
  String? _local;
  DateTime _data = DateTime.now();
  Uint8List? _foto;
  bool _carregando = false;
  String? _erro;

  @override
  void dispose() {
    _titulo.dispose();
    _descricao.dispose();
    super.dispose();
  }

  Future<void> _escolherFoto() async {
    final arquivo = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800, // foto menor para caber no documento do Firestore
      maxHeight: 800,
      imageQuality: 60,
    );
    if (arquivo == null) return;
    final bytes = await arquivo.readAsBytes();
    if (mounted) setState(() => _foto = bytes);
  }

  Future<void> _escolherData() async {
    final hoje = DateTime.now();
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: hoje.subtract(const Duration(days: 365)),
      lastDate: hoje,
    );
    if (escolhida != null) setState(() => _data = escolhida);
  }

  Future<void> _publicar() async {
    if (_titulo.text.trim().isEmpty || _categoria == null || _local == null) {
      setState(() => _erro = 'Preencha título, categoria e local.');
      return;
    }
    setState(() {
      _erro = null;
      _carregando = true;
    });
    try {
      await Banco.instancia.publicarItem(
        tipo: _tipo,
        titulo: _titulo.text,
        descricao: _descricao.text,
        categoria: _categoria!,
        local: _local!,
        data: _data,
        foto: _foto,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ErroAcesso catch (e) {
      setState(() => _erro = e.mensagem);
    } catch (e) {
      setState(() => _erro = 'Não foi possível publicar. Verifique a internet.');
    } finally {
      if (mounted) setState(() => _carregando = false);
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
    return Scaffold(
      appBar: AppBar(title: const Text('Publicar item')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Wrap(spacing: 8, children: [
              _aba('Encontrei', TipoItem.encontrado),
              _aba('Perdi', TipoItem.perdido),
            ]),
            const SizedBox(height: 14),
            InkWell(
              onTap: _escolherFoto,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                height: _foto == null ? 80 : 180,
                decoration: BoxDecoration(
                  border: Border.all(color: Cores.borda),
                  borderRadius: BorderRadius.circular(10),
                  color: Cores.fundoFoto,
                ),
                clipBehavior: Clip.antiAlias,
                child: _foto == null
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.photo_camera_outlined, color: Colors.black54),
                          SizedBox(width: 8),
                          Text('Adicionar foto (opcional)',
                              style: TextStyle(color: Colors.black54)),
                        ],
                      )
                    : Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.memory(_foto!, fit: BoxFit.cover),
                          Positioned(
                            top: 6,
                            right: 6,
                            child: IconButton.filledTonal(
                              tooltip: 'Remover foto',
                              icon: const Icon(Icons.close),
                              onPressed: () => setState(() => _foto = null),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titulo,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'Título'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descricao,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'Descrição'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _categoria,
              isExpanded: true,
              hint: const Text('Categoria'),
              items: [
                for (final c in categorias)
                  DropdownMenuItem(value: c, child: Text(capitalizar(c))),
              ],
              onChanged: (v) => setState(() => _categoria = v),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _local,
              isExpanded: true,
              hint: const Text('Local no campus'),
              items: [
                for (final l in locais) DropdownMenuItem(value: l, child: Text(capitalizar(l))),
              ],
              onChanged: (v) => setState(() => _local = v),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _escolherData,
              borderRadius: BorderRadius.circular(8),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Data',
                  suffixIcon: Icon(Icons.calendar_today_outlined),
                ),
                child: Text('${diaMes(_data)}/${_data.year}'),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _carregando ? null : _publicar,
              child: _carregando
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Publicar'),
            ),
            if (_erro != null) ...[
              const SizedBox(height: 10),
              Text(_erro!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Cores.vermelho)),
            ],
          ],
        ),
      ),
    );
  }
}
