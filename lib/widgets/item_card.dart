import 'package:material_ui/material_ui.dart';

import '../models/item.dart';
import '../util/formatar.dart';
import 'etiqueta.dart';
import 'foto_item.dart';

/// Cartão de item usado no feed e no perfil.
class ItemCard extends StatelessWidget {
  final Item item;

  /// No perfil mostramos também o tipo (Encontrado/Perdido) e escondemos local/data.
  final bool modoPerfil;
  final VoidCallback? aoTocar;

  const ItemCard({super.key, required this.item, this.modoPerfil = false, this.aoTocar});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: Color(0xFFE2E2E2)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              FotoItem(item: item, largura: 56, altura: 56),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.titulo,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                    if (!modoPerfil) ...[
                      const SizedBox(height: 2),
                      Text('${capitalizar(item.local)} · ${diaMes(item.data)}',
                          style: const TextStyle(fontSize: 13, color: Colors.black54)),
                    ],
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      children: [
                        if (modoPerfil) Etiqueta.tipo(item.tipo),
                        Etiqueta.status(item.status),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
