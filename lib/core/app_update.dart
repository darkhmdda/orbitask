/// Comparación entre la versión instalada y las releases publicadas.
///
/// Solo lógica pura: la consulta a GitHub está en
/// `services/update_checker.dart`.
library;

import 'app_version.dart';

/// Una release publicada en GitHub (las de borrador no llegan).
class PublishedRelease {
  const PublishedRelease({
    required this.tag,
    required this.prerelease,
    required this.url,
  });

  /// Etiqueta (`v1.2.1`, `v0.27-dev`).
  final String tag;

  final bool prerelease;

  /// Página de la release.
  final Uri url;

  /// Lee una release de la respuesta de la API de GitHub.
  /// Devuelve `null` si falta algo o es un borrador.
  static PublishedRelease? fromJson(Object? json) {
    if (json is! Map) return null;
    final tag = json['tag_name'];
    final url = json['html_url'];
    if (tag is! String || url is! String || json['draft'] == true) {
      return null;
    }
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    return PublishedRelease(
      tag: tag,
      prerelease: json['prerelease'] == true,
      url: uri,
    );
  }
}

/// Resultado de comparar la versión instalada con las publicadas.
class UpdateStatus {
  const UpdateStatus({this.update, this.latest});

  /// Release más nueva que la instalada, o `null` si está al día.
  final PublishedRelease? update;

  /// Release a la que lleva el botón de descarga: la actualización si hay
  /// una; si no, la última que le corresponde a esta instalación.
  final PublishedRelease? latest;

  bool get hasUpdate => update != null;
}

/// Decide si hay una versión más nueva para [installed].
///
/// [releases] va de la más nueva a la más antigua, como la devuelve GitHub.
///
/// - Con una versión estable se miran solo las estables y se comparan los
///   números (`1.2.1` frente a `1.2.0`).
/// - Con una versión de prueba (`v0.27-dev`) se mira cualquier release
///   publicada después de la suya: otra de prueba o la estable que sale de
///   ella. Sus números no se comparan con los de las estables.
/// - En la web no hay nada que instalar: siempre está al día.
UpdateStatus checkForUpdate(
  OrbitaskVersion installed,
  List<PublishedRelease> releases,
) {
  if (installed.isWeb || releases.isEmpty) {
    return const UpdateStatus();
  }

  final stables = releases.where((release) => !release.prerelease).toList();
  final latestStable = stables.isEmpty ? null : stables.first;

  if (installed.isPrerelease) {
    final index = releases.indexWhere((r) => r.tag == installed.tag);
    if (index > 0) {
      return UpdateStatus(update: releases.first, latest: releases.first);
    }
    if (index == 0) {
      return UpdateStatus(latest: releases.first);
    }
    // Su etiqueta ya no aparece (borrada o demasiado antigua): se compara
    // la versión del pubspec en que se basa con la última estable.
  }

  if (latestStable == null) return const UpdateStatus();

  final current = parseVersionNumbers(installed.version);
  final newest = parseVersionNumbers(latestStable.tag);
  if (current != null &&
      newest != null &&
      compareVersionNumbers(newest, current) > 0) {
    return UpdateStatus(update: latestStable, latest: latestStable);
  }
  return UpdateStatus(latest: latestStable);
}

/// `v1.2.1` o `1.2.1` → `[1, 2, 1]`. Con guion (versión de prueba) o sin
/// números, `null`.
List<int>? parseVersionNumbers(String text) {
  var value = text.trim();
  if (value.startsWith('v') || value.startsWith('V')) {
    value = value.substring(1);
  }
  final plus = value.indexOf('+');
  if (plus >= 0) value = value.substring(0, plus);
  if (value.isEmpty || value.contains('-')) return null;

  final parts = <int>[];
  for (final part in value.split('.')) {
    final number = int.tryParse(part);
    if (number == null || number < 0) return null;
    parts.add(number);
  }
  return parts;
}

/// Compara dos versiones parte a parte; las que faltan cuentan como 0.
int compareVersionNumbers(List<int> a, List<int> b) {
  final length = a.length > b.length ? a.length : b.length;
  for (var i = 0; i < length; i++) {
    final left = i < a.length ? a[i] : 0;
    final right = i < b.length ? b[i] : 0;
    if (left != right) return left.compareTo(right);
  }
  return 0;
}
