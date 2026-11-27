import 'package:cloud_firestore/cloud_firestore.dart';

/// Coleção "usuarios" (o ID do documento é o uid do Firebase Authentication).
class Usuario {
  final String uid;
  final String nome;
  final String email;
  final String curso;
  final String perfil; // usuario | admin
  DateTime? ultimoAcesso;
  final DateTime? criadoEm;

  Usuario({
    required this.uid,
    required this.nome,
    required this.email,
    required this.curso,
    this.perfil = 'usuario',
    this.ultimoAcesso,
    this.criadoEm,
  });

  factory Usuario.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Usuario(
      uid: doc.id,
      nome: d['nome'] ?? '',
      email: d['email'] ?? '',
      curso: d['curso'] ?? '',
      perfil: d['perfil'] ?? 'usuario',
      ultimoAcesso: (d['ultimoAcesso'] as Timestamp?)?.toDate(),
      criadoEm: (d['criadoEm'] as Timestamp?)?.toDate(),
    );
  }

  /// "Mateus Ely Chies" -> "MC"
  String get iniciais {
    final partes = nome.trim().split(RegExp(r'\s+'));
    if (partes.isEmpty || partes.first.isEmpty) return '?';
    final primeira = partes.first[0];
    final ultima = partes.length > 1 ? partes.last[0] : '';
    return (primeira + ultima).toUpperCase();
  }

  /// "Mateus Ely Chies" -> "Mateus Chies"
  String get nomeCurto {
    final partes = nome.trim().split(RegExp(r'\s+'));
    if (partes.length <= 2) return nome.trim();
    return '${partes.first} ${partes.last}';
  }
}
