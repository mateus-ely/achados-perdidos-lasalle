import 'package:material_ui/material_ui.dart';

import '../models/item.dart';
import '../tema.dart';

/// Mostra a foto do item ou um ícone quando não tem foto.
class FotoItem extends StatelessWidget {
  final Item item;
  final double? largura;
  final double altura;

  const FotoItem({super.key, required this.item, this.largura, required this.altura});

  @override
  Widget build(BuildContext context) {
    final bytes = item.fotoBytes;
    return ClipRRect(
      borderRadius: BorderRadius.circular(altura > 100 ? 12 : 8),
      child: Container(
        width: largura,
        height: altura,
        color: Cores.fundoFoto,
        child: bytes != null
            ? Image.memory(bytes, fit: BoxFit.cover)
            : Icon(Icons.image_outlined,
                color: Colors.black38, size: altura > 100 ? 48 : 24),
      ),
    );
  }
}
