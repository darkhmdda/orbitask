import 'package:material_ui/material_ui.dart';

import 'app_icons.dart';

class ListIconOption {
  const ListIconOption({
    required this.key,
    required this.label,
    required this.icon,
  });

  final String key;
  final String label;
  final IconData icon;
}

const List<ListIconOption> listIconOptions = [
  ListIconOption(key: 'list', label: 'Lista', icon: AppIcons.list),
  ListIconOption(key: 'inbox', label: 'Bandeja', icon: AppIcons.inbox),
  ListIconOption(key: 'school', label: 'Universidad', icon: AppIcons.school),
  ListIconOption(key: 'home', label: 'Personal', icon: AppIcons.home),
  ListIconOption(key: 'computer', label: 'Proyectos', icon: AppIcons.computer),
  ListIconOption(key: 'shopping', label: 'Compras', icon: AppIcons.shopping),
  ListIconOption(key: 'idea', label: 'Ideas', icon: AppIcons.idea),
  ListIconOption(key: 'target', label: 'Objetivos', icon: AppIcons.target),
  ListIconOption(key: 'star', label: 'Favoritos', icon: AppIcons.star),
  ListIconOption(key: 'tools', label: 'Herramientas', icon: AppIcons.tools),
];

String normalizeListIconKey(String value) {
  return switch (value) {
    '📋' => 'list',
    '📥' => 'inbox',
    '📚' => 'school',
    '🏠' => 'home',
    '💻' => 'computer',
    '🛒' => 'shopping',
    '💡' => 'idea',
    '🎯' => 'target',
    '⭐' => 'star',
    '🧰' => 'tools',
    _ => value,
  };
}

/// Icono de una lista. Con [filled], la versión rellena: la de la lista
/// seleccionada.
IconData listIconData(String value, {bool filled = false}) {
  return switch (normalizeListIconKey(value)) {
    'inbox' => filled ? AppIcons.inboxFilled : AppIcons.inbox,
    'school' => filled ? AppIcons.schoolFilled : AppIcons.school,
    'home' => filled ? AppIcons.homeFilled : AppIcons.home,
    'computer' => filled ? AppIcons.computerFilled : AppIcons.computer,
    'shopping' => filled ? AppIcons.shoppingFilled : AppIcons.shopping,
    'idea' => filled ? AppIcons.ideaFilled : AppIcons.idea,
    'target' => filled ? AppIcons.targetFilled : AppIcons.target,
    'star' => filled ? AppIcons.starFilled : AppIcons.star,
    'tools' => filled ? AppIcons.toolsFilled : AppIcons.tools,
    'list' => filled ? AppIcons.listFilled : AppIcons.list,
    _ => filled ? AppIcons.folderFilled : AppIcons.folder,
  };
}
