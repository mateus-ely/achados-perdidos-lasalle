/// Coleção "logsAcesso": um registro para cada acesso ao app.
class LogAcesso {
  final String id;
  final String usuarioId;
  final String usuarioNome;
  final String data; // AAAA-MM-DD
  final DateTime horaLogin;
  DateTime? horaLogout; // vazio enquanto a sessão está aberta
  final String entrada; // login_senha | login_google | cadastro | sessao_salva
  String? saida; // logout | app_fechado
  final String plataforma; // android | ios | web
  final String dispositivo;

  LogAcesso({
    required this.id,
    required this.usuarioId,
    required this.usuarioNome,
    required this.data,
    required this.horaLogin,
    this.horaLogout,
    required this.entrada,
    this.saida,
    required this.plataforma,
    required this.dispositivo,
  });

  bool get aberto => horaLogout == null;

  @override
  String toString() =>
      'LOG $usuarioNome | $data | login $horaLogin | logout ${horaLogout ?? '-'} '
      '| entrada=$entrada | saida=${saida ?? '-'} | $plataforma ($dispositivo)';
}
