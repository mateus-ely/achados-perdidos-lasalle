import 'package:cloud_firestore/cloud_firestore.dart';

class StatusReivindicacao {
  static const pendente = 'pendente';
  static const aceita = 'aceita';
  static const recusada = 'recusada';
}

/// Coleção "reivindicacoes": pedido de "É meu!" / "Encontrei!" em um item.
class Reivindicacao {
  final String id;
  final String itemId;
  final String solicitanteId;
  final String solicitanteNome;
  final String mensagem;
  String status;
  final DateTime criadoEm;

  Reivindicacao({
    required this.id,
    required this.itemId,
    required this.solicitanteId,
    required this.solicitanteNome,
    required this.mensagem,
    this.status = StatusReivindicacao.pendente,
    required this.criadoEm,
  });

  factory Reivindicacao.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Reivindicacao(
      id: doc.id,
      itemId: d['itemId'] ?? '',
      solicitanteId: d['solicitanteId'] ?? '',
      solicitanteNome: d['solicitanteNome'] ?? '',
      mensagem: d['mensagem'] ?? '',
      status: d['status'] ?? StatusReivindicacao.pendente,
      criadoEm: (d['criadoEm'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
