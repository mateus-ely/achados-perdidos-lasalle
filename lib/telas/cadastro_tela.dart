import 'package:material_ui/material_ui.dart';

import '../dados/banco.dart';
import '../tema.dart';
import '../util/validacao.dart';
import 'inicio_tela.dart';

/// Tela A3: Cadastro de conta.
class CadastroTela extends StatefulWidget {
  const CadastroTela({super.key});

  @override
  State<CadastroTela> createState() => _CadastroTelaState();
}

class _CadastroTelaState extends State<CadastroTela> {
  final _form = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _confirmar = TextEditingController();
  String? _curso;
  bool _carregando = false;
  String? _erro;

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    _senha.dispose();
    _confirmar.dispose();
    super.dispose();
  }

  Future<void> _cadastrar() async {
    setState(() => _erro = null);
    if (!_form.currentState!.validate()) return;
    setState(() => _carregando = true);
    try {
      await Banco.instancia.cadastrar(
        nome: _nome.text,
        email: _email.text,
        curso: _curso!,
        senha: _senha.text,
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const InicioTela()),
        (_) => false,
      );
    } on ErroAcesso catch (e) {
      if (mounted) setState(() => _erro = e.mensagem);
    } catch (e) {
      debugPrint('Erro: $e');
      if (mounted) setState(() => _erro = 'Não foi possível concluir. Tente novamente.');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Criar conta')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nome,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(hintText: 'Nome completo'),
                  validator: (v) =>
                      (v == null || v.trim().split(' ').length < 2) ? 'Informe nome e sobrenome.' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: 'E-mail institucional',
                    helperText: 'Use seu e-mail da La Salle (@$dominioInstitucional).',
                  ),
                  validator: (v) =>
                      emailInstitucional(v ?? '') ? null : 'Use seu e-mail da La Salle.',
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _curso,
                  isExpanded: true,
                  hint: const Text('Curso'),
                  items: [
                    for (final c in cursos) DropdownMenuItem(value: c, child: Text(c)),
                  ],
                  onChanged: (v) => setState(() => _curso = v),
                  validator: (v) => v == null ? 'Escolha seu curso.' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _senha,
                  obscureText: true,
                  decoration: const InputDecoration(hintText: 'Senha (mín. 6 caracteres)'),
                  validator: (v) =>
                      (v == null || v.length < 6) ? 'A senha precisa de pelo menos 6 caracteres.' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _confirmar,
                  obscureText: true,
                  decoration: const InputDecoration(hintText: 'Confirmar senha'),
                  validator: (v) => v != _senha.text ? 'As senhas não conferem.' : null,
                ),
                const SizedBox(height: 20),
                if (_erro != null) ...[
                  Text(_erro!, style: const TextStyle(color: Cores.vermelho)),
                  const SizedBox(height: 8),
                ],
                FilledButton(
                  onPressed: _carregando ? null : _cadastrar,
                  child: _carregando
                      ? const SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Cadastrar'),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Já tem conta?'),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Entrar'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
