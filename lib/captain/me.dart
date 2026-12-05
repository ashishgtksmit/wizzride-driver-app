import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'api.dart';
import 'capture.dart';
import 'i18n.dart';
import 'theme.dart';
import 'trips.dart';

/// Control room number (company support line, not a passenger's).
const kControlRoom = '+917478493874';

/// i18n key for an API error (raw server text for refusals the old system words itself).
String errorText(BuildContext context, Object e) {
  if (e is! ApiException) return context.t('generic_error');
  if (e.code == 'NO_INTERNET') return context.t('no_internet');
  if (e.code == 'LEAVE_REFUSED') return e.message;
  return context.t(kStrings['en']!.containsKey('err_${e.code}') ? 'err_${e.code}' : 'generic_error');
}

/// Loads [load] once, with a spinner, an error + retry, and pull-to-refresh.
class Loaded<T> extends StatefulWidget {
  const Loaded({super.key, required this.load, required this.builder, required this.onLoggedOut});
  final Future<T> Function() load;
  final List<Widget> Function(BuildContext context, T data, VoidCallback reload) builder;
  final VoidCallback onLoggedOut;

  @override
  State<Loaded<T>> createState() => _LoadedState<T>();
}

class _LoadedState<T> extends State<Loaded<T>> {
  late Future<T> _f = _run();

  Future<T> _run() => widget.load().catchError((Object e) {
        if (e is ApiException && e.loggedOut) widget.onLoggedOut();
        throw e;
      });

  // Block body: an arrow would return the Future to setState, which Flutter rejects.
  void _reload() => setState(() {
        _f = _run();
      });

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
        future: _f,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator(color: C.cyan));
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(errorText(context, snap.error!), textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  OutlinedButton(onPressed: _reload, child: Text(context.t('retry'))),
                ]),
              ),
            );
          }
          return RefreshIndicator(
            color: C.cyan,
            onRefresh: () async => _reload(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 180),
              children: widget.builder(context, snap.data as T, _reload),
            ),
          );
        },
      );
}

Widget _label(BuildContext context, String key) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
      child: Text(context.t(key),
          style: Theme.of(context).textTheme.labelMedium?.copyWith(color: C.muted, letterSpacing: 1.2, fontWeight: FontWeight.w700)),
    );

String _date(BuildContext context, String? ymd) {
  if (ymd == null || ymd.isEmpty) return '—';
  final d = DateTime.tryParse(ymd);
  return d == null ? ymd : DateFormat('d MMM yyyy', LangScope.of(context).value).format(d);
}

/// Ratings tab: averages, star split and recent passenger comments.
class RatingsTab extends StatelessWidget {
  const RatingsTab({super.key, required this.api, required this.onLoggedOut});
  final Api api;
  final VoidCallback onLoggedOut;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Loaded<Map<String, dynamic>>(
      load: api.ratings,
      onLoggedOut: onLoggedOut,
      builder: (context, r, _) {
        final count = (r['count'] as num? ?? 0).toInt();
        if (count == 0) return [Padding(padding: const EdgeInsets.only(top: 80), child: Text(context.t('ratings_none'), textAlign: TextAlign.center))];
        final stars = (r['stars'] as Map).map((k, v) => MapEntry(int.parse('$k'), (v as num).toInt()));
        final top = stars.values.fold<int>(1, (a, b) => b > a ? b : a);
        final cats = (r['categories'] as Map).cast<String, dynamic>();
        return [
          Text(context.t('tab_ratings'), style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          CardBox(
            child: Row(children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${r['overall'] ?? '—'}', key: const Key('rating_overall'), style: tt.displaySmall?.copyWith(fontWeight: FontWeight.w800)),
                Text(context.t('ratings_count', {'n': '$count'}), style: tt.bodySmall?.copyWith(color: C.muted)),
              ]),
              const SizedBox(width: 20),
              Expanded(
                child: Column(children: [
                  for (var s = 5; s >= 1; s--)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(children: [
                        SizedBox(width: 14, child: Text('$s', style: tt.bodySmall)),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(value: (stars[s] ?? 0) / top, minHeight: 6, color: C.deepCyan, backgroundColor: C.bg),
                          ),
                        ),
                      ]),
                    ),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          CardBox(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Column(children: [
              for (final c in ['behaviour', 'punctuality', 'cleanliness', 'car_condition'])
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.t('cat_$c')),
                  trailing: Text('${cats[c] ?? '—'} ★', style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                ),
            ]),
          ),
          _label(context, 'what_passengers_said'),
          for (final c in (r['recent'] as List).cast<Map>())
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CardBox(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${'★' * ((c['rating'] as num?)?.toInt() ?? 0)} · ${c['name']} · ${_date(context, c['date'] as String?)}',
                      style: tt.bodySmall?.copyWith(color: C.deepCyan, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text('${c['comment']}', style: tt.bodyLarge),
                ]),
              ),
            ),
        ];
      },
    );
  }
}

/// Menu → My profile.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.api, required this.onLoggedOut});
  final Api api;
  final VoidCallback onLoggedOut;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(context.t('my_profile'))),
      body: Loaded<Map<String, dynamic>>(
        load: api.profile,
        onLoggedOut: onLoggedOut,
        builder: (context, p, _) {
          final car = p['car'] as Map?;
          Widget row(String key, String? value) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.t(key), style: tt.bodyMedium?.copyWith(color: C.muted)),
                subtitle: Text(value == null || value.isEmpty ? '—' : value, style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: C.ink)),
              );
          return [
            CardBox(
              child: Row(children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: const Color(0xFFE3F7FB),
                  foregroundImage: p['photo'] == null ? null : NetworkImage(p['photo'] as String),
                  child: const Icon(Icons.person, color: C.deepCyan, size: 34),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${p['name']}', style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                    Text(context.t('captain_id', {'id': '${p['captain_id']}'}), style: tt.bodyMedium?.copyWith(color: C.muted)),
                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            CardBox(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Column(children: [
                row('profile_car', car == null ? null : '${car['number']} · ${car['type']}'),
                row('profile_trips', '${p['trips_completed']}'),
                row('profile_joined', p['joined'] == null ? null : _date(context, p['joined'] as String)),
                row('profile_licence', p['licence_no'] as String?),
                row('profile_blood', p['blood_group'] as String?),
                row('profile_emergency', p['emergency_contact'] as String?),
              ]),
            ),
            const SizedBox(height: 12),
            Text(context.t('profile_change_note'), style: tt.bodySmall?.copyWith(color: C.muted), textAlign: TextAlign.center),
          ];
        },
      ),
    );
  }
}

/// Menu → My documents: the car's papers with their expiry dates.
class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key, required this.api, required this.onLoggedOut});
  final Api api;
  final VoidCallback onLoggedOut;

  static const _look = {
    'ok': (Color(0xFFE6F3EA), Color(0xFF1E7B45), Icons.check_circle_outline),
    'soon': (Color(0xFFFDF1DC), Color(0xFF8A5300), Icons.schedule),
    'expired': (Color(0xFFFBE9EA), C.red, Icons.error_outline),
    'missing': (C.bg, C.muted, Icons.help_outline),
  };

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(context.t('my_documents'))),
      body: Loaded<Map<String, dynamic>>(
        load: api.profile,
        onLoggedOut: onLoggedOut,
        builder: (context, p, _) {
          final docs = (p['documents'] as List).cast<Map>();
          if (docs.isEmpty) return [Padding(padding: const EdgeInsets.only(top: 80), child: Text(context.t('docs_none'), textAlign: TextAlign.center))];
          return [
            if (p['car'] != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text('${(p['car'] as Map)['number']} · ${(p['car'] as Map)['type']}', style: tt.titleMedium?.copyWith(color: C.muted)),
              ),
            for (final d in docs)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: CardBox(
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${d['label']}', style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(d['expiry'] == null ? context.t('doc_no_date') : context.t('doc_valid_till', {'date': _date(context, d['expiry'] as String)}),
                            style: tt.bodyMedium?.copyWith(color: C.muted)),
                      ]),
                    ),
                    _chip(context, '${d['state']}', (d['days_left'] as num?)?.toInt()),
                  ]),
                ),
              ),
            Text(context.t('docs_note'), style: tt.bodySmall?.copyWith(color: C.muted), textAlign: TextAlign.center),
          ];
        },
      ),
    );
  }

  Widget _chip(BuildContext context, String state, int? days) {
    final (bg, fg, icon) = _look[state] ?? _look['missing']!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 16, color: fg),
        const SizedBox(width: 4),
        Text(context.t('doc_$state', {'n': '${days ?? 0}'}), style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 13)),
      ]),
    );
  }
}

/// Menu → Leave requests / Calendar: upcoming and past leave, and a new request.
class LeaveScreen extends StatelessWidget {
  const LeaveScreen({super.key, required this.api, required this.onLoggedOut});
  final Api api;
  final VoidCallback onLoggedOut;

  static const _status = {
    'APPROVED': (Color(0xFFE6F3EA), Color(0xFF1E7B45)),
    'REJECTED': (Color(0xFFFBE9EA), C.red),
  };

  static String _statusText(BuildContext context, String s) {
    final key = 'leave_${s.toLowerCase()}';
    return kStrings['en']!.containsKey(key) ? context.t(key) : s; // other statuses the team uses: shown as written
  }

  Future<void> _apply(BuildContext context, VoidCallback reload) async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 120)),
      helpText: context.t('leave_pick_dates'),
    );
    if (range == null || !context.mounted) return;
    final reason = TextEditingController();
    final send = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(c.t('leave_new')),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${DateFormat('d MMM').format(range.start)} – ${DateFormat('d MMM yyyy').format(range.end)}',
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          TextField(key: const Key('leave_reason'), controller: reason, maxLength: 500, minLines: 2, maxLines: 4,
              decoration: InputDecoration(labelText: c.t('leave_reason'))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(c.t('cancel'))),
          FilledButton(
            key: const Key('leave_send'),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.pop(c, true),
            child: Text(c.t('send')),
          ),
        ],
      ),
    );
    if (send != true || !context.mounted) return;
    if (reason.text.trim().length < 3) return showMessage(context, context.t('leave_reason_needed'));
    try {
      await api.applyLeave(range.start, range.end, reason.text.trim());
      if (context.mounted) showMessage(context, context.t('leave_sent'));
      reload();
    } on ApiException catch (e) {
      if (e.loggedOut) return onLoggedOut();
      if (context.mounted) showMessage(context, errorText(context, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(context.t('leave_requests'))),
      body: Loaded<List<Map<String, dynamic>>>(
        load: api.leaves,
        onLoggedOut: onLoggedOut,
        builder: (context, leaves, reload) {
          final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
          final upcoming = leaves.where((l) => '${l['end']}'.compareTo(today) >= 0).toList();
          final past = leaves.where((l) => '${l['end']}'.compareTo(today) < 0).toList();
          Widget card(Map l) {
            final (bg, fg) = _status['${l['status']}'] ?? (const Color(0xFFFDF1DC), const Color(0xFF8A5300));
            final s = '${l['start']}' == '${l['end']}'
                ? _date(context, '${l['start']}')
                : '${_date(context, '${l['start']}')} – ${_date(context, '${l['end']}')}';
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CardBox(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s, style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      Text('${context.t('leave_days', {'n': '${l['days']}'})} · ${l['reason']}',
                          maxLines: 2, overflow: TextOverflow.ellipsis, style: tt.bodyMedium?.copyWith(color: C.muted)),
                    ]),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
                    child: Text(_statusText(context, '${l['status']}'), style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 13)),
                  ),
                ]),
              ),
            );
          }

          return [
            FilledButton.icon(
              key: const Key('leave_new'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52), backgroundColor: C.cyan, foregroundColor: C.ink),
              onPressed: () => _apply(context, reload),
              icon: const Icon(Icons.event_busy_outlined),
              label: Text(context.t('leave_new')),
            ),
            _label(context, 'leave_upcoming'),
            if (upcoming.isEmpty) Text(context.t('leave_none'), style: tt.bodyMedium?.copyWith(color: C.muted)),
            for (final l in upcoming) card(l),
            if (past.isNotEmpty) _label(context, 'leave_past'),
            for (final l in past) card(l),
          ];
        },
      ),
    );
  }
}

/// SOS: pick what happened → urgent email to the team with location; or call the control room.
Future<void> showSos(BuildContext context, Api api, Capture capture, VoidCallback onLoggedOut) {
  const kinds = [
    ('emergency', Icons.emergency_outlined),
    ('accident', Icons.car_crash_outlined),
    ('breakdown', Icons.build_outlined),
    ('landslide', Icons.terrain_outlined),
    ('delay', Icons.schedule_outlined),
  ];
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheet) {
      final tt = Theme.of(sheet).textTheme;
      Future<void> send(String kind) async {
        final ok = await showDialog<bool>(
          context: sheet,
          builder: (c) => AlertDialog(
            title: Text(c.t('sos_confirm', {'kind': c.t('sos_$kind')})),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c, false), child: Text(c.t('cancel'))),
              FilledButton(
                key: const Key('sos_send'),
                style: FilledButton.styleFrom(minimumSize: const Size(0, 44), backgroundColor: C.red, foregroundColor: Colors.white),
                onPressed: () => Navigator.pop(c, true),
                child: Text(c.t('send')),
              ),
            ],
          ),
        );
        if (ok != true || !sheet.mounted) return;
        final loc = await capture.location().catchError((_) => null);
        try {
          await api.sos(kind, loc?.$1, loc?.$2);
          if (sheet.mounted) Navigator.pop(sheet);
          if (context.mounted) {
            capture.play('voice_sos_sent_${LangScope.of(context).value}.mp3');
            showMessage(context, context.t('sos_sent'));
          }
        } on ApiException catch (e) {
          if (e.loggedOut) return onLoggedOut();
          if (sheet.mounted) showMessage(sheet, '${errorText(sheet, e)} ${sheet.t('sos_call_instead')}');
        }
      }

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(sheet.t('sos_title'), style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(sheet.t('sos_sub'), style: tt.bodyMedium?.copyWith(color: C.muted)),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const Key('sos_call'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56), backgroundColor: C.red, foregroundColor: Colors.white),
              onPressed: () => launchUrl(Uri(scheme: 'tel', path: kControlRoom)),
              icon: const Icon(Icons.call),
              label: Text(sheet.t('sos_call')),
            ),
            const SizedBox(height: 12),
            for (final (kind, icon) in kinds)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OutlinedButton.icon(
                  key: Key('sos_$kind'),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52), alignment: Alignment.centerLeft),
                  onPressed: () => send(kind),
                  icon: Icon(icon),
                  label: Text(sheet.t('sos_$kind')),
                ),
              ),
            Text(sheet.t('sos_112'), textAlign: TextAlign.center, style: tt.bodySmall?.copyWith(color: C.muted)),
          ]),
        ),
      );
    },
  );
}
