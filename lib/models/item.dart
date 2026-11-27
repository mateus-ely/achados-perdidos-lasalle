import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

/// Valores permitidos (iguais à tabela do documento da modelagem).
class TipoItem {
  static const encontrado = 'encontrado';
  static const perdido = 'perdido';
}

class StatusItem {
  static const aberto = 'aberto';
  static const reivindicado = 'reivindicado';
  static const devolvido = 'devolvido';
}

const categorias = [
  'garrafas', 'eletrônicos', 'documentos', 'chaves',
  'roupas', 'material escolar', 'outros',
];

const locais = [
  'biblioteca', 'cantina', 'bloco 1', 'bloco 2', 'bloco 3', 'bloco 4',
  'bloco 5', 'bloco 6', 'bloco 7', 'bloco 8', 'bloco 9', 'bloco 10',
  'estacionamento', 'ginásio', 'outro',
];

/// Coleção "itens".
class Item {
  final String id;
  final String tipo;
  final String titulo;
  final String descricao;
  final String categoria;
  final String local;
  final DateTime data;

  /// Foto comprimida. No Firestore fica no campo "fotoBase64" (texto),
  /// porque não usamos o Firebase Storage (que exige o plano Blaze).
  final Uint8List? fotoBytes;
  String status;
  final String autorId;
  final String autorNome;
  final DateTime criadoEm;

  Item({
    required this.id,
    required this.tipo,
    required this.titulo,
    required this.descricao,
    required this.categoria,
    required this.local,
    required this.data,
    this.fotoBytes,
    this.status = StatusItem.aberto,
    required this.autorId,
    required this.autorNome,
    required this.criadoEm,
  });

  factory Item.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final foto = d['fotoBase64'] as String?;
    return Item(
      id: doc.id,
      tipo: d['tipo'] ?? TipoItem.encontrado,
      titulo: d['titulo'] ?? '',
      descricao: d['descricao'] ?? '',
      categoria: d['categoria'] ?? 'outros',
      local: d['local'] ?? 'outro',
      data: (d['data'] as Timestamp?)?.toDate() ?? DateTime.now(),
      fotoBytes: foto == null ? null : base64Decode(foto),
      status: d['status'] ?? StatusItem.aberto,
      autorId: d['autorId'] ?? '',
      autorNome: d['autorNome'] ?? '',
      // logo depois de publicar, a hora do servidor ainda não chegou
      criadoEm: (d['criadoEm'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
