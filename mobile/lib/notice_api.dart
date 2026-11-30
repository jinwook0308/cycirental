import 'dart:convert';

import 'package:http/http.dart' as http;

import 'item_api.dart';

class NoticeApi {
  NoticeApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = (baseUrl ?? ApiConfig.baseUrl).replaceFirst(
        RegExp(r'/+$'),
        '',
      );

  final http.Client _client;
  final String _baseUrl;

  Future<List<Map<String, dynamic>>> fetchNotices() async {
    final response = await _client
        .get(Uri.parse('$_baseUrl/api/notices'))
        .timeout(const Duration(seconds: 10));

    _check(response, 200);

    final decoded = jsonDecode(utf8.decode(response.bodyBytes)) as List;

    return decoded.map((row) => Map<String, dynamic>.from(row as Map)).toList();
  }

  Future<Map<String, dynamic>> fetchNotice(int id) async {
    final response = await _client
        .get(Uri.parse('$_baseUrl/api/notices/$id'))
        .timeout(const Duration(seconds: 10));

    _check(response, 200);
    return _decode(response);
  }

  Future<Map<String, dynamic>> saveNotice({
    required String token,
    int? id,
    required String title,
    required String body,
    required bool isImportant,
  }) async {
    final uri = Uri.parse(
      '$_baseUrl/api/admin/notices${id == null ? '' : '/$id'}',
    );

    final headers = {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };

    final data = jsonEncode({
      'title': title.trim(),
      'content': body.trim(),
      'important': isImportant,
    });

    final response =
        await (id == null
                ? _client.post(uri, headers: headers, body: data)
                : _client.put(uri, headers: headers, body: data))
            .timeout(const Duration(seconds: 10));

    _check(response, id == null ? 201 : 200);
    return _decode(response);
  }

  Future<void> deleteNotice(String token, int id) async {
    final response = await _client
        .delete(
          Uri.parse('$_baseUrl/api/admin/notices/$id'),
          headers: {'Authorization': 'Bearer $token'},
        )
        .timeout(const Duration(seconds: 10));

    _check(response, 204);
  }

  Map<String, dynamic> _decode(http.Response response) =>
      Map<String, dynamic>.from(
        jsonDecode(utf8.decode(response.bodyBytes)) as Map,
      );

  void _check(http.Response response, int expected) {
    if (response.statusCode == expected) return;

    throw NoticeApiException(switch (response.statusCode) {
      400 => '공지 입력 내용을 확인해 주세요.',
      401 => '다시 로그인해 주세요.',
      403 => '관리자 권한이 필요합니다.',
      404 => '공지를 찾을 수 없습니다.',
      _ => '공지 처리 실패 (HTTP ${response.statusCode})',
    });
  }

  void close() => _client.close();
}

class NoticeApiException implements Exception {
  const NoticeApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
