/// Máscaras dos dados de cliente. O ERP guarda tudo sem formatação.

String? formatDocument(String? doc) {
  if (doc == null) return null;
  final d = doc.replaceAll(RegExp(r'\D'), '');

  if (d.length == 14) {
    return '${d.substring(0, 2)}.${d.substring(2, 5)}.${d.substring(5, 8)}'
        '/${d.substring(8, 12)}-${d.substring(12)}';
  }
  if (d.length == 11) {
    return '${d.substring(0, 3)}.${d.substring(3, 6)}.${d.substring(6, 9)}'
        '-${d.substring(9)}';
  }
  return doc;
}

String? formatPhone(String? phone) {
  if (phone == null) return null;
  final d = phone.replaceAll(RegExp(r'\D'), '');

  if (d.length == 11) {
    return '(${d.substring(0, 2)}) ${d.substring(2, 7)}-${d.substring(7)}';
  }
  if (d.length == 10) {
    return '(${d.substring(0, 2)}) ${d.substring(2, 6)}-${d.substring(6)}';
  }
  return phone;
}

String? formatCep(String? cep) {
  if (cep == null) return null;
  final d = cep.replaceAll(RegExp(r'\D'), '');

  return d.length == 8 ? '${d.substring(0, 5)}-${d.substring(5)}' : cep;
}
