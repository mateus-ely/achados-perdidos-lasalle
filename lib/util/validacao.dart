/// Domínio aceito no cadastro. Troque aqui se o e-mail da La Salle for outro.
const dominioInstitucional = 'unilasalle.edu.br';

final _regexEmail = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

bool emailValido(String email) => _regexEmail.hasMatch(email.trim());

bool emailInstitucional(String email) =>
    emailValido(email) && email.trim().toLowerCase().endsWith('@$dominioInstitucional');

const cursos = [
  'Administração',
  'Análise e Desenvolvimento de Sistemas',
  'Ciência da Computação',
  'Direito',
  'Educação Física',
  'Enfermagem',
  'Engenharia Civil',
  'Psicologia',
  'Outro',
];
