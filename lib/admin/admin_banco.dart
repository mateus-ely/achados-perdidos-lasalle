import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../dados/banco.dart' show ErroAcesso;
import '../models/item.dart';
import '../models/log_acesso.dart';
import '../models/usuario.dart';

/// Dados da área do administrador.
/// Só entra quem tem perfil "admin" no documento da coleção usuarios.
class AdminBanco extends ChangeNotifier {
  AdminBanco._();
  static final instancia = AdminBanco._();

  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  Usuario? _admin;
  List<LogAcesso> _logs = [];
  List<Usuario> _usuarios = [];
  List<Item> _itens = [];
  final List<StreamSubscription> _escutas = [];

  Usuario? get admin => _admin;
  List<LogAcesso> get logs => _logs;
  List<Usuario> get usuarios => _usuarios;
  List<Item> get itens => _itens;

  /// Abre direto no painel se já houver sessão de admin neste navegador.
  Future<bool> verificarSessao() async {
    try {
      final user = await _auth.authStateChanges().first;
      if (user == null) return false;
      final doc = await _db.collection('usuarios').doc(user.uid).get();
      final u = doc.exists ? Usuario.fromDoc(doc) : null;
      if (u == null || u.perfil != 'admin') {
        await _auth.signOut();
        return false;
      }
      _iniciar(u);
      return true;
    } catch (e) {
      debugPrint('Erro ao verificar sessão do admin: $e');
      return false;
    }
  }

  Future<void> entrar(String email, String senha) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: senha,
      );
      final doc = await _db.collection('usuarios').doc(cred.user!.uid).get();
      final u = doc.exists ? Usuario.fromDoc(doc) : null;
      if (u == null || u.perfil != 'admin') {
        await _auth.signOut();
        throw ErroAcesso('Esta conta não tem acesso de administrador.');
      }
      _iniciar(u);
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuth admin: ${e.code}');
      throw ErroAcesso(e.code == 'network-request-failed'
          ? 'Sem conexão com a internet.'
          : 'E-mail ou senha incorretos.');
    }
  }

  Future<void> sair() async {
    for (final e in _escutas) {
      await e.cancel();
    }
    _escutas.clear();
    _admin = null;
    _logs = [];
    _usuarios = [];
    _itens = [];
    await _auth.signOut();
    notifyListeners();
  }

  /// Escuta em tempo real o log, os usuários e os itens.
  void _iniciar(Usuario admin) {
    _admin = admin;
    _escutas.add(_db
        .collection('logsAcesso')
        .orderBy('horaLogin', descending: true)
        .limit(500)
        .snapshots()
        .listen((s) {
      _logs = s.docs.map(LogAcesso.fromDoc).toList();
      notifyListeners();
    }, onError: (e) => debugPrint('Erro ao ler logs: $e')));

    _escutas.add(_db.collection('usuarios').snapshots().listen((s) {
      _usuarios = s.docs.map(Usuario.fromDoc).toList()
        ..sort((a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()));
      notifyListeners();
    }, onError: (e) => debugPrint('Erro ao ler usuários: $e')));

    _escutas.add(_db.collection('itens').snapshots().listen((s) {
      _itens = s.docs.map(Item.fromDoc).toList()
        ..sort((a, b) => b.criadoEm.compareTo(a.criadoEm));
      notifyListeners();
    }, onError: (e) => debugPrint('Erro ao ler itens: $e')));

    notifyListeners();
  }

  /// Remove uma publicação indevida e as reivindicações dela (tudo junto).
  Future<void> removerItem(String itemId) async {
    final pedidos = await _db
        .collection('reivindicacoes')
        .where('itemId', isEqualTo: itemId)
        .get();
    final lote = _db.batch();
    for (final d in pedidos.docs) {
      lote.delete(d.reference);
    }
    lote.delete(_db.collection('itens').doc(itemId));
    await lote.commit();
  }
}
