import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/app_update.dart';
import '../core/app_version.dart';

/// Consulta en GitHub las releases publicadas de Orbitask.
///
/// Sin cuenta ni clave: la API pública admite 60 consultas por hora y por
/// red, y la app hace una cada vez que se abre «Acerca de». Si falla (sin
/// conexión, límite alcanzado), se devuelve `null` y la pestaña sigue igual.
class UpdateChecker {
  UpdateChecker([this._client]);

  static final Uri releasesApi = Uri.parse(
    'https://api.github.com/repos/darkhmdda/orbitask/releases?per_page=20',
  );

  final http.Client? _client;

  Future<UpdateStatus?> check(OrbitaskVersion installed) async {
    if (installed.isWeb) return const UpdateStatus();

    final client = _client ?? http.Client();
    try {
      final response = await client
          .get(
            releasesApi,
            headers: const {'Accept': 'application/vnd.github+json'},
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return null;

      final body = jsonDecode(response.body);
      if (body is! List) return null;
      final releases = [
        for (final item in body) ?PublishedRelease.fromJson(item),
      ];
      return checkForUpdate(installed, releases);
    } catch (_) {
      return null;
    } finally {
      if (_client == null) client.close();
    }
  }
}
