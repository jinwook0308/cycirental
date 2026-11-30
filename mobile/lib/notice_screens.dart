import 'package:flutter/material.dart';

import 'app_user.dart';
import 'notice_store.dart';

String noticeDate(DateTime date) =>
    '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';

Future<void> showNotice(
  BuildContext context,
  AppNotice notice, {
  NoticeStore? store,
}) async {
  try {
    if (store != null) {
      notice = await store.loadDetail(notice);
    }
  } catch (error) {
    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('공지 조회 실패: $error')));
    return;
  }

  if (!context.mounted) return;

  if (store != null) {
    await store.markRead(notice);
  }

  if (!context.mounted) return;

  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (context) => Scaffold(
        appBar: AppBar(title: const Text('공지사항')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (notice.isImportant)
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEE9FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    '중요 공지',
                    style: TextStyle(
                      color: Color(0xFF6654D9),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              notice.title,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w800,
                color: Color(0xFF17203E),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '수정 ${noticeDate(notice.updatedAt)}',
              style: const TextStyle(fontSize: 12, color: Color(0xFF7182A1)),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            SelectableText(
              notice.body,
              style: const TextStyle(
                fontSize: 15,
                height: 1.8,
                color: Color(0xFF17203E),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class NoticesScreen extends StatefulWidget {
  const NoticesScreen({super.key, required this.store});

  final NoticeStore store;

  @override
  State<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends State<NoticesScreen> {
  bool importantOnly = false;
  bool unreadOnly = false;

  NoticeStore get store => widget.store;

  static const purple = Color(0xFF6654D9);
  static const ink = Color(0xFF17203E);
  static const muted = Color(0xFF7182A1);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('공지사항'),
      actions: [
        IconButton(
          tooltip: '공지 새로고침',
          onPressed: store.loadNotices,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final notices = store.notices
            .where(
              (notice) =>
                  (!importantOnly || notice.isImportant) &&
                  (!unreadOnly || store.isUnread(notice)),
            )
            .toList();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('전체'),
                    selected: !importantOnly && !unreadOnly,
                    onSelected: (_) {
                      setState(() {
                        importantOnly = false;
                        unreadOnly = false;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('중요 공지'),
                    selected: importantOnly,
                    onSelected: (_) {
                      setState(() {
                        importantOnly = true;
                        unreadOnly = false;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('읽지 않음'),
                    selected: unreadOnly,
                    onSelected: (_) {
                      setState(() {
                        importantOnly = false;
                        unreadOnly = true;
                      });
                    },
                  ),
                ],
              ),
            ),
            if (store.isLoading) const LinearProgressIndicator(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: store.loadNotices,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(18),
                  children: [
                    if (store.errorMessage != null)
                      Center(
                        child: TextButton(
                          onPressed: store.loadNotices,
                          child: const Text('공지 조회 실패. 다시 시도'),
                        ),
                      ),
                    if (notices.isEmpty &&
                        !store.isLoading &&
                        store.errorMessage == null)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            unreadOnly
                                ? '읽지 않은 공지가 없습니다.'
                                : importantOnly
                                ? '등록된 중요 공지가 없습니다.'
                                : '등록된 공지사항이 없습니다.',
                          ),
                        ),
                      ),
                    for (final notice in notices) noticeCard(notice),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    ),
  );

  Widget noticeCard(AppNotice notice) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    color: notice.isImportant ? const Color(0xFFF0EBFF) : Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(
        color: notice.isImportant
            ? const Color(0xFFC9BDF5)
            : const Color(0xFFDDE6F5),
      ),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => showNotice(context, notice, store: store),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (notice.isImportant) ...[
              const Row(
                children: [
                  Icon(Icons.push_pin_outlined, color: purple, size: 16),
                  SizedBox(width: 6),
                  Text(
                    '중요 공지',
                    style: TextStyle(
                      color: purple,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
            Text(
              notice.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: ink,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              notice.body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: muted, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  noticeDate(notice.updatedAt),
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
                const Spacer(),
                if (store.isUnread(notice)) ...[
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: purple,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                const Icon(
                  Icons.chevron_right_rounded,
                  color: purple,
                  size: 20,
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class AdminNoticesPanel extends StatelessWidget {
  const AdminNoticesPanel({super.key, required this.store, required this.user});

  final NoticeStore store;
  final AppUser user;

  void edit(BuildContext context, [AppNotice? notice]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NoticeEditor(store: store, user: user, notice: notice),
      ),
    );
  }

  Future<void> delete(BuildContext context, AppNotice notice) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('공지 삭제'),
        content: Text('${notice.title} 공지를 삭제하시겠어요?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (!context.mounted || confirmed != true) return;
    try {
      final removed = await store.submitDelete(notice, actor: user);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(removed ? '공지를 삭제했습니다.' : '공지 상태와 권한을 확인해 주세요.'),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('공지 삭제 실패: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!user.isAdmin) return const Center(child: Text('관리자만 공지를 관리할 수 있습니다.'));
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FilledButton.icon(
            onPressed: store.actionPending ? null : () => edit(context),
            icon: const Icon(Icons.add),
            label: const Text('공지 작성'),
          ),
          TextButton.icon(
            onPressed: store.isLoading || store.actionPending
                ? null
                : store.loadNotices,
            icon: const Icon(Icons.refresh),
            label: const Text('새로고침'),
          ),
          if (store.isLoading) const LinearProgressIndicator(),
          if (store.errorMessage != null)
            Text(
              store.errorMessage!,
              style: const TextStyle(color: Colors.red),
            ),
          const SizedBox(height: 12),
          if (store.notices.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('등록된 공지사항이 없습니다.'),
              ),
            ),
          for (final notice in store.notices)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notice.displayTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '수정 ${noticeDate(notice.updatedAt)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      notice.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        TextButton(
                          onPressed: () =>
                              showNotice(context, notice, store: store),
                          child: const Text('미리보기'),
                        ),
                        TextButton(
                          key: ValueKey('edit-notice-${notice.id}'),
                          onPressed: store.actionPending
                              ? null
                              : () => edit(context, notice),
                          child: const Text('수정'),
                        ),
                        TextButton(
                          key: ValueKey('delete-notice-${notice.id}'),
                          onPressed: store.actionPending
                              ? null
                              : () => delete(context, notice),
                          child: const Text('삭제'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class NoticeEditor extends StatefulWidget {
  const NoticeEditor({
    super.key,
    required this.store,
    required this.user,
    this.notice,
  });

  final NoticeStore store;
  final AppUser user;
  final AppNotice? notice;

  @override
  State<NoticeEditor> createState() => _NoticeEditorState();
}

class _NoticeEditorState extends State<NoticeEditor> {
  final form = GlobalKey<FormState>();
  late final TextEditingController title;
  late final TextEditingController body;
  late bool important;

  @override
  void initState() {
    super.initState();
    title = TextEditingController(text: widget.notice?.title ?? '');
    body = TextEditingController(text: widget.notice?.body ?? '');
    important = widget.notice?.isImportant ?? false;
  }

  @override
  void dispose() {
    title.dispose();
    body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.notice == null ? '공지 작성' : '공지 수정')),
    body: !widget.user.isAdmin
        ? const Center(child: Text('관리자 계정으로 로그인해 주세요.'))
        : Form(
            key: form,
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                TextFormField(
                  key: const Key('notice-title'),
                  controller: title,
                  maxLength: 200,
                  decoration: const InputDecoration(labelText: '공지 제목'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? '제목을 입력해 주세요.'
                      : null,
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('중요 공지'),
                  subtitle: const Text('홈에서 일반 공지보다 먼저 표시합니다.'),
                  value: important,
                  onChanged: (value) => setState(() => important = value),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('notice-body'),
                  controller: body,
                  minLines: 6,
                  maxLines: null,
                  maxLength: 10000,
                  decoration: const InputDecoration(labelText: '공지 내용'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? '내용을 입력해 주세요.'
                      : null,
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () {
                    if (!form.currentState!.validate()) return;

                    final now = DateTime.now();

                    final preview = AppNotice(
                      id: widget.notice?.id ?? 0,
                      title: title.text.trim(),
                      body: body.text.trim(),
                      isImportant: important,
                      createdAt: widget.notice?.createdAt ?? now,
                      updatedAt: now,
                    );

                    showNotice(context, preview);
                  },
                  icon: const Icon(Icons.visibility_outlined),
                  label: const Text('미리보기'),
                ),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: () async {
                    if (widget.store.actionPending) return;
                    if (!form.currentState!.validate()) return;

                    try {
                      final saved = await widget.store.submitSave(
                        actor: widget.user,
                        original: widget.notice,
                        title: title.text,
                        body: body.text,
                        isImportant: important,
                      );

                      if (!mounted) return;

                      if (saved) {
                        Navigator.pop(context);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('공지 내용과 권한을 확인해 주세요.')),
                        );
                      }
                    } catch (error) {
                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('공지 저장 실패: $error')),
                      );
                    }
                  },
                  child: const Text('저장'),
                ),
              ],
            ),
          ),
  );
}
