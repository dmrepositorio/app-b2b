/// Modo de uso do app após login (perfil de acesso).
enum AppAccessMode {
  vendedor,
  gestor,
}

class AccessModeOption {
  final AppAccessMode mode;
  final String title;
  final String description;

  const AccessModeOption({
    required this.mode,
    required this.title,
    required this.description,
  });
}

/// Opções exibidas no drawer conforme `perfil_acesso` da API Nest.
List<AccessModeOption> accessOptionsForRole(String? perfilAcesso) {
  final role = perfilAcesso?.toLowerCase();
  // `gestor` virou `supervisor` na API; o nome antigo fica para a API que
  // ainda não atualizou.
  final canGestor = role == 'supervisor' || role == 'gestor' || role == 'admin';

  if (!canGestor) {
    return const [
      AccessModeOption(
        mode: AppAccessMode.vendedor,
        title: 'Vendedor',
        description: 'Carteira, pedidos, visitas e catálogo',
      ),
    ];
  }

  return const [
    AccessModeOption(
      mode: AppAccessMode.vendedor,
      title: 'Vendedor',
      description: 'Carteira, pedidos, visitas e catálogo',
    ),
    AccessModeOption(
      mode: AppAccessMode.gestor,
      title: 'Gestor',
      description: 'Indicadores da equipe e acompanhamento',
    ),
  ];
}
