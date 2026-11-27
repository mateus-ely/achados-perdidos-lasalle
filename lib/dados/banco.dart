import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/item.dart';
import '../models/log_acesso.dart';
import '../models/reivindicacao.dart';
import '../models/usuario.dart';
import '../util/formatar.dart';
import '../util/validacao.dart';

/// Erro com mensagem pronta para mostrar na tela.
class ErroAcesso implements Exception {
  final String mensagem;
  ErroAcesso(this.mensagem);
  @override
  String toString() => mensagem;
}

/// Toda a conversa do app com o Firebase fica aqui.
///
/// - Firebase Authentication: contas, login, sessão salva, recuperar senha.
/// - Cloud Firestore: coleções usuarios, itens, reivindicacoes e logsAcesso.
///
/// Depois do login, a classe "escuta" as coleções itens e reivindicacoes em
/// tempo real e guarda uma cópia na memória. Assim as telas continuam pedindo
/// os dados do mesmo jeito que pediam ao BancoFake.
class Banco extends ChangeNotifier {
  Banco._();
  static final instancia = Banco._();

  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usuarios => _db.collection('usuarios');
  CollectionReference<Map<String, dynamic>> get _itensRef => _db.collection('itens');
  CollectionReference<Map<String, dynamic>> get _reivRef => _db.collection('reivindicacoes');
  CollectionReference<Map<String, dynamic>> get _logsRef => _db.collection('logsAcesso');

  Usuario? _usuarioAtual;
  String? _logAtualId;
  LogAcesso? _ultimoLog;
  List<Item> _itens = [];
  List<Reivindicacao> _reivindicacoes = [];
  StreamSubscription? _escutaItens;
  StreamSubscription? _escutaReiv;

  Usuario? get usuarioAtual => _usuarioAtual;

  // ===================== ACESSO =====================

  /// Tela A1 (Abertura): existe sessão salva neste dispositivo?
  Future<Usuario?> verificarSessao() async {
    try {
      // O Firebase demora um instante para recuperar a sessão salva.
      final user = await _auth.authStateChanges().first;
      if (user == null) return null;
      final doc = await _usuarios.doc(user.uid).get();
      if (!doc.exists) {
        await _auth.signOut();
        return null;
      }
      await _entrou(Usuario.fromDoc(doc), 'sessao_salva');
      return _usuarioAtual;
    } catch (e) {
      debugPrint('Erro ao verificar sessão: $e');
      return null;
    }
  }

  /// Tela A2 (Login) com e-mail e senha.
  Future<void> entrar(String email, String senha) async {
    if (email.trim().isEmpty || senha.isEmpty) {
      throw ErroAcesso('E-mail ou senha incorretos.');
    }
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: senha,
      );
      final doc = await _usuarios.doc(cred.user!.uid).get();
      if (!doc.exists) {
        await _auth.signOut();
        throw ErroAcesso('Cadastro incompleto. Crie a conta novamente.');
      }
      await _entrou(Usuario.fromDoc(doc), 'login_senha');
    } on FirebaseAuthException catch (e) {
      throw ErroAcesso(_mensagemAuth(e));
    }
  }

  /// Tela A3 (Cadastro). Ao terminar, o usuário já fica logado.
  Future<void> cadastrar({
    required String nome,
    required String email,
    required String curso,
    required String senha,
  }) async {
    final chave = email.trim().toLowerCase();
    if (!emailInstitucional(chave)) throw ErroAcesso('Use seu e-mail da La Salle.');
    try {
      final cred = await _auth.createUserWithEmailAndPassword(email: chave, password: senha);
      final usuario = Usuario(
        uid: cred.user!.uid,
        nome: nome.trim(),
        email: chave,
        curso: curso,
      );
      await _usuarios.doc(usuario.uid).set({
        'nome': usuario.nome,
        'email': usuario.email,
        'curso': usuario.curso,
        'perfil': 'usuario',
        'tokenNotificacao': null,
        'ultimoAcesso': null,
        'criadoEm': FieldValue.serverTimestamp(),
      });
      await _entrou(usuario, 'cadastro');
    } on FirebaseAuthException catch (e) {
      throw ErroAcesso(_mensagemAuth(e));
    }
  }

  /// Tela A4 (Recuperar senha). Por segurança, não conta se a conta existe.
  Future<void> recuperarSenha(String email) async {
    if (!emailValido(email)) throw ErroAcesso('Informe um e-mail válido.');
    try {
      await _auth.setLanguageCode('pt');
      await _auth.sendPasswordResetEmail(email: email.trim().toLowerCase());
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-email') throw ErroAcesso('Informe um e-mail válido.');
      if (e.code == 'network-request-failed') throw ErroAcesso(_mensagemAuth(e));
      // user-not-found e outros: fingimos que deu certo, para não revelar contas.
    }
  }

  /// Tela A5 (Perfil): botão Sair.
  Future<void> sair() async {
    await _fecharLog('logout');
    await _escutaItens?.cancel();
    await _escutaReiv?.cancel();
    _itens = [];
    _reivindicacoes = [];
    _usuarioAtual = null;
    _ultimoLog = null;
    await _auth.signOut();
    notifyListeners();
  }

  /// App fechado ou minimizado: fecha o log, mas a sessão continua salva.
  void appFechado() => _fecharLog('app_fechado');

  /// App voltou para a tela: registra um novo acesso.
  void appVoltou() {
    if (_usuarioAtual != null && _logAtualId == null) _abrirLog('sessao_salva');
  }

  Future<void> _entrou(Usuario usuario, String entrada) async {
    _usuarioAtual = usuario;
    await _abrirLog(entrada);
    _escutar();
    notifyListeners();
  }

  String _mensagemAuth(FirebaseAuthException e) {
    debugPrint('FirebaseAuth: ${e.code} - ${e.message}');
    return switch (e.code) {
      'invalid-credential' || 'wrong-password' || 'user-not-found' || 'invalid-email' =>
        'E-mail ou senha incorretos.',
      'email-already-in-use' => 'Já existe uma conta com este e-mail.',
      'weak-password' => 'A senha precisa de pelo menos 6 caracteres.',
      'too-many-requests' => 'Muitas tentativas. Aguarde um pouco e tente de novo.',
      'network-request-failed' => 'Sem conexão com a internet.',
      'operation-not-allowed' => 'Login por e-mail/senha não está ativado no Firebase.',
      _ => 'Não foi possível concluir. Tente novamente.',
    };
  }

  // ===================== LOG DE ACESSO =====================

  /// Cria o registro em logsAcesso e atualiza usuarios.ultimoAcesso (juntos).
  Future<void> _abrirLog(String entrada) async {
    final u = _usuarioAtual;
    if (u == null) return;
    final agora = DateTime.now();
    final ref = _logsRef.doc();
    _logAtualId = ref.id;
    _ultimoLog = LogAcesso(
      id: ref.id,
      usuarioId: u.uid,
      usuarioNome: u.nomeCurto,
      data: dataIso(agora),
      horaLogin: agora,
      entrada: entrada,
      plataforma: _plataforma(),
      dispositivo: _dispositivo(),
    );
    u.ultimoAcesso = agora;

    final lote = _db.batch();
    lote.set(ref, {
      'usuarioId': u.uid,
      'usuarioNome': u.nomeCurto,
      'data': dataIso(agora),
      'horaLogin': FieldValue.serverTimestamp(),
      'horaLogout': null,
      'entrada': entrada,
      'saida': null,
      'plataforma': _ultimoLog!.plataforma,
      'dispositivo': _ultimoLog!.dispositivo,
    });
    lote.update(_usuarios.doc(u.uid), {'ultimoAcesso': FieldValue.serverTimestamp()});
    try {
      await lote.commit();
      debugPrint('➡️ ABRIU  ${_ultimoLog!}');
    } catch (e) {
      debugPrint('Erro ao gravar log: $e');
    }
  }

  /// Preenche horaLogout e saida do registro aberto.
  Future<void> _fecharLog(String saida) async {
    final id = _logAtualId;
    if (id == null) return;
    _logAtualId = null;
    try {
      await _logsRef.doc(id).update({
        'horaLogout': FieldValue.serverTimestamp(),
        'saida': saida,
      });
      debugPrint('⬅️ FECHOU log $id (saida=$saida)');
    } catch (e) {
      debugPrint('Erro ao fechar log: $e');
    }
  }

  String _plataforma() {
    if (kIsWeb) return 'web';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      _ => defaultTargetPlatform.name,
    };
  }

  // O modelo exato do aparelho pode vir depois, com o pacote device_info_plus.
  String _dispositivo() => kIsWeb ? 'Navegador' : 'Celular';

  /// Último acesso do usuário (para o Perfil).
  LogAcesso? ultimoLogDe(String uid) => _ultimoLog?.usuarioId == uid ? _ultimoLog : null;

  // ===================== ESCUTA EM TEMPO REAL =====================

  void _escutar() {
    _escutaItens?.cancel();
    _escutaReiv?.cancel();
    _escutaItens = _itensRef.snapshots().listen((snap) {
      _itens = snap.docs.map(Item.fromDoc).toList();
      notifyListeners();
    }, onError: (e) => debugPrint('Erro ao ler itens: $e'));
    _escutaReiv = _reivRef.snapshots().listen((snap) {
      _reivindicacoes = snap.docs.map(Reivindicacao.fromDoc).toList();
      notifyListeners();
    }, onError: (e) => debugPrint('Erro ao ler reivindicações: $e'));
  }

  // ===================== ITENS =====================

  /// Tela 3 (feed): itens abertos ou reivindicados de uma aba, com filtros.
  /// A busca por texto é feita aqui no app (o Firestore não faz "contém").
  List<Item> feed({
    required String tipo,
    String busca = '',
    String? categoria,
    String? local,
  }) {
    final texto = busca.trim().toLowerCase();
    return _itens.where((i) {
      if (i.tipo != tipo) return false;
      if (i.status == StatusItem.devolvido) return false;
      if (categoria != null && i.categoria != categoria) return false;
      if (local != null && i.local != local) return false;
      if (texto.isNotEmpty &&
          !i.titulo.toLowerCase().contains(texto) &&
          !i.descricao.toLowerCase().contains(texto)) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => b.criadoEm.compareTo(a.criadoEm));
  }

  /// Tela 6 (Perfil): anúncios do usuário.
  List<Item> meusItens(String uid) => _itens.where((i) => i.autorId == uid).toList()
    ..sort((a, b) => b.criadoEm.compareTo(a.criadoEm));

  /// Tela 5 (Detalhes).
  Item? item(String id) {
    for (final i in _itens) {
      if (i.id == id) return i;
    }
    return null;
  }

  /// Tela 4 (Novo item). A foto vai como texto (base64) dentro do documento.
  Future<void> publicarItem({
    required String tipo,
    required String titulo,
    required String descricao,
    required String categoria,
    required String local,
    required DateTime data,
    Uint8List? foto,
  }) async {
    final u = _usuarioAtual!;
    String? fotoBase64;
    if (foto != null) {
      fotoBase64 = base64Encode(foto);
      // Um documento do Firestore aguenta no máximo 1 MB.
      if (fotoBase64.length > 700000) {
        throw ErroAcesso('A foto é muito grande. Escolha outra ou tire mais de longe.');
      }
    }
    await _itensRef.add({
      'tipo': tipo,
      'titulo': titulo.trim(),
      'descricao': descricao.trim(),
      'categoria': categoria,
      'local': local,
      'data': Timestamp.fromDate(data),
      'fotoBase64': fotoBase64,
      'status': StatusItem.aberto,
      'autorId': u.uid,
      'autorNome': u.nomeCurto,
      'criadoEm': FieldValue.serverTimestamp(),
    });
  }

  /// Tela 5: botão "Marcar como devolvido" (só o autor).
  Future<void> marcarDevolvido(String itemId) =>
      _itensRef.doc(itemId).update({'status': StatusItem.devolvido});

  // ===================== REIVINDICAÇÕES =====================

  /// Tela 5: botão "É meu!" (item encontrado) ou "Encontrei!" (item perdido).
  Future<void> reivindicar(String itemId, String mensagem) async {
    final u = _usuarioAtual!;
    final i = item(itemId);
    if (i == null) throw ErroAcesso('Item não encontrado.');
    if (i.autorId == u.uid) throw ErroAcesso('Você não pode reivindicar o próprio item.');
    if (i.status != StatusItem.aberto) throw ErroAcesso('Este item não está mais aberto.');
    if (jaReivindicou(itemId, u.uid)) {
      throw ErroAcesso('Você já enviou um pedido para este item.');
    }
    await _reivRef.add({
      'itemId': itemId,
      'solicitanteId': u.uid,
      'solicitanteNome': u.nomeCurto,
      'mensagem': mensagem.trim(),
      'status': StatusReivindicacao.pendente,
      'criadoEm': FieldValue.serverTimestamp(),
    });
  }

  /// Tela 7: pedidos recebidos de um item (mais novos primeiro).
  List<Reivindicacao> reivindicacoesDoItem(String itemId) =>
      _reivindicacoes.where((r) => r.itemId == itemId).toList()
        ..sort((a, b) => b.criadoEm.compareTo(a.criadoEm));

  int pendentesDoItem(String itemId) => _reivindicacoes
      .where((r) => r.itemId == itemId && r.status == StatusReivindicacao.pendente)
      .length;

  bool jaReivindicou(String itemId, String uid) => _reivindicacoes.any((r) =>
      r.itemId == itemId && r.solicitanteId == uid && r.status == StatusReivindicacao.pendente);

  /// Tela 7: "Aceitar". Usa um lote (batch): as mudanças acontecem
  /// todas juntas ou nenhuma acontece.
  Future<void> aceitar(String reivindicacaoId) async {
    final escolhida = _reivindicacoes.firstWhere((r) => r.id == reivindicacaoId);
    final lote = _db.batch();
    for (final r in _reivindicacoes) {
      if (r.itemId == escolhida.itemId && r.status == StatusReivindicacao.pendente) {
        lote.update(_reivRef.doc(r.id), {
          'status': r.id == escolhida.id
              ? StatusReivindicacao.aceita
              : StatusReivindicacao.recusada,
        });
      }
    }
    lote.update(_itensRef.doc(escolhida.itemId), {'status': StatusItem.reivindicado});
    await lote.commit();
  }

  /// Tela 7: "Recusar".
  Future<void> recusar(String reivindicacaoId) =>
      _reivRef.doc(reivindicacaoId).update({'status': StatusReivindicacao.recusada});
}
