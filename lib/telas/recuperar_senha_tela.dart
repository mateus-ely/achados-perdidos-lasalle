import 'package:material_ui/material_ui.dart';

import '../dados/banco.dart';
import '../tema.dart';

/// Tela A4: Recuperar senha.
class RecuperarSenhaTela extends StatefulWidget {
  const RecuperarSenhaTela({super.key});

  @override
  State<RecuperarSenhaTela> createState() => _RecuperarSenhaTelaState();
}

class _RecuperarSenhaTelaState extends State<RecuperarSenhaTela> {
  final _email = TextEditingController();
  bool _carregando = false;
  bool _enviado = false;
  String? _erro;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    setState(() {
      _carregando = true;
      _erro = null;
      _enviado = false;
    });
    try {
      await Banco.instancia.recuperarSenha(_email.text);
      if (mounted) setState(() => _enviado = true);
    } on ErroAcesso catch (e) {
      if (mounted) setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recuperar senha')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Informe seu e-mail institucional. Enviaremos um link para você criar uma nova senha.',
                style: TextStyle(color: Colors.black54, height: 1.4),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                onSubmitted: (_) => _enviar(),
                decoration: const InputDecoration(hintText: 'E-mail institucional'),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _carregando ? null : _enviar,
                child: _carregando
                    ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Enviar link'),
              ),
              const SizedBox(height: 16),
              if (_enviado)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7F3E7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('Link enviado! Confira sua caixa de entrada.',
                      style: TextStyle(color: Cores.verdeTexto)),
                ),
              if (_erro != null) Text(_erro!, style: const TextStyle(color: Cores.vermelho)),
            ],
          ),
        ),
      ),
    );
  }
}
