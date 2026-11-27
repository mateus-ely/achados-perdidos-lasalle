import 'package:material_ui/material_ui.dart';

import '../tema.dart';

/// Ícone + nome do app, usado na Abertura e no Login.
class Logo extends StatelessWidget {
  final double tamanhoIcone;
  const Logo({super.key, this.tamanhoIcone = 44});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(Icons.inventory_2_outlined, size: tamanhoIcone, color: Cores.azul),
        const SizedBox(height: 8),
        const Text('Achados e Perdidos',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        const Text('La Salle Canoas', style: TextStyle(fontSize: 13, color: Colors.black54)),
      ],
    );
  }
}
