import 'package:flutter_test/flutter_test.dart';
import 'package:orbitask/core/app_update.dart';
import 'package:orbitask/core/app_version.dart';

PublishedRelease _release(String tag) => PublishedRelease(
  tag: tag,
  prerelease: tag.contains('-'),
  url: Uri.parse('https://github.com/darkhmdda/orbitask/releases/tag/$tag'),
);

/// De la más nueva a la más antigua, como las devuelve GitHub.
final _releases = [
  _release('v1.2.1'),
  _release('v0.27-dev'),
  _release('v1.2.0'),
  _release('v0.26-dev'),
  _release('v1.1.0'),
];

void main() {
  group('checkForUpdate', () {
    test('una estable antigua ve la última estable', () {
      const installed = OrbitaskVersion(
        version: '1.2.0',
        buildNumber: '15',
        tag: 'v1.2.0',
      );
      final status = checkForUpdate(installed, _releases);
      expect(status.update?.tag, 'v1.2.1');
      expect(status.latest?.tag, 'v1.2.1');
    });

    test('la última estable está al día y enlaza su propia release', () {
      const installed = OrbitaskVersion(
        version: '1.2.1',
        buildNumber: '16',
        tag: 'v1.2.1',
      );
      final status = checkForUpdate(installed, _releases);
      expect(status.hasUpdate, isFalse);
      expect(status.latest?.tag, 'v1.2.1');
    });

    test('una estable no avisa de versiones de prueba', () {
      const installed = OrbitaskVersion(
        version: '1.2.1',
        buildNumber: '16',
        tag: 'v1.2.1',
      );
      final status = checkForUpdate(installed, [
        _release('v0.28-dev'),
        ..._releases,
      ]);
      expect(status.hasUpdate, isFalse);
      expect(status.latest?.tag, 'v1.2.1');
    });

    test('una de prueba avisa de la estable que sale después', () {
      const installed = OrbitaskVersion(
        version: '1.2.0',
        buildNumber: '15',
        tag: 'v0.27-dev',
      );
      final status = checkForUpdate(installed, _releases);
      expect(status.update?.tag, 'v1.2.1');
    });

    test('una de prueba avisa de otra de prueba más nueva', () {
      const installed = OrbitaskVersion(
        version: '1.2.1',
        buildNumber: '16',
        tag: 'v0.27-dev',
      );
      final status = checkForUpdate(installed, [
        _release('v0.28-dev'),
        ..._releases,
      ]);
      expect(status.update?.tag, 'v0.28-dev');
      expect(status.update?.prerelease, isTrue);
    });

    test('la última de prueba está al día', () {
      const installed = OrbitaskVersion(
        version: '1.2.1',
        buildNumber: '16',
        tag: 'v0.28-dev',
      );
      final status = checkForUpdate(installed, [
        _release('v0.28-dev'),
        ..._releases,
      ]);
      expect(status.hasUpdate, isFalse);
      expect(status.latest?.tag, 'v0.28-dev');
    });

    test('la web nunca avisa', () {
      const installed = OrbitaskVersion(
        version: '1.0.0',
        buildNumber: '1',
        isWeb: true,
      );
      expect(checkForUpdate(installed, _releases).hasUpdate, isFalse);
    });

    test('sin releases no hay aviso', () {
      const installed = OrbitaskVersion(version: '1.2.0', buildNumber: '15');
      expect(checkForUpdate(installed, const []).hasUpdate, isFalse);
    });
  });

  group('versiones', () {
    test('se leen con o sin «v» y sin el número de compilación', () {
      expect(parseVersionNumbers('v1.2.1'), [1, 2, 1]);
      expect(parseVersionNumbers('1.10.0+16'), [1, 10, 0]);
      expect(parseVersionNumbers('v0.27-dev'), isNull);
      expect(parseVersionNumbers('?'), isNull);
    });

    test('se comparan por números, no como texto', () {
      expect(compareVersionNumbers([1, 10, 0], [1, 9, 0]), greaterThan(0));
      expect(compareVersionNumbers([1, 2], [1, 2, 0]), 0);
      expect(compareVersionNumbers([1, 2, 0], [1, 2, 1]), lessThan(0));
    });
  });

  test('una release se lee de la API de GitHub y se ignoran borradores', () {
    final release = PublishedRelease.fromJson({
      'tag_name': 'v1.2.1',
      'html_url': 'https://github.com/darkhmdda/orbitask/releases/tag/v1.2.1',
      'prerelease': false,
      'draft': false,
    });
    expect(release?.tag, 'v1.2.1');
    expect(release?.prerelease, isFalse);
    expect(
      PublishedRelease.fromJson({
        'tag_name': 'v1.3.0',
        'html_url': 'https://github.com/darkhmdda/orbitask/releases/tag/v1.3.0',
        'draft': true,
      }),
      isNull,
    );
  });
}
