import 'package:flutter/material.dart';

import 'api.dart';
import 'i18n.dart';
import 'me.dart';
import 'theme.dart';
import 'trips.dart';

/// The Wall's posts, shared by the Wall tab and the Home card.
class WallController extends ChangeNotifier {
  WallController(this.api, this.onLoggedOut);
  final Api api;
  final VoidCallback onLoggedOut;

  List<Map<String, dynamic>> posts = [];
  Object? error;
  bool loading = false;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  /// What Home shows: the newest road alert, else the pinned HQ post.
  Map<String, dynamic>? get highlight =>
      posts.where((p) => p['kind'] == 'alert').firstOrNull ?? posts.where((p) => p['pinned'] == true).firstOrNull;

  Future<void> refresh() => _run(api.wall);

  /// Runs a change; returns an error text for a snackbar, or null.
  Future<String?> act(BuildContext context, Future<List<Map<String, dynamic>>> Function() job) async {
    final err = await _run(job);
    return err == null || !context.mounted ? null : errorText(context, err);
  }

  Future<Object?> _run(Future<List<Map<String, dynamic>>> Function() job) async {
    loading = true;
    notifyListeners();
    try {
      posts = await job();
      error = null;
      return null;
    } on ApiException catch (e) {
      if (e.loggedOut) onLoggedOut();
      error = e;
      return e;
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}

String _ago(BuildContext context, String? ts) {
  final t = ts == null ? null : DateTime.tryParse(ts.replaceFirst(' ', 'T'));
  if (t == null) return '';
  final m = DateTime.now().difference(t).inMinutes;
  if (m < 1) return context.t('just_now');
  if (m < 60) return context.t('min_ago', {'n': '$m'});
  if (m < 60 * 24) return context.t('hours_ago', {'n': '${m ~/ 60}'});
  return context.t('days_ago', {'n': '${m ~/ (60 * 24)}'});
}

/// One Wall post.
class PostCard extends StatelessWidget {
  const PostCard({super.key, required this.post, this.wall});
  final Map<String, dynamic> post;
  final WallController? wall; // null on Home: no actions there

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final alert = post['kind'] == 'alert';
    final hq = post['kind'] == 'hq';
    final id = post['id'] as int;
    final w = wall;
    Future<void> run(Future<List<Map<String, dynamic>>> Function() job) async {
      final err = await w!.act(context, job);
      if (err != null && context.mounted) showMessage(context, err);
    }

    return CardBox(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: hq ? C.ink : (alert ? const Color(0xFFFDF1DC) : const Color(0xFFE3F7FB)),
            child: Text('${post['initials']}',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: hq ? Colors.white : (alert ? const Color(0xFF8A5300) : C.deepCyan))),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${post['author']}', style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              Text(
                [
                  if (post['pinned'] == true) context.t('pinned'),
                  if (alert) context.t('road_alert'),
                  _ago(context, post['created_at'] as String?),
                ].join(' · '),
                style: tt.bodySmall?.copyWith(color: alert ? const Color(0xFF8A5300) : C.muted, fontWeight: alert ? FontWeight.w700 : null),
              ),
            ]),
          ),
          if (w != null && !hq)
            PopupMenuButton<String>(
              key: Key('post_menu_$id'),
              tooltip: context.t('more'),
              onSelected: (v) async {
                if (v == 'delete') return run(() => w.api.wallDelete(id));
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: Text(c.t('report_confirm')),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(c, false), child: Text(c.t('cancel'))),
                      FilledButton(
                        key: const Key('report_yes'),
                        style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                        onPressed: () => Navigator.pop(c, true),
                        child: Text(c.t('report')),
                      ),
                    ],
                  ),
                );
                if (ok == true) {
                  await run(() => w.api.wallReport(id));
                  if (context.mounted) showMessage(context, context.t('reported_thanks'));
                }
              },
              itemBuilder: (c) => [
                if (post['mine'] == true) PopupMenuItem(value: 'delete', child: Text(c.t('delete_post'))),
                if (post['mine'] != true && post['reported'] != true) PopupMenuItem(value: 'report', child: Text(c.t('report'))),
              ],
            ),
        ]),
        const SizedBox(height: 10),
        Text('${post['text']}', style: tt.bodyLarge?.copyWith(height: 1.45)),
        if (w != null) ...[
          const SizedBox(height: 6),
          TextButton.icon(
            key: Key('like_$id'),
            style: TextButton.styleFrom(minimumSize: const Size(0, 44), foregroundColor: post['liked'] == true ? C.red : C.muted),
            onPressed: () => run(() => w.api.wallLike(id)),
            icon: Icon(post['liked'] == true ? Icons.favorite : Icons.favorite_border, size: 20),
            label: Text('${post['likes']}'),
          ),
        ],
      ]),
    );
  }
}

/// The Wall tab: share box on top, then the posts.
class WallTab extends StatelessWidget {
  const WallTab({super.key, required this.wall});
  final WallController wall;

  Future<void> _compose(BuildContext context, String kind) async {
    final text = TextEditingController();
    final send = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (s) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(s).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(s.t(kind == 'alert' ? 'new_alert' : 'new_post'), style: Theme.of(s).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(s.t(kind == 'alert' ? 'alert_hint' : 'post_hint'), style: const TextStyle(color: C.muted)),
          const SizedBox(height: 12),
          TextField(key: const Key('post_text'), controller: text, autofocus: true, maxLength: 500, minLines: 3, maxLines: 6),
          FilledButton(
            key: const Key('post_send'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52), backgroundColor: C.cyan, foregroundColor: C.ink),
            onPressed: () => Navigator.pop(s, true),
            child: Text(s.t('post_button')),
          ),
        ]),
      ),
    );
    if (send != true || !context.mounted) return;
    final err = await wall.act(context, () => wall.api.wallPost(kind, text.text.trim()));
    if (err != null && context.mounted) showMessage(context, err);
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return RefreshIndicator(
      color: C.cyan,
      onRefresh: wall.refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 180),
        children: [
          Text(context.t('tab_wall'), style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('new_post'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: () => _compose(context, 'post'),
                icon: const Icon(Icons.edit_outlined),
                label: Text(context.t('new_post')),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('new_alert'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52), foregroundColor: const Color(0xFF8A5300)),
                onPressed: () => _compose(context, 'alert'),
                icon: const Icon(Icons.warning_amber_rounded),
                label: Text(context.t('new_alert')),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          if (wall.posts.isEmpty && wall.loading) const Center(child: CircularProgressIndicator(color: C.cyan)),
          if (wall.posts.isEmpty && wall.error != null)
            Text(errorText(context, wall.error!), textAlign: TextAlign.center, style: tt.bodyLarge?.copyWith(color: C.muted)),
          for (final p in wall.posts) Padding(padding: const EdgeInsets.only(bottom: 10), child: PostCard(post: p, wall: wall)),
        ],
      ),
    );
  }
}

/// "From the Wall" on Home: the newest road alert, else the pinned HQ post.
class WallHomeCard extends StatelessWidget {
  const WallHomeCard({super.key, required this.wall, required this.onOpen});
  final WallController wall;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final p = wall.highlight;
    if (p == null) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
        child: Text(context.t('from_the_wall'),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: C.muted, letterSpacing: 1.2, fontWeight: FontWeight.w700)),
      ),
      InkWell(key: const Key('wall_home_card'), borderRadius: BorderRadius.circular(20), onTap: onOpen, child: PostCard(post: p)),
    ]);
  }
}
