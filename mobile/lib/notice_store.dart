import 'notice_api.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'dart:collection';

import 'package:flutter/foundation.dart';

import 'app_user.dart';

class AppNotice {
  const AppNotice({
    required this.id,
    required this.title,
    required this.body,
    required this.isImportant,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AppNotice.fromJson(Map<String, dynamic> json) {
    return AppNotice(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      body: json['content'] as String,
      isImportant: json['important'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
      updatedAt: DateTime.parse(json['updatedAt'] as String).toLocal(),
    );
  }

  final int id;
  final String title;
  final String body;
  final bool isImportant;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get displayTitle => isImportant ? '[중요] $title' : title;
}

// Local UI data. Replace these operations with the notice API when available.
class NoticeStore extends ChangeNotifier {
  NoticeStore({NoticeApi? api}) : _api = api {
    if (_api != null) return;
    final now = DateTime.now();
    _notices.addAll([
      AppNotice(
        id: 1,
        title: '학과 물품 이용 안내',
        body:
            '대여 신청은 관리자 승인 후 이용할 수 있습니다.\n최대 대여 기간은 14일이며, 반납은 관리자 확인 후 완료됩니다.',
        isImportant: true,
        createdAt: now,
        updatedAt: now,
      ),
      AppNotice(
        id: 2,
        title: '반납 일정 확인 안내',
        body:
            '내 대여 화면에서 반납 예정일을 확인해 주세요.\n물품을 전달한 뒤 반납 요청을 하고 관리자 확인을 기다려 주세요.',
        isImportant: false,
        createdAt: now,
        updatedAt: now,
      ),
    ]);
  }

  final List<AppNotice> _notices = [];
  int _nextId = 3;
  final NoticeApi? _api;
  String? _token;
  bool _isAdmin = false;
  bool _disposed = false;
  int _revision = 0;

  final Map<int, String> _readVersions = {};
  SharedPreferences? _readPrefs;
  String? _readPrefix;
  Future<void>? _readLoad;
  int _readRevision = 0;
  bool _readReady = false;

  String _noticeVersion(AppNotice notice) =>
      notice.updatedAt.toUtc().toIso8601String();

  bool isUnread(AppNotice notice) {
    return _readReady && _readVersions[notice.id] != _noticeVersion(notice);
  }

  int get unreadImportantCount =>
      _notices.where((notice) => notice.isImportant && isUnread(notice)).length;

  bool get hasUnreadNormal =>
      _notices.any((notice) => !notice.isImportant && isUnread(notice));

  int get unreadCount => _notices.where(isUnread).length;

  Future<void> _restoreReadState(String prefix, int revision) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (_disposed || revision != _readRevision) return;

      _readPrefs = prefs;

      for (final key in prefs.getKeys()) {
        if (!key.startsWith(prefix)) continue;

        final id = int.tryParse(key.substring(prefix.length));
        final version = prefs.getString(key);

        if (id != null && version != null) {
          _readVersions[id] = version;
        }
      }
    } catch (error) {
      debugPrint('공지 읽음 기록 조회 실패: $error');
    } finally {
      if (!_disposed && revision == _readRevision) {
        _readReady = true;
        notifyListeners();
      }
    }
  }

  Future<void> markRead(AppNotice notice) async {
    final revision = _readRevision;

    await _readLoad;

    if (_disposed ||
        revision != _readRevision ||
        !_readReady ||
        _readPrefix == null) {
      return;
    }

    final version = _noticeVersion(notice);

    if (_readVersions[notice.id] == version) return;

    _readVersions[notice.id] = version;

    final key = '$_readPrefix${notice.id}';
    final prefs = _readPrefs;

    notifyListeners();

    try {
      if (prefs != null) {
        final saved = await prefs.setString(key, version);

        if (!saved) {
          debugPrint('공지 읽음 기록 저장 실패');
        }
      }
    } catch (error) {
      debugPrint('공지 읽음 기록 저장 실패: $error');
    }
  }

  bool isLoading = false;
  bool actionPending = false;
  String? errorMessage;

  void setSession(String? token, {bool isAdmin = false, String? accountId}) {
    _revision++;
    _token = token;
    _isAdmin = token != null && isAdmin;
    isLoading = false;
    actionPending = false;
    errorMessage = null;

    _readRevision++;
    _readVersions.clear();
    _readPrefs = null;
    _readPrefix = null;
    _readLoad = null;
    _readReady = false;

    if (_api != null && token != null && accountId != null && !isAdmin) {
      final prefix = 'notice_read_${Uri.encodeComponent(accountId)}_';

      _readPrefix = prefix;
      _readLoad = _restoreReadState(prefix, _readRevision);
    }
  }

  Future<void> loadNotices() async {
    final api = _api;

    if (api == null || _disposed || isLoading || actionPending) {
      return;
    }

    final revision = ++_revision;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final rows = await api.fetchNotices();
      final loaded = rows.map(AppNotice.fromJson).toList();

      if (_disposed || revision != _revision) return;

      _notices
        ..clear()
        ..addAll(loaded);
    } catch (error) {
      if (!_disposed && revision == _revision) {
        errorMessage = '공지를 불러오지 못했습니다: $error';
      }
    } finally {
      if (!_disposed && revision == _revision) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<bool> submitSave({
    required AppUser actor,
    AppNotice? original,
    required String title,
    required String body,
    required bool isImportant,
  }) async {
    final api = _api;

    if (api == null) {
      return save(
        actor: actor,
        original: original,
        title: title,
        body: body,
        isImportant: isImportant,
      );
    }

    final token = _token;

    if (_disposed ||
        !actor.isAdmin ||
        !_isAdmin ||
        token == null ||
        actionPending ||
        title.trim().isEmpty ||
        title.trim().length > 200 ||
        body.trim().isEmpty ||
        body.trim().length > 10000) {
      return false;
    }

    final revision = ++_revision;
    isLoading = false;
    actionPending = true;
    notifyListeners();

    try {
      final row = await api.saveNotice(
        token: token,
        id: original?.id,
        title: title,
        body: body,
        isImportant: isImportant,
      );

      final notice = AppNotice.fromJson(row);

      if (_disposed || revision != _revision) return false;

      _notices.removeWhere((value) => value.id == notice.id);
      _notices.add(notice);

      return true;
    } finally {
      if (!_disposed && revision == _revision) {
        actionPending = false;
        notifyListeners();
      }
    }
  }

  Future<bool> submitDelete(AppNotice notice, {required AppUser actor}) async {
    final api = _api;

    if (api == null) {
      return delete(notice, actor: actor);
    }

    final token = _token;

    if (_disposed ||
        !actor.isAdmin ||
        !_isAdmin ||
        token == null ||
        actionPending) {
      return false;
    }

    final revision = ++_revision;
    isLoading = false;
    actionPending = true;
    notifyListeners();

    try {
      await api.deleteNotice(token, notice.id);

      if (_disposed || revision != _revision) return false;

      _notices.removeWhere((value) => value.id == notice.id);

      return true;
    } finally {
      if (!_disposed && revision == _revision) {
        actionPending = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _api?.close();
    super.dispose();
  }

  UnmodifiableListView<AppNotice> get notices {
    final sorted = List<AppNotice>.of(_notices)
      ..sort((a, b) {
        if (a.isImportant != b.isImportant) return a.isImportant ? -1 : 1;
        final byDate = b.createdAt.compareTo(a.createdAt);
        return byDate != 0 ? byDate : b.id.compareTo(a.id);
      });
    return UnmodifiableListView(sorted);
  }

  AppNotice? get featured => notices.firstOrNull;

  Future<AppNotice> loadDetail(AppNotice notice) async {
    final api = _api;
    if (api == null) return notice;

    final row = await api.fetchNotice(notice.id);
    return AppNotice.fromJson(row);
  }

  bool save({
    required AppUser actor,
    AppNotice? original,
    required String title,
    required String body,
    required bool isImportant,
  }) {
    if (!actor.isAdmin ||
        title.trim().isEmpty ||
        title.trim().length > 200 ||
        body.trim().isEmpty ||
        body.trim().length > 10000) {
      return false;
    }
    final index = original == null
        ? -1
        : _notices.indexWhere((notice) => notice.id == original.id);
    if (original != null && index == -1) return false;
    final now = DateTime.now();
    final notice = AppNotice(
      id: original?.id ?? _nextId++,
      title: title.trim(),
      body: body.trim(),
      isImportant: isImportant,
      createdAt: original?.createdAt ?? now,
      updatedAt: now,
    );
    if (original == null) {
      _notices.add(notice);
    } else {
      _notices[index] = notice;
    }
    notifyListeners();
    return true;
  }

  bool delete(AppNotice notice, {required AppUser actor}) {
    if (!actor.isAdmin) return false;
    final before = _notices.length;
    _notices.removeWhere((candidate) => candidate.id == notice.id);
    if (_notices.length == before) return false;
    notifyListeners();
    return true;
  }
}
