
import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'notification_api.dart';

class NotificationStore extends ChangeNotifier {
  NotificationStore({NotificationApi? api}) : _api = api;

  final NotificationApi? _api;
  final List<AppNotification> _notifications = [];
  final Set<int> _pendingReads = {};
  final Set<int> _hiddenIds = {};

  String? _token;
  String? _hiddenKey;
  SharedPreferences? _prefs;

  WebSocket? _socket;
  StreamSubscription<dynamic>? _socketSubscription;

  Timer? _reconnectTimer;
  Timer? _connectTimeout;
  Completer<WebSocket?>? _connectionAttempt;

  bool _isConnecting = false;
  bool _reloadRequested = false;
  int _reconnectAttempts = 0;

  bool _disposed = false;
  int _revision = 0;

  bool isLoading = false;
  bool isHiding = false;
  bool isBulkReading = false;
  String? errorMessage;

  UnmodifiableListView<AppNotification> get notifications =>
      UnmodifiableListView(
        _notifications
            .where((notice) => !_hiddenIds.contains(notice.id))
            .toList(),
      );

  int get unreadCount =>
      notifications.where((notice) => notice.isUnread).length;

  bool isReadPending(int id) => _pendingReads.contains(id);

  bool get isActionPending =>
      isHiding || isBulkReading || _pendingReads.isNotEmpty;

  Future<void> _connectSocket() async {
    final api = _api;
    final token = _token;

    if (api == null ||
        token == null ||
        _disposed ||
        _isConnecting ||
        _socket != null) {
      return;
    }

    final revision = _revision;
    _isConnecting = true;

    final attempt = Completer<WebSocket?>();
    _connectionAttempt = attempt;

    final timeout = Timer(
      const Duration(seconds: 10),
          () {
        if (!attempt.isCompleted) {
          attempt.completeError(
            TimeoutException('WebSocket 연결 시간 초과'),
          );
        }
      },
    );

    _connectTimeout = timeout;

    try {
      unawaited(
        WebSocket.connect(
          api.socketUri.toString(),
          headers: {'Authorization': 'Bearer $token'},
        ).then<void>(
              (socket) async {
            if (attempt.isCompleted ||
                _disposed ||
                revision != _revision) {
              try {
                await socket.close();
              } catch (_) {
                // 종료된 연결의 오류는 무시합니다.
              }
              return;
            }

            attempt.complete(socket);
          },
          onError: (Object error, StackTrace stack) {
            if (!attempt.isCompleted) {
              attempt.completeError(error, stack);
            }
          },
        ),
      );

      final socket = await attempt.future;

      if (socket == null) return;

      if (_disposed || revision != _revision) {
        await socket.close();
        return;
      }

      _socket = socket;
      _reconnectAttempts = 0;

      debugPrint('[WebSocket] 연결 성공');

      socket.pingInterval = const Duration(seconds: 20);

      _socketSubscription = socket.listen(
            (message) {
          if (_disposed || revision != _revision) return;

          if (message == 'ready' || message == 'changed') {
            debugPrint('[WebSocket] 수신: $message');
            unawaited(loadNotifications());
          }
        },
        onDone: () => _handleSocketClosed(socket, revision),
        onError: (Object error) =>
            _handleSocketClosed(socket, revision),
        cancelOnError: true,
      );
    } catch (_) {
      if (!_disposed && revision == _revision) {
        _scheduleReconnect(revision);
      }
    } finally {
      timeout.cancel();

      if (identical(_connectTimeout, timeout)) {
        _connectTimeout = null;
      }

      if (identical(_connectionAttempt, attempt)) {
        _connectionAttempt = null;
      }

      if (!_disposed && revision == _revision) {
        _isConnecting = false;
      }
    }
  }

  void _handleSocketClosed(WebSocket socket, int revision) {
    if (_disposed ||
        revision != _revision ||
        _socket != socket) {
      return;
    }

    final subscription = _socketSubscription;

    _socketSubscription = null;
    _socket = null;

    if (subscription != null) {
      unawaited(subscription.cancel());
    }

    socket.pingInterval = null;
    unawaited(socket.close());

    _scheduleReconnect(revision);
  }

  void _scheduleReconnect(int revision) {
    if (_disposed ||
        revision != _revision ||
        _token == null ||
        _socket != null ||
        _reconnectTimer != null) {
      return;
    }

    const delays = [2, 4, 8, 16, 30];

    final index =
    _reconnectAttempts.clamp(0, delays.length - 1);

    final delay = delays[index];

    _reconnectAttempts++;

    _reconnectTimer = Timer(
      Duration(seconds: delay),
          () {
        _reconnectTimer = null;

        if (_disposed || revision != _revision) return;

        unawaited(_connectSocket());
      },
    );
  }

  void _disconnectSocket() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;

    _connectTimeout?.cancel();
    _connectTimeout = null;

    final attempt = _connectionAttempt;
    _connectionAttempt = null;

    if (attempt != null && !attempt.isCompleted) {
      attempt.complete(null);
    }

    final subscription = _socketSubscription;
    _socketSubscription = null;

    if (subscription != null) {
      unawaited(subscription.cancel());
    }

    final socket = _socket;
    _socket = null;

    if (socket != null) {
      socket.pingInterval = null;
      unawaited(socket.close());
    }

    _isConnecting = false;
    _reloadRequested = false;
    _reconnectAttempts = 0;
  }

  void setSession(String? token, {String? accountId}) {
    if (_disposed) return;

    _revision++;
    _disconnectSocket();

    _token = token;

    _notifications.clear();
    _pendingReads.clear();
    _hiddenIds.clear();

    _prefs = null;

    _hiddenKey = token != null && accountId != null
        ? 'notification_hidden_${Uri.encodeComponent(accountId)}'
        : null;

    isLoading = false;
    isHiding = false;
    isBulkReading = false;
    errorMessage = null;

    notifyListeners();

    if (token != null) {
      unawaited(_connectSocket());
    }
  }

  Future<void> loadNotifications() async {
    final api = _api;
    final token = _token;

    if (api == null || token == null || _disposed) {
      return;
    }

    if (isLoading) {
      _reloadRequested = true;
      return;
    }

    final revision = _revision;
    final hiddenKey = _hiddenKey;

    isLoading = true;
    errorMessage = null;

    notifyListeners();

    try {
      if (hiddenKey != null && _prefs == null) {
        final prefs = await SharedPreferences.getInstance();

        if (_disposed || revision != _revision) return;

        final savedIds = prefs.getStringList(hiddenKey) ?? [];

        _hiddenIds
          ..clear()
          ..addAll(
            savedIds.map(int.tryParse).whereType<int>(),
          );

        _prefs = prefs;
      }

      final loaded = await api.fetchNotifications(token);

      if (_disposed || revision != _revision) return;

      final previous = {
        for (final notice in _notifications)
          notice.id: notice,
      };

      _notifications
        ..clear()
        ..addAll(
          loaded.map((notice) {
            final old = previous[notice.id];

            if (old != null &&
                !old.isUnread &&
                notice.isUnread) {
              return old;
            }

            return notice;
          }),
        );
    } catch (error) {
      if (!_disposed && revision == _revision) {
        errorMessage = '알림 조회 실패: $error';
      }
    } finally {
      if (!_disposed && revision == _revision) {
        isLoading = false;
        notifyListeners();

        if (_reloadRequested) {
          _reloadRequested = false;
          unawaited(loadNotifications());
        }
      }
    }
  }

  Future<bool> markRead(AppNotification notice) async {
    final api = _api;
    final token = _token;

    if (api == null ||
        token == null ||
        _disposed ||
        isHiding ||
        _hiddenIds.contains(notice.id) ||
        _pendingReads.contains(notice.id)) {
      return false;
    }

    if (!notice.isUnread) return true;

    final revision = _revision;

    _pendingReads.add(notice.id);
    notifyListeners();

    try {
      final updated = await api.markRead(token, notice.id);

      if (_disposed || revision != _revision) return false;

      final index = _notifications.indexWhere(
            (value) => value.id == updated.id,
      );

      if (index != -1) {
        _notifications[index] = updated;
      }

      return true;
    } finally {
      if (!_disposed && revision == _revision) {
        _pendingReads.remove(notice.id);
        notifyListeners();
      }
    }
  }

  Future<void> markAllRead() async {
    if (_disposed ||
        _token == null ||
        isBulkReading ||
        isHiding ||
        _pendingReads.isNotEmpty) {
      return;
    }

    final revision = _revision;

    final targets = notifications
        .where((notice) => notice.isUnread)
        .toList();

    if (targets.isEmpty) return;

    isBulkReading = true;
    notifyListeners();

    try {
      for (final notice in targets) {
        if (_disposed || revision != _revision) return;

        await markRead(notice);
      }
    } finally {
      if (!_disposed && revision == _revision) {
        isBulkReading = false;
        notifyListeners();
      }
    }
  }

  Future<bool> hideReadNotifications() async {
    final prefs = _prefs;
    final key = _hiddenKey;

    if (_disposed ||
        _token == null ||
        prefs == null ||
        key == null ||
        isHiding ||
        isBulkReading ||
        _pendingReads.isNotEmpty) {
      return false;
    }

    final targets = notifications
        .where((notice) => !notice.isUnread)
        .map((notice) => notice.id)
        .toSet();

    if (targets.isEmpty) return false;

    final revision = _revision;
    final updated = {..._hiddenIds, ...targets};

    isHiding = true;
    notifyListeners();

    try {
      final saved = await prefs.setStringList(
        key,
        updated.map((id) => id.toString()).toList(),
      );

      if (_disposed || revision != _revision) return false;

      if (!saved) {
        throw StateError('알림 삭제 기록을 저장하지 못했습니다.');
      }

      _hiddenIds
        ..clear()
        ..addAll(updated);

      return true;
    } finally {
      if (!_disposed && revision == _revision) {
        isHiding = false;
        notifyListeners();
      }
    }
  }

  Future<bool> hideNotification(int id) async {
    final prefs = _prefs;
    final key = _hiddenKey;

    if (_disposed ||
        _token == null ||
        prefs == null ||
        key == null ||
        isHiding ||
        isBulkReading ||
        _pendingReads.isNotEmpty ||
        !notifications.any((notice) => notice.id == id)) {
      return false;
    }

    final revision = _revision;
    final updated = {..._hiddenIds, id};

    isHiding = true;
    notifyListeners();

    try {
      final saved = await prefs.setStringList(
        key,
        updated.map((id) => id.toString()).toList(),
      );

      if (_disposed || revision != _revision) return false;

      if (!saved) {
        throw StateError('알림 삭제 기록을 저장하지 못했습니다.');
      }

      _hiddenIds
        ..clear()
        ..addAll(updated);

      return true;
    } finally {
      if (!_disposed && revision == _revision) {
        isHiding = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _revision++;

    _disconnectSocket();
    _api?.close();

    super.dispose();
  }
}
