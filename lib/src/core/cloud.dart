import 'dart:convert';

import 'package:http/http.dart' as http;

abstract interface class Cloud {
  Future<List<String>> read();

  Future<void> write(String text);

  Future<void> clear();
}

class CloudDenied implements Exception {}

class CloudAway implements Exception {}

class CloudFull implements Exception {}

class DriveCloud implements Cloud {
  DriveCloud(this._client, this._headers);

  static const scope = 'https://www.googleapis.com/auth/drive.appdata';
  static const _name = 'astro.json';

  final http.Client _client;

  final Future<Map<String, String>> Function({bool renew}) _headers;

  List<String> _ids = [];

  @override
  Future<List<String>> read() async {
    final found = await _send(
      'GET',
      Uri.https('www.googleapis.com', '/drive/v3/files', {
        'spaces': 'appDataFolder',
        'q': "name = '$_name'",
        'orderBy': 'createdTime',
        'fields': 'files(id)',
      }),
    );
    _ids = _understand(
      () => [
        for (final file in jsonDecode(found)['files'] as List<dynamic>)
          file['id'] as String,
      ],
    );
    return [
      for (final id in _ids) await _send('GET', _file(id, {'alt': 'media'})),
    ];
  }

  @override
  Future<void> write(String text) async {
    if (_ids.isEmpty) {
      final made = await _send(
        'POST',
        Uri.https('www.googleapis.com', '/drive/v3/files', {'fields': 'id'}),
        jsonEncode({
          'name': _name,
          'parents': ['appDataFolder'],
        }),
      );
      _ids = _understand(() => [jsonDecode(made)['id'] as String]);
    }
    await _send(
      'PATCH',
      Uri.https('www.googleapis.com', '/upload/drive/v3/files/${_ids.first}', {
        'uploadType': 'media',
      }),
      text,
    );
    await _keep(1);
  }

  @override
  Future<void> clear() => _keep(0);

  Future<void> _keep(int count) async {
    while (_ids.length > count) {
      await _send('DELETE', _file(_ids.last));
      _ids.removeLast();
    }
  }

  List<String> _understand(List<String> Function() parse) {
    try {
      return parse();
    } on Object {
      throw CloudAway();
    }
  }

  Uri _file(String id, [Map<String, String>? query]) =>
      Uri.https('www.googleapis.com', '/drive/v3/files/$id', query);

  Future<String> _send(
    String method,
    Uri uri, [
    String? body,
    bool renew = false,
  ]) async {
    final request = http.Request(method, uri)
      ..headers.addAll(await _headers(renew: renew));
    if (body != null) {
      request
        ..headers['content-type'] = 'application/json; charset=utf-8'
        ..bodyBytes = utf8.encode(body);
    }
    final http.Response answer;
    try {
      answer = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 20));
    } on Exception {
      throw CloudAway();
    }
    return switch (answer.statusCode) {
      >= 200 && < 300 => utf8.decode(answer.bodyBytes),
      401 when !renew => await _send(method, uri, body, true),
      401 => throw CloudDenied(),
      403 when answer.body.contains('insufficient') => throw CloudDenied(),
      403 when answer.body.contains('storageQuotaExceeded') =>
        throw CloudFull(),
      _ => throw CloudAway(),
    };
  }
}
