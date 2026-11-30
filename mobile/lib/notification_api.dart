import 'dart:convert';

import 'package:http/http.dart' as http;

import 'item_api.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.message,
    required this.rentalId,
    required this.createdAt,
    required this.readAt,
  });

  final int id;
  final String type;
  final String message;
  final int? rentalId;
  final DateTime createdAt;
  final DateTime? readAt;

  bool get isUnread => readAt == null;

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: (json['id'] as num).toInt(),
      type: json['type'] as String,
      message: json['message'] as String,
      rentalId: (json['rentalId'] as num?)?.toInt(),
      createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
      readAt: json['readAt'] == null
          ? null
          : DateTime.parse(json['readAt'] as String).toLocal(),
    );
  }
}

class NotificationApi {
  NotificationApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = (baseUrl ?? ApiConfig.baseUrl).replaceFirst(
        RegExp(r'/+$'),
        '',
      );

  final http.Client _client;
  final String _baseUrl;

  Uri get socketUri {
    final uri = Uri.parse(_baseUrl);

    return uri.replace(
      scheme: uri.scheme == 'https' ? 'wss' : 'ws',
      path: '${uri.path}/ws/notifications',
    );
  }

  Map<String, String> _headers(String token) => {
    'Authorization': 'Bearer $token',
    'Content-Type': 'application/json',
  };

  Future<List<AppNotification>> fetchNotifications(String token) async {
    final response = await _client
        .get(Uri.parse('$_baseUrl/api/notifications'), headers: _headers(token))
        .timeout(const Duration(seconds: 10));

    _check(response);

    final rows = jsonDecode(utf8.decode(response.bodyBytes)) as List;

    return rows.map((row) {
      return AppNotification.fromJson(Map<String, dynamic>.from(row as Map));
    }).toList();
  }

  Future<AppNotification> markRead(String token, int id) async {
    final response = await _client
        .patch(
          Uri.parse('$_baseUrl/api/notifications/$id/read'),
          headers: _headers(token),
        )
        .timeout(const Duration(seconds: 10));

    _check(response);

    return AppNotification.fromJson(
      Map<String, dynamic>.from(
        jsonDecode(utf8.decode(response.bodyBytes)) as Map,
      ),
    );
  }

  void _check(http.Response response) {
    if (response.statusCode == 200) return;

    throw NotificationApiException(switch (response.statusCode) {
      401 => '다시 로그인해 주세요.',
      403 => '알림 조회 권한이 없습니다.',
      404 => '알림을 찾을 수 없습니다.',
      _ => '알림 처리 실패 (HTTP ${response.statusCode})',
    });
  }

  void close() => _client.close();
}

class NotificationApiException implements Exception {
  const NotificationApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
