/// Versión instalada de Orbitask y enlace de descarga.
library;

/// Etiqueta de la release con la que se compiló (`v0.19-dev`, `v1.1.0`).
///
/// La pasa `release_android.yml` con `--dart-define=ORBITASK_TAG=…`. En las
/// compilaciones locales y en la web queda vacía.
const String orbitaskReleaseTag = String.fromEnvironment('ORBITASK_TAG');

const String orbitaskReleasesUrl =
    'https://github.com/darkhmdda/orbitask/releases';

class OrbitaskVersion {
  const OrbitaskVersion({
    required this.version,
    required this.buildNumber,
    this.tag = '',
    this.isWeb = false,
  });

  /// Versión del `pubspec.yaml` (`1.0.1`).
  final String version;

  /// Número de compilación del `pubspec.yaml` (`13`).
  final String buildNumber;

  /// Etiqueta de la release, vacía si no se compiló desde un workflow.
  final String tag;

  final bool isWeb;

  /// Las etiquetas con guion (`v0.19-dev`) son versiones de prueba.
  bool get isPrerelease => tag.contains('-');

  /// Texto principal: la etiqueta si existe; si no, la versión.
  String get label => tag.isNotEmpty ? tag : version;

  /// Detalle: la versión del `pubspec` y su número de compilación.
  String get detail {
    final base = buildNumber.isEmpty ? version : '$version+$buildNumber';
    return tag.isNotEmpty ? 'Basada en $base' : 'Compilación $buildNumber';
  }

  /// Página de descarga si no se pudo consultar GitHub: la última release
  /// estable (`releases/latest`). Con conexión, «Acerca de» enlaza la release
  /// exacta que toca (ver `core/app_update.dart`).
  Uri get downloadUri => Uri.parse('$orbitaskReleasesUrl/latest');
}
