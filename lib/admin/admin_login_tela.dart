import 'package:material_ui/material_ui.dart';

import '../dados/banco.dart' show ErroAcesso;
import '../tema.dart';
import 'admin_banco.dart';
import 'admin_painel_tela.dart';

/// Login da área do administrador (desktop).
class AdminLoginTela extends StatefulWidget {
  const AdminLoginTela({super.key});

  @override
  State<AdminLoginTela> createState() => _AdminLoginTelaState();
}

class _AdminLoginTelaState extends State<AdminLoginTela> {
  final _email = TextEditingController();
  final _senha = TextEditingController();
  bool _carregando = false;
  String? _erro;

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      await AdminBanco.instancia.entrar(_email.text, _senha.text);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AdminPainelTela()),
      );
    } on ErroAcesso catch (e) {
      if (mounted) setState(() => _erro = e.mensagem);
    } catch (e) {
      if (mounted) setState(() => _erro = 'Não foi possível entrar. Tente novamente.');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      body: Center(
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E2E2)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.admin_panel_settings_outlined, size: 48, color: Cores.azul),
              const SizedBox(height: 8),
              const Text('Área do administrador',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
              const Text('Achados e Perdidos · La Salle Canoas',
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
              const SizedBox(height: 28),
              TextField(
                controller: _email,
                decoration: const InputDecoration(labelText: 'E-mail'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _senha,
                obscureText: true,
                onSubmitted: (_) => _entrar(),
                decoration: const InputDecoration(labelText: 'Senha'),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _carregando ? null : _entrar,
                child: _carregando
                    ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Entrar'),
              ),
              if (_erro != null) ...[
                const SizedBox(height: 12),
                Text(_erro!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Cores.vermelho)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
