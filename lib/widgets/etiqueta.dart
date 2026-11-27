import 'package:material_ui/material_ui.dart';

import '../models/item.dart';
import '../tema.dart';

/// Etiqueta colorida de status ou tipo do item.
class Etiqueta extends StatelessWidget {
  final String texto;
  final Color fundo;
  final Color cor;

  const Etiqueta({super.key, required this.texto, required this.fundo, required this.cor});

  factory Etiqueta.status(String status) => switch (status) {
        StatusItem.reivindicado => const Etiqueta(
            texto: 'Reivindicado', fundo: Cores.amareloClaro, cor: Cores.amareloTexto),
        StatusItem.devolvido => const Etiqueta(
            texto: 'Devolvido', fundo: Cores.cinzaClaro, cor: Cores.cinzaTexto),
        _ => const Etiqueta(texto: 'Aberto', fundo: Cores.verdeClaro, cor: Cores.verdeTexto),
      };

  factory Etiqueta.tipo(String tipo) => tipo == TipoItem.perdido
      ? const Etiqueta(texto: 'Perdido', fundo: Cores.rosaClaro, cor: Cores.rosaTexto)
      : const Etiqueta(texto: 'Encontrado', fundo: Cores.azulClaro, cor: Cores.azulTexto);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: fundo, borderRadius: BorderRadius.circular(6)),
      child: Text(texto, style: TextStyle(fontSize: 12, color: cor)),
    );
  }
}
