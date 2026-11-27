String _dois(int n) => n.toString().padLeft(2, '0');

/// 27/11
String diaMes(DateTime d) => '${_dois(d.day)}/${_dois(d.month)}';

/// 14:52
String hora(DateTime d) => '${_dois(d.hour)}:${_dois(d.minute)}';

/// 2026-11-27
String dataIso(DateTime d) => '${d.year}-${_dois(d.month)}-${_dois(d.day)}';

/// "biblioteca" -> "Biblioteca"
String capitalizar(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// 27/11/2026
String dataBr(DateTime d) => '${_dois(d.day)}/${_dois(d.month)}/${d.year}';
