import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../WizzShare_Home_Pages/QRScanner.dart';
import 'api.dart';
import 'i18n.dart';
import 'theme.dart';

/// Today's trip, shared by the Home card and the Passengers tab.
class TripController extends ChangeNotifier {
  TripController(this.api, this.onLoggedOut);
  final Api api;
  final VoidCallback onLoggedOut;

  Today? today;
  String? errorKey;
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

  Future<void> refresh() async {
    loading = true;
    notifyListeners();
    try {
      today = await api.today();
      errorKey = null;
    } on ApiException catch (e) {
      if (e.loggedOut) return onLoggedOut();
      errorKey = e.code == 'NO_INTERNET' ? 'no_internet' : 'could_not_load';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Runs a passenger action, then reloads the trip. Returns an i18n key for an error, or null.
  Future<String?> act(Future<void> Function() job) async {
    try {
      await job();
      await refresh();
      return api.pending.value > 0 ? 'saved_offline' : null; // saved on the phone, sent when back online
    } on ApiException catch (e) {
      if (e.loggedOut) {
        onLoggedOut();
        return null;
      }
      if (e.code == 'NO_INTERNET') return 'no_internet';
      return kStrings['en']!.containsKey('err_${e.code}') ? 'err_${e.code}' : 'generic_error';
    }
  }
}

void showMessage(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  // Right margin keeps the message clear of the SOS and voice buttons.
  ..showSnackBar(SnackBar(content: Text(text), margin: const EdgeInsets.fromLTRB(16, 0, 104, 16)));

/// The dark "Today's trip" card on Home.
class TripCard extends StatelessWidget {
  const TripCard({super.key, required this.trips, required this.onViewPassengers});
  final TripController trips;
  final VoidCallback onViewPassengers;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final trip = trips.today?.current;
    final label = tt.labelMedium?.copyWith(color: Colors.white54, letterSpacing: 1.2, fontWeight: FontWeight.w700);
    final white = tt.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700);

    Widget body;
    if (trips.today == null && trips.errorKey == null) {
      body = const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator(color: C.cyan)));
    } else if (trip == null) {
      body = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.t(trips.errorKey ?? 'no_trip'), style: tt.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        if (trips.errorKey == null) Text(context.t('no_trip_sub'), style: tt.bodyMedium?.copyWith(color: Colors.white70)),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          key: const Key('trip_refresh'),
          style: OutlinedButton.styleFrom(foregroundColor: C.cyan, side: const BorderSide(color: C.cyan)),
          onPressed: trips.loading ? null : trips.refresh,
          icon: const Icon(Icons.refresh_rounded),
          label: Text(context.t('retry')),
        ),
      ]);
    } else {
      final total = trip.total;
      final boarded = trip.boarded;
      body = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(trip.from, style: tt.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800))),
          const Icon(Icons.arrow_forward_rounded, color: C.cyan),
          const SizedBox(width: 8),
          Expanded(
            child: Text(trip.to,
                textAlign: TextAlign.end, style: tt.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
        ]),
        const Divider(color: Colors.white24, height: 32),
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.t('departure'), style: label),
              const SizedBox(height: 4),
              Text(trip.departure, style: white),
            ]),
          ),
          if (trip.title.isNotEmpty)
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(context.t('route'), style: label),
                const SizedBox(height: 4),
                Text(trip.title, style: white, maxLines: 2, overflow: TextOverflow.ellipsis),
              ]),
            ),
        ]),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: Text(context.t('passengers_boarded'), style: tt.bodyLarge?.copyWith(color: Colors.white70))),
          Text(context.t('boarded_of', {'n': '$boarded', 't': '$total'}), style: white),
        ]),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: total == 0 ? 0 : boarded / total,
            minHeight: 8,
            color: C.cyan,
            backgroundColor: Colors.white12,
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          key: const Key('view_passengers'),
          onPressed: onViewPassengers,
          icon: const Icon(Icons.people_outline_rounded),
          label: Text(context.t('view_passengers')),
        ),
      ]);
    }

    return CardBox(
      dark: true,
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.near_me_outlined, color: Colors.white54, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(context.t('todays_trip'), style: label)),
          if (trip != null) TypeBadge(type: trip.type, dark: true),
        ]),
        const SizedBox(height: 16),
        body,
      ]),
    );
  }
}

/// The Passengers tab: board, call, no-show and drop.
class PassengersTab extends StatelessWidget {
  const PassengersTab({super.key, required this.trips});
  final TripController trips;

  Future<void> _do(BuildContext context, Future<void> Function() job, {String? doneKey}) async {
    final err = await trips.act(job);
    if (!context.mounted) return;
    if (err != null) {
      showMessage(context, context.t(err));
    } else if (doneKey != null) {
      showMessage(context, context.t(doneKey));
    }
  }

  Future<void> _board(BuildContext context) async {
    final code = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _BoardSheet(),
    );
    if (code != null && code.trim().isNotEmpty && context.mounted) {
      await _do(context, () => trips.api.board(code.trim()));
    }
  }

  Future<void> _noShow(BuildContext context, Passenger p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(c.t('no_show_confirm', {'name': p.name})),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(c.t('cancel'))),
          FilledButton(
            key: const Key('no_show_send'),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44), backgroundColor: C.amber),
            onPressed: () => Navigator.pop(c, true),
            child: Text(c.t('send')),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) await _do(context, () => trips.api.noShow(p.pnr), doneKey: 'no_show_sent');
  }

  Future<void> _drop(BuildContext context, Passenger p) async {
    if (p.type != 'wizzshare') {
      // Only WizzShare uses the rating as the drop (old rule); others just confirm.
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(c.t('drop_confirm', {'name': p.name})),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(c.t('cancel'))),
            FilledButton(
              key: const Key('drop_ok'),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              onPressed: () => Navigator.pop(c, true),
              child: Text(c.t('drop')),
            ),
          ],
        ),
      );
      if (ok == true && context.mounted) await _do(context, () => trips.api.drop(p.pnr, 0, ''));
      return;
    }
    final r = await showModalBottomSheet<(int, String)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _RateSheet(name: p.name),
    );
    if (r != null && context.mounted) await _do(context, () => trips.api.drop(p.pnr, r.$1, r.$2));
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final all = trips.today?.trips ?? [];
    final boarded = all.fold<int>(0, (n, t) => n + t.boarded), total = all.fold<int>(0, (n, t) => n + t.total);
    return RefreshIndicator(
      color: C.cyan,
      onRefresh: trips.refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 180),
        children: [
          Row(children: [
            Expanded(child: Text(context.t('tab_passengers'), style: tt.headlineMedium?.copyWith(fontWeight: FontWeight.w800))),
            if (total > 0)
              Text(context.t('boarded_of', {'n': '$boarded', 't': '$total'}),
                  style: tt.titleMedium?.copyWith(color: C.deepCyan, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 12),
          if (trips.today == null && trips.errorKey == null)
            const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator(color: C.cyan)))
          else if (all.isEmpty)
            CardBox(
              child: Column(children: [
                const Icon(Icons.event_seat_outlined, size: 44, color: C.deepCyan),
                const SizedBox(height: 12),
                Text(context.t(trips.errorKey ?? 'no_trip'), style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                if (trips.errorKey == null)
                  Text(context.t('no_trip_sub'), textAlign: TextAlign.center, style: tt.bodyMedium?.copyWith(color: C.muted)),
                const SizedBox(height: 12),
                TextButton.icon(onPressed: trips.refresh, icon: const Icon(Icons.refresh_rounded), label: Text(context.t('retry'))),
              ]),
            )
          else
            for (final t in all) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
                child: Row(children: [
                  TypeBadge(type: t.type),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('${t.title.isEmpty ? '${t.from} → ${t.to}' : t.title} · ${t.departure}',
                        style: tt.bodyLarge?.copyWith(color: C.muted, fontWeight: FontWeight.w600), maxLines: 2, overflow: TextOverflow.ellipsis),
                  ),
                ]),
              ),
              for (final p in t.passengers) ...[
                _PassengerCard(
                  p: p,
                  canBoard: t.canBoard,
                  onBoard: () => _board(context),
                  onCall: () => _do(context, () => trips.api.call(p.pnr), doneKey: 'calling'),
                  onNoShow: () => _noShow(context, p),
                  onDrop: () => _drop(context, p),
                ),
                const SizedBox(height: 12),
              ],
            ],
        ],
      ),
    );
  }
}

/// Small coloured label: WizzShare / WizzBlack / Sightseeing.
class TypeBadge extends StatelessWidget {
  const TypeBadge({super.key, required this.type, this.dark = false});
  final String type;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final color = switch (type) { 'wizzblack' => dark ? Colors.white : C.ink, 'sightseeing' => C.green, _ => C.deepCyan };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: dark ? Colors.white12 : color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(context.t('type_$type'),
          style: Theme.of(context).textTheme.labelMedium?.copyWith(color: dark ? C.cyan : color, fontWeight: FontWeight.w800)),
    );
  }
}

class _PassengerCard extends StatelessWidget {
  const _PassengerCard({required this.p, required this.canBoard, required this.onBoard, required this.onCall, required this.onNoShow, required this.onDrop});
  final Passenger p;
  final bool canBoard;
  final VoidCallback onBoard, onCall, onNoShow, onDrop;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final (color, bg) = switch (p.status) {
      'boarded' => (C.green, const Color(0xFFE7F6EC)),
      'dropped' => (C.muted, C.bg),
      _ => (const Color(0xFFB45309), const Color(0xFFFEF3C7)),
    };
    Widget action(String key, IconData icon, VoidCallback onTap, {bool primary = false}) => Expanded(
          child: primary
              ? FilledButton.icon(
                  key: Key('${key}_${p.pnr}'),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                  onPressed: onTap,
                  icon: Icon(icon, size: 20),
                  label: Text(context.t(key), maxLines: 1, overflow: TextOverflow.ellipsis),
                )
              : OutlinedButton.icon(
                  key: Key('${key}_${p.pnr}'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    foregroundColor: C.ink,
                    side: const BorderSide(color: C.line),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: onTap,
                  icon: Icon(icon, size: 20),
                  label: Text(context.t(key), maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
        );

    return CardBox(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: C.bg,
            child: Text(p.seat.isEmpty ? '–' : p.seat, style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name, style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text('${p.pnr}${p.rating == null ? '' : ' · ★ ${p.rating}'}', style: tt.bodySmall?.copyWith(color: C.muted)),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
            child: Text(context.t('status_${p.status}'), style: tt.labelMedium?.copyWith(color: color, fontWeight: FontWeight.w700)),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          const Icon(Icons.place_outlined, size: 18, color: C.muted),
          const SizedBox(width: 6),
          Expanded(child: Text('${p.pickup} → ${p.drop}', style: tt.bodyMedium)),
          Text(p.time, style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
        ]),
        if (p.status != 'dropped') ...[
          const SizedBox(height: 14),
          if (!canBoard)
            Row(children: [
              action('call', Icons.call_outlined, onCall),
              const SizedBox(width: 8),
              action('no_show', Icons.person_off_outlined, onNoShow),
            ])
          else if (p.status == 'waiting') ...[
            Row(children: [action('board', Icons.qr_code_scanner_rounded, onBoard, primary: true)]),
            const SizedBox(height: 8),
            Row(children: [
              action('call', Icons.call_outlined, onCall),
              const SizedBox(width: 8),
              action('no_show', Icons.person_off_outlined, onNoShow),
            ]),
          ] else
            Row(children: [
              action('drop', Icons.where_to_vote_outlined, onDrop, primary: true),
              const SizedBox(width: 8),
              action('call', Icons.call_outlined, onCall),
            ]),
        ],
      ]),
    );
  }
}

/// Scan the ticket QR, or type the PNR. Pops with the scanned text or typed code.
class _BoardSheet extends StatefulWidget {
  const _BoardSheet();
  @override
  State<_BoardSheet> createState() => _BoardSheetState();
}

class _BoardSheetState extends State<_BoardSheet> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(context.t('board'), style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        FilledButton.icon(
          key: const Key('scan'),
          onPressed: () async {
            final scanned = await Navigator.push<String>(context, MaterialPageRoute(builder: (_) => QRViewExample()));
            if (scanned != null && context.mounted) Navigator.pop(context, scanned);
          },
          icon: const Icon(Icons.qr_code_scanner_rounded),
          label: Text(context.t('scan_ticket')),
        ),
        const SizedBox(height: 20),
        Text(context.t('ticket_label'), style: tt.bodyMedium?.copyWith(color: C.muted)),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
            child: TextField(
              key: const Key('pnr'),
              controller: _code,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')), LengthLimitingTextInputFormatter(12)],
              style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 2),
              decoration: const InputDecoration(hintText: 'PNR'),
              onSubmitted: (v) => Navigator.pop(context, v),
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(
            key: const Key('pnr_ok'),
            style: FilledButton.styleFrom(minimumSize: const Size(72, 58), backgroundColor: C.ink, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, _code.text),
            child: Text(context.t('board')),
          ),
        ]),
      ]),
    );
  }
}

/// 1–5 stars + optional comment. Pops with (rating, comment).
class _RateSheet extends StatefulWidget {
  const _RateSheet({required this.name});
  final String name;
  @override
  State<_RateSheet> createState() => _RateSheetState();
}

class _RateSheetState extends State<_RateSheet> {
  int _rating = 0;
  final _comment = TextEditingController();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(context.t('rate_title', {'name': widget.name}), style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(context.t('rate_sub'), style: tt.bodyMedium?.copyWith(color: C.muted)),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 1; i <= 5; i++)
            IconButton(
              key: Key('star_$i'),
              iconSize: 44,
              tooltip: '$i',
              onPressed: () => setState(() => _rating = i),
              icon: Icon(i <= _rating ? Icons.star_rounded : Icons.star_outline_rounded, color: C.amber),
            ),
        ]),
        const SizedBox(height: 12),
        TextField(
          key: const Key('comment'),
          controller: _comment,
          maxLength: 300,
          decoration: InputDecoration(hintText: context.t('comment_hint'), counterText: ''),
        ),
        const SizedBox(height: 16),
        FilledButton(
          key: const Key('rate_save'),
          onPressed: _rating == 0 ? null : () => Navigator.pop(context, (_rating, _comment.text.trim())),
          child: Text(context.t('save')),
        ),
      ]),
    );
  }
}
