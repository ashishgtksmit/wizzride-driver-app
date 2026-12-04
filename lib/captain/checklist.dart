import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api.dart';
import 'capture.dart';
import 'i18n.dart';
import 'theme.dart';
import 'trips.dart' show showMessage;

const kVehicleSides = ['front', 'back', 'left', 'right'];
const kVehicleItems = ['tyres', 'lights', 'brakes', 'wipers', 'clean', 'documents', 'first_aid', 'fuel'];

/// Today's start checklist, shared by the Home card and the checklist screen.
class ChecklistController extends ChangeNotifier {
  ChecklistController(this.api, this.capture, this.onLoggedOut);
  final Api api;
  final Capture capture;
  final VoidCallback onLoggedOut;

  Checklist? state;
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
    try {
      state = await api.checklist();
    } on ApiException catch (e) {
      if (e.loggedOut) return onLoggedOut();
    }
    notifyListeners();
  }

  /// Runs a save; returns an i18n key for an error (or the raw ApiException code as 'code:X'), or null.
  Future<String?> act(Future<Checklist> Function() job) async {
    try {
      state = await job();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      if (e.loggedOut) {
        onLoggedOut();
        return null;
      }
      if (e.code == 'NO_INTERNET') return 'no_internet';
      if (e.code == 'READING_TOO_LOW') return 'code:READING_TOO_LOW:${e.message}';
      return kStrings['en']!.containsKey('err_${e.code}') ? 'err_${e.code}' : 'generic_error';
    }
  }
}

/// "Before you start" on Home.
class StartCard extends StatelessWidget {
  const StartCard({super.key, required this.checklist});
  final ChecklistController checklist;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final s = checklist.state;
    if (s == null) return const SizedBox.shrink();
    Widget step(String key, bool done) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            Icon(done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, color: done ? C.green : C.muted, size: 22),
            const SizedBox(width: 10),
            Text(context.t(key), style: tt.bodyLarge?.copyWith(fontWeight: FontWeight.w600, color: done ? C.muted : C.ink)),
          ]),
        );
    return CardBox(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(context.t('before_start'),
                style: tt.labelMedium?.copyWith(color: C.muted, letterSpacing: 1.2, fontWeight: FontWeight.w700)),
          ),
          Text(s.ready ? context.t('ready_to_go') : context.t('steps_done', {'n': '${s.doneSteps}'}),
              style: tt.labelLarge?.copyWith(color: s.ready ? C.green : C.amber, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 8),
        step('step_selfie', s.selfie),
        step('step_vehicle', s.vehicle),
        step('step_odo_start', s.start != null),
        const SizedBox(height: 12),
        FilledButton.icon(
          key: const Key('open_checklist'),
          style: s.ready ? FilledButton.styleFrom(backgroundColor: C.bg, foregroundColor: C.ink) : null,
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChecklistScreen(checklist: checklist))),
          icon: Icon(s.ready ? Icons.speed_rounded : Icons.play_arrow_rounded),
          label: Text(context.t(s.ready ? 'step_odo_end' : 'start_checklist')),
        ),
      ]),
    );
  }
}

class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key, required this.checklist});
  final ChecklistController checklist;

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  bool _busy = false;
  ChecklistController get c => widget.checklist;

  Future<void> _run(Future<String?> Function() job, {String? doneKey}) async {
    setState(() => _busy = true);
    final err = await job();
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) {
      showMessage(context, context.t(err));
    } else if (doneKey != null) {
      showMessage(context, context.t(doneKey));
    }
  }

  Future<void> _selfie() async {
    final photo = await c.capture.photo(context, selfie: true, hintKey: 'hint_selfie');
    if (photo == null || !mounted) return;
    setState(() => _busy = true);
    final faces = await c.capture.countFaces(photo).catchError((_) => 0);
    if (faces != 1) return _done('err_FACE_NOT_CLEAR');
    // Liveness: a printed photo or a still screen can't turn its head. Random side, so a fixed video fits less often.
    final side = math.Random().nextBool() ? 'left' : 'right';
    setState(() => _busy = false);
    if (!mounted) return;
    final turned = await c.capture.photo(context, selfie: true, hintKey: 'hint_turn_$side');
    if (turned == null || !mounted) return;
    setState(() => _busy = true);
    final yaw = await c.capture.faceYaw(turned).catchError((_) => null);
    // shortcut: checks the turn size, not its direction (front cameras mirror); AWS Face Liveness if spoofs appear
    if (yaw == null || yaw.abs() < 20) return _done('err_TURN_NOT_SEEN');
    final at = await c.capture.location();
    Future<String?> send(bool accept) => c.act(() => c.api.selfie(photo, faces, accept: accept, at: at));
    var err = await send(false);
    if (err == 'err_FACE_MISMATCH' && mounted) {
      setState(() => _busy = false);
      final go = await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
          title: Text(d.t('face_mismatch_title')),
          content: Text(d.t('err_FACE_MISMATCH')),
          actions: [
            TextButton(key: const Key('face_continue'), onPressed: () => Navigator.pop(d, false), child: Text(d.t('continue_unverified'))),
            FilledButton(
              key: const Key('face_retake'),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              onPressed: () => Navigator.pop(d, true),
              child: Text(d.t('retake')),
            ),
          ],
        ),
      );
      if (go == null || !mounted) return;
      if (go) return _selfie();
      setState(() => _busy = true);
      err = await send(true);
    }
    _done(err);
  }

  void _done(String? err) {
    if (!mounted) return;
    setState(() => _busy = false);
    showMessage(context, context.t(err ?? 'saved'));
  }

  Future<void> _vehicle() async {
    final r = await Navigator.push<(Map<String, Uint8List>, Map<String, bool>)>(
      context,
      MaterialPageRoute(builder: (_) => VehicleCheckScreen(capture: c.capture)),
    );
    if (r == null || !mounted) return;
    final at = await c.capture.location();
    await _run(() => c.act(() => c.api.vehicle(r.$1, r.$2, at: at)), doneKey: 'saved');
  }

  Future<void> _odometer(String kind) async {
    final s = c.state!;
    Uint8List? photo;
    String? ocr;
    if (!s.skipped) {
      photo = await c.capture.photo(context, selfie: false, hintKey: 'hint_odometer');
      if (photo == null || !mounted) return;
      setState(() => _busy = true);
      ocr = await c.capture.readText(photo).catchError((_) => '');
      if (!mounted) return;
      setState(() => _busy = false);
    }
    final read = ocr == null ? null : pickOdometer(ocr);
    final typed = await showDialog<int>(
      context: context,
      builder: (_) => _OdometerDialog(initial: read, last: kind == 'start' ? s.lastReading : s.start),
    );
    if (typed == null || !mounted) return;
    final loc = await c.capture.location();
    Future<String?> send(bool confirm) => c.act(() => c.api.odometer(
          kind: kind,
          reading: typed,
          typed: '$typed' != read,
          ocrText: ocr?.replaceAll('\n', ' '),
          photo: photo,
          lat: loc?.$1,
          lng: loc?.$2,
          confirm: confirm,
        ));
    setState(() => _busy = true);
    var err = await send(false);
    if (err != null && err.startsWith('code:READING_TOO_LOW') && mounted) {
      setState(() => _busy = false);
      final ok = await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
          title: Text(d.t('low_reading_title')),
          content: Text(err!.split(':').skip(2).join(':')),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d, false), child: Text(d.t('cancel'))),
            FilledButton(
              key: const Key('confirm_low'),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              onPressed: () => Navigator.pop(d, true),
              child: Text(d.t('confirm_reading')),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
      setState(() => _busy = true);
      err = await send(true);
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) return showMessage(context, context.t(err));
    showMessage(context, context.t(c.state?.flag != null ? 'flagged_note' : 'saved'));
  }

  Future<void> _skip() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        content: Text(d.t('camera_pass_confirm')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: Text(d.t('cancel'))),
          FilledButton(
            key: const Key('use_pass'),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.pop(d, true),
            child: Text(d.t('use_pass')),
          ),
        ],
      ),
    );
    if (ok == true && mounted) await _run(() => c.act(c.api.skipCamera), doneKey: 'saved');
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final s = c.state;
        Widget tile(String key, IconData icon, bool done, bool enabled, VoidCallback onTap, {String? sub}) => Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius), side: const BorderSide(color: C.line)),
              color: Colors.white,
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                key: Key('step_$key'),
                enabled: enabled && !done && !_busy,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                leading: CircleAvatar(
                  radius: 24,
                  backgroundColor: done ? const Color(0xFFE7F6EC) : C.bg,
                  child: Icon(done ? Icons.check_rounded : icon, color: done ? C.green : C.ink),
                ),
                title: Text(context.t(key), style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                subtitle: sub == null ? null : Text(sub),
                trailing: done ? null : const Icon(Icons.chevron_right_rounded),
                onTap: onTap,
              ),
            );
        return Scaffold(
          appBar: AppBar(title: Text(context.t('checklist_title')), backgroundColor: C.bg),
          body: s == null
              ? const Center(child: CircularProgressIndicator(color: C.cyan))
              : Stack(children: [
                  ListView(padding: const EdgeInsets.all(20), children: [
                    if (s.carNumber != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text('${s.carNumber}${s.lastReading == null ? '' : ' · ${context.t('last_reading', {'n': '${s.lastReading}'})}'}',
                            style: tt.bodyLarge?.copyWith(color: C.muted, fontWeight: FontWeight.w600)),
                      ),
                    tile('step_selfie', Icons.face_retouching_natural_rounded, s.selfie, true, _selfie),
                    tile('step_vehicle', Icons.directions_car_filled_outlined, s.vehicle, true, _vehicle),
                    tile('step_odo_start', Icons.speed_rounded, s.start != null, true, () => _odometer('start'),
                        sub: s.start == null ? null : '${s.start} km'),
                    tile('step_odo_end', Icons.flag_outlined, s.end != null, s.start != null, () => _odometer('end'),
                        sub: s.end == null ? null : '${s.end} km'),
                    if (s.canSkip && !(s.selfie && s.vehicle))
                      TextButton.icon(
                        key: const Key('camera_broken'),
                        onPressed: _busy ? null : _skip,
                        icon: const Icon(Icons.no_photography_outlined),
                        label: Text(context.t('camera_broken')),
                      ),
                  ]),
                  if (_busy) const LinearProgressIndicator(color: C.cyan, backgroundColor: Colors.transparent),
                ]),
        );
      },
    );
  }
}

/// Confirm or type the odometer number. Pops with the reading.
class _OdometerDialog extends StatefulWidget {
  const _OdometerDialog({required this.initial, required this.last});
  final String? initial;
  final int? last;
  @override
  State<_OdometerDialog> createState() => _OdometerDialogState();
}

class _OdometerDialogState extends State<_OdometerDialog> {
  late final _ctl = TextEditingController(text: widget.initial ?? '');

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return AlertDialog(
      title: Text(context.t('odo_confirm_title')),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (widget.initial == null) Text(context.t('odo_not_read'), style: tt.bodyMedium?.copyWith(color: C.amber)),
        const SizedBox(height: 8),
        TextField(
          key: const Key('odo_value'),
          controller: _ctl,
          autofocus: widget.initial == null,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(7)],
          style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 2),
          decoration: InputDecoration(labelText: context.t('odo_label'), suffixText: 'km'),
        ),
        if (widget.last != null) ...[
          const SizedBox(height: 8),
          Text(context.t('last_reading', {'n': '${widget.last}'}), style: tt.bodySmall?.copyWith(color: C.muted)),
        ],
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(context.t('cancel'))),
        ListenableBuilder(
          listenable: _ctl,
          builder: (context, _) => FilledButton(
            key: const Key('odo_save'),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: _ctl.text.isEmpty ? null : () => Navigator.pop(context, int.parse(_ctl.text)),
            child: Text(context.t('save')),
          ),
        ),
      ],
    );
  }
}

/// 4 photos + 8 yes/no checks. Pops with (photos, items).
class VehicleCheckScreen extends StatefulWidget {
  const VehicleCheckScreen({super.key, required this.capture});
  final Capture capture;
  @override
  State<VehicleCheckScreen> createState() => _VehicleCheckScreenState();
}

class _VehicleCheckScreenState extends State<VehicleCheckScreen> {
  final _photos = <String, Uint8List>{};
  final _items = {for (final i in kVehicleItems) i: true};

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final complete = _photos.length == kVehicleSides.length;
    return Scaffold(
      appBar: AppBar(title: Text(context.t('vehicle_title')), backgroundColor: C.bg),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text(context.t('vehicle_photos'), style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.3,
          children: [
            for (final side in kVehicleSides)
              InkWell(
                key: Key('side_$side'),
                borderRadius: BorderRadius.circular(16),
                onTap: () async {
                  final p = await widget.capture.photo(context, selfie: false, hintKey: 'hint_car_$side');
                  if (p != null && mounted) setState(() => _photos[side] = p);
                },
                child: Ink(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _photos.containsKey(side) ? C.green : C.line, width: 2),
                    image: _photos.containsKey(side) ? DecorationImage(image: MemoryImage(_photos[side]!), fit: BoxFit.cover) : null,
                  ),
                  child: _photos.containsKey(side)
                      ? const Align(alignment: Alignment.topRight, child: Padding(padding: EdgeInsets.all(6), child: Icon(Icons.check_circle, color: C.green)))
                      : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          const Icon(Icons.add_a_photo_outlined, color: C.deepCyan, size: 30),
                          const SizedBox(height: 6),
                          Text(context.t('hint_car_$side'), textAlign: TextAlign.center, style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                        ]),
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Text(context.t('vehicle_items'), style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        for (final i in kVehicleItems)
          SwitchListTile(
            key: Key('item_$i'),
            contentPadding: EdgeInsets.zero,
            activeTrackColor: C.green,
            title: Text(context.t('item_$i')),
            value: _items[i]!,
            onChanged: (v) => setState(() => _items[i] = v),
          ),
        const SizedBox(height: 16),
        FilledButton(
          key: const Key('vehicle_submit'),
          onPressed: complete ? () => Navigator.pop(context, (Map.of(_photos), Map.of(_items))) : null,
          child: Text(context.t('submit')),
        ),
      ]),
    );
  }
}
