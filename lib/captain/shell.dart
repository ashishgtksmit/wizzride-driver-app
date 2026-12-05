import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'api.dart';
import 'capture.dart';
import 'checklist.dart';
import 'fuel.dart';
import 'i18n.dart';
import 'login_screen.dart';
import 'me.dart';
import 'points.dart';
import 'safety.dart';
import 'training.dart';
import 'theme.dart';
import 'trips.dart';
import 'wall.dart';

/// The 5 tabs with the floating SOS and voice buttons (approved design).
class Shell extends StatefulWidget {
  const Shell({super.key, required this.api, required this.driver, required this.onLoggedOut, required this.capture});
  final Api api;
  final Capture capture;
  final Driver driver;
  final VoidCallback onLoggedOut;

  @override
  State<Shell> createState() => _ShellState();
}

class _Tab {
  const _Tab(this.key, this.icon);
  final String key;
  final IconData icon;
}

const _tabs = [
  _Tab('tab_home', Icons.speed_rounded),
  _Tab('tab_passengers', Icons.people_outline_rounded),
  _Tab('tab_wall', Icons.sensors_rounded),
  _Tab('tab_ratings', Icons.star_outline_rounded),
  _Tab('tab_menu', Icons.menu_rounded),
];

void comingSoon(BuildContext context) => showMessage(context, context.t('coming_soon'));

class _ShellState extends State<Shell> {
  int _index = 0;
  late final TripController _trips;
  late final ChecklistController _checklist;
  late final WallController _wall;
  late final SafetyWatch _safety;
  late final PointsController _points;
  Timer? _retry;

  @override
  void initState() {
    super.initState();
    widget.api.rejected.addListener(_showRejected);
    // Offline mode: every 30 s, send saved trip actions and reload the trip once the line is back.
    _retry = Timer.periodic(const Duration(seconds: 30), (_) async {
      if (!widget.api.offline.value && widget.api.pending.value == 0) return;
      await widget.api.flush();
      await _trips.refresh();
    });
    unawaited(widget.api.flush()); // actions saved before the app was closed
    // no listeners yet, so starting the loads here is safe
    _trips = TripController(widget.api, widget.onLoggedOut)..refresh();
    _checklist = ChecklistController(widget.api, widget.capture, widget.onLoggedOut)..refresh();
    _wall = WallController(widget.api, widget.onLoggedOut)..refresh();
    _safety = SafetyWatch(widget.api, widget.capture, () => context.getInheritedWidgetOfExactType<LangScope>()?.notifier?.value ?? 'en')..start();
    _points = PointsController(widget.api, widget.onLoggedOut)..refresh();
  }

  @override
  void dispose() {
    _retry?.cancel();
    widget.api.rejected.removeListener(_showRejected);
    _trips.dispose();
    _checklist.dispose();
    _wall.dispose();
    _safety.dispose();
    _points.dispose();
    super.dispose();
  }

  void _showRejected() {
    final r = widget.api.rejected.value;
    if (r.isEmpty || !mounted) return;
    showMessage(context, context.t('sent_rejected', {'text': r.join('\n')}));
    widget.api.rejected.value = [];
    unawaited(_trips.refresh());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        SafeArea(
          bottom: false,
          child: Column(children: [
            _OfflineBanner(api: widget.api),
            Expanded(child: ListenableBuilder(
            listenable: Listenable.merge([_trips, _checklist, _wall, _points]), // rebuild the tabs when the trip or checklist changes
            builder: (context, _) => IndexedStack(index: _index, children: [
              _HomeTab(driver: widget.driver, trips: _trips, checklist: _checklist, wall: _wall, points: _points,
                  onViewPassengers: () => setState(() => _index = 1), onOpenWall: () => setState(() => _index = 2)),
              PassengersTab(trips: _trips),
              WallTab(wall: _wall),
              RatingsTab(api: widget.api, onLoggedOut: widget.onLoggedOut),
              _MenuTab(api: widget.api, capture: widget.capture, driver: widget.driver, points: _points, onLoggedOut: widget.onLoggedOut),
            ]),
          )),
          ]),
        ),
        Positioned(left: 16, right: 16, top: MediaQuery.paddingOf(context).top + 12, child: SafetyAlertCard(watch: _safety)),
        Positioned(right: 16, bottom: 16, child: _FloatingButtons(onSos: () => showSos(context, widget.api, widget.capture, widget.onLoggedOut))),
      ]),
      bottomNavigationBar: _NavBar(index: _index, onTap: (i) => setState(() => _index = i)),
    );
  }
}

/// Amber strip on every tab while offline or while saved actions wait to be sent.
class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.api});
  final Api api;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([api.offline, api.pending]),
        builder: (context, _) {
          final n = api.pending.value;
          if (!api.offline.value && n == 0) return const SizedBox.shrink();
          final text = [
            if (api.offline.value) context.t('offline_banner'),
            if (n > 0) context.t('pending_banner', {'n': '$n'}),
          ].join(' ');
          return Container(
            key: const Key('offline_banner'),
            width: double.infinity,
            color: C.amber.withValues(alpha: 0.15),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(children: [
              Icon(api.offline.value ? Icons.cloud_off_rounded : Icons.cloud_upload_outlined, color: C.amber, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600))),
            ]),
          );
        },
      );
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.index, required this.onTap});
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: C.line))),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
          child: Row(children: [
            for (var i = 0; i < _tabs.length; i++)
              Expanded(
                child: Semantics(
                  selected: i == index,
                  button: true,
                  child: InkWell(
                    key: Key(_tabs[i].key),
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => onTap(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: i == index ? C.ink : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(_tabs[i].icon, color: i == index ? C.cyan : C.muted, size: 26),
                        const SizedBox(height: 4),
                        Text(
                          context.t(_tabs[i].key),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: i == index ? C.cyan : C.muted,
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

class _FloatingButtons extends StatelessWidget {
  const _FloatingButtons({required this.onSos});
  final VoidCallback onSos;

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      _RoundButton(
        key: const Key('voice'),
        color: C.cyan,
        icon: Icons.mic_none_rounded,
        iconColor: C.ink,
        label: context.t('voice'),
        size: 60,
        onTap: () => comingSoon(context),
      ),
      const SizedBox(height: 14),
      _RoundButton(
        key: const Key('sos'),
        color: C.red,
        icon: Icons.emergency_share_rounded,
        iconColor: Colors.white,
        label: context.t('sos'),
        size: 68,
        ring: true,
        onTap: onSos,
      ),
      const SizedBox(height: 2),
      Text(context.t('sos'), style: const TextStyle(color: C.red, fontWeight: FontWeight.w800, fontSize: 13)),
    ]);
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    super.key,
    required this.color,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.size,
    required this.onTap,
    this.ring = false,
  });
  final Color color;
  final IconData icon;
  final Color iconColor;
  final String label;
  final double size;
  final VoidCallback onTap;
  final bool ring;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: color,
        shape: CircleBorder(side: ring ? const BorderSide(color: Colors.white, width: 4) : BorderSide.none),
        elevation: 6,
        shadowColor: color.withValues(alpha: 0.5),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(width: size, height: size, child: Icon(icon, color: iconColor, size: size * 0.45)),
        ),
      ),
    );
  }
}

class _HomeTab extends StatefulWidget {
  const _HomeTab({required this.driver, required this.trips, required this.checklist, required this.wall, required this.points,
      required this.onViewPassengers, required this.onOpenWall});
  final Driver driver;
  final TripController trips;
  final ChecklistController checklist;
  final WallController wall;
  final PointsController points;
  final VoidCallback onViewPassengers;
  final VoidCallback onOpenWall;

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  bool _onDuty = true; // shortcut: local only until duty status is synced in build item 4

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final lang = LangScope.of(context).value;
    final date = DateFormat('EEEE · d MMMM', lang).format(DateTime.now());
    final name = widget.driver.firstName.isEmpty ? 'Captain' : widget.driver.firstName;
    return RefreshIndicator(
      color: C.cyan,
      onRefresh: () => Future.wait([widget.trips.refresh(), widget.checklist.refresh(), widget.wall.refresh(), widget.points.refresh()]),
      child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 180),
      children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(date, style: tt.bodyMedium?.copyWith(color: C.muted, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Text(context.t('namaste', {'name': name}),
                  style: tt.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5)),
              const SizedBox(height: 4),
              Text(context.t('ready'), style: tt.bodyLarge?.copyWith(color: C.muted)),
              if (widget.points.data != null) ...[const SizedBox(height: 8), StreakChip(points: widget.points)],
            ]),
          ),
          _Avatar(initials: widget.driver.initials),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Icon(Icons.circle, size: 10, color: _onDuty ? C.green : C.muted),
          const SizedBox(width: 8),
          Text(context.t(_onDuty ? 'on_duty' : 'off_duty'),
              style: tt.titleSmall?.copyWith(color: _onDuty ? C.green : C.muted, fontWeight: FontWeight.w700)),
          const SizedBox(width: 8),
          Switch(
            value: _onDuty,
            activeTrackColor: C.green,
            onChanged: (v) => setState(() => _onDuty = v),
          ),
        ]),
        const SizedBox(height: 16),
        StartCard(checklist: widget.checklist),
        if ((widget.checklist.state?.trainingDue ?? 0) > 0) ...[
          const SizedBox(height: 12),
          InkWell(
            key: const Key('training_home'),
            borderRadius: BorderRadius.circular(20),
            onTap: () async {
              await Navigator.of(context).push(MaterialPageRoute(builder: (_) => TrainingScreen(api: widget.checklist.api, onLoggedOut: widget.checklist.onLoggedOut)));
              widget.checklist.refresh();
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: C.cyan.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
              child: Row(children: [
                const Icon(Icons.school_outlined, color: C.deepCyan),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    [context.t('training_due', {'n': '${widget.checklist.state!.trainingDue}'}),
                      if (widget.checklist.state!.trainingBlocking) context.t('training_blocking')].join(' '),
                    style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: C.muted),
              ]),
            ),
          ),
        ],
        if ((widget.checklist.state?.carSpeeding ?? 0) + (widget.checklist.state?.carLongDrives ?? 0) > 0) ...[
          const SizedBox(height: 12),
          Container(
            key: const Key('car_alerts'),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: C.amber.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
            child: Row(children: [
              const Icon(Icons.speed_rounded, color: C.amber),
              const SizedBox(width: 12),
              Expanded(
                child: Text(context.t('car_alerts', {'s': '${widget.checklist.state!.carSpeeding}', 'l': '${widget.checklist.state!.carLongDrives}'}),
                    style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
              ),
            ]),
          ),
        ],
        const SizedBox(height: 16),
        TripCard(trips: widget.trips, onViewPassengers: widget.onViewPassengers),
        if (widget.points.mileage != null) ...[const SizedBox(height: 16), MileageCard(points: widget.points)], // "Your day stats" slot
        const SizedBox(height: 20),
        WallHomeCard(wall: widget.wall, onOpen: widget.onOpenWall),
        const SizedBox(height: 16),
        LeaderboardHomeCard(points: widget.points, onOpen: () {
          widget.points.refresh();
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => AchievementsScreen(points: widget.points)));
        }),
      ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initials, this.dark = false});
  final String initials;
  final bool dark;

  @override
  Widget build(BuildContext context) => CircleAvatar(
        radius: 34,
        backgroundColor: dark ? const Color(0xFF2B3A3D) : const Color(0xFFE3F7FB),
        child: Text(initials.isEmpty ? 'WZ' : initials,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: dark ? Colors.white : C.deepCyan)),
      );
}

class _MenuTab extends StatelessWidget {
  const _MenuTab({required this.api, required this.capture, required this.driver, required this.points, required this.onLoggedOut});
  final Api api;
  final PointsController points;
  final Capture capture;
  final Driver driver;
  final VoidCallback onLoggedOut;

  static const _items = [
    ('my_profile', Icons.person_outline_rounded),
    ('my_documents', Icons.description_outlined),
    ('achievements', Icons.military_tech_outlined),
    ('training', Icons.menu_book_outlined),
    ('fuel_log', Icons.local_gas_station_outlined),
    ('calendar', Icons.calendar_month_outlined),
    ('leave_requests', Icons.event_busy_outlined),
    ('policies', Icons.policy_outlined),
  ];

  void _open(BuildContext context, String key) {
    final Widget? screen = switch (key) {
      'my_profile' => ProfileScreen(api: api, onLoggedOut: onLoggedOut),
      'my_documents' => DocumentsScreen(api: api, onLoggedOut: onLoggedOut),
      'achievements' => AchievementsScreen(points: points..refresh()),
      'training' => TrainingScreen(api: api, onLoggedOut: onLoggedOut),
      'fuel_log' => FuelScreen(api: api, capture: capture, onLoggedOut: onLoggedOut),
      'calendar' || 'leave_requests' => LeaveScreen(api: api, onLoggedOut: onLoggedOut), // shortcut: calendar = leave list, until trips history (item 9)
      _ => null,
    };
    if (screen == null) return comingSoon(context);
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(c.t('logout_confirm')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(c.t('cancel'))),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44), backgroundColor: C.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(c, true),
            child: Text(c.t('logout')),
          ),
        ],
      ),
    );
    if (ok == true) {
      await api.logout();
      onLoggedOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    Widget row(String key, IconData icon, VoidCallback onTap, {Widget? trailing, Color? color}) => ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: color ?? C.ink),
          ),
          title: Text(context.t(key), style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: color)),
          trailing: trailing ?? const Icon(Icons.chevron_right_rounded, color: C.muted),
          onTap: onTap,
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 180),
      children: [
        CardBox(
          dark: true,
          padding: const EdgeInsets.all(24),
          child: Row(children: [
            _Avatar(initials: driver.initials, dark: true),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(context.t('captain'),
                    style: tt.labelMedium?.copyWith(color: Colors.white60, letterSpacing: 1.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(driver.fullName, style: tt.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(context.t('captain_id', {'id': 'WZ-C-${driver.id.toString().padLeft(4, '0')}'}),
                    style: tt.bodyMedium?.copyWith(color: Colors.white60)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        CardBox(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(children: [
            for (final (key, icon) in _items) row(key, icon, () => _open(context, key)),
            const Divider(height: 1, color: C.line),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.translate_rounded),
                  const SizedBox(width: 12),
                  Text(context.t('app_language'), style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 12),
                const LanguagePicker(),
              ]),
            ),
            const Divider(height: 1, color: C.line),
            row('logout', Icons.logout_rounded, () => _logout(context), trailing: const SizedBox.shrink(), color: C.red),
          ]),
        ),
      ],
    );
  }
}
