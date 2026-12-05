import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api.dart';
import 'capture.dart';
import 'i18n.dart';
import 'theme.dart';

double _metres(double lat1, double lng1, double lat2, double lng2) {
  final x = (lng2 - lng1) * pi / 180 * cos((lat1 + lat2) / 2 * pi / 180);
  return sqrt(x * x + pow((lat2 - lat1) * pi / 180, 2)) * 6371000;
}

// Same as the server's CAP_HILL_AREAS, for before the first download: [south, west, north, east]
const _hillAreas = [[26.80, 87.95, 27.15, 88.45], [26.92, 88.40, 28.20, 89.00], [25.20, 90.80, 25.95, 92.80]];

List<List<double>> _numLists(Object? l) => [for (final p in (l as List? ?? [])) [for (final n in p as List) (n as num).toDouble()]];

/// Speed limits from the server (OpenStreetMap roads, config corrections, hill/plain defaults).
class SpeedLimits {
  SpeedLimits(Map<String, dynamic> j)
      : _d = (j['defaults'] as Map?)?.cast<String, dynamic>() ?? const {},
        _zones = [for (final z in (j['zones'] as List? ?? [])) (z as Map).cast<String, dynamic>()],
        _points = _numLists(j['points']),
        _hills = j['hill_areas'] == null ? _hillAreas : _numLists(j['hill_areas']);
  final Map<String, dynamic> _d;
  final List<Map<String, dynamic>> _zones;
  final List<List<double>> _points;
  final List<List<double>> _hills;

  int _def(String k, int fallback) => (_d[k] as num?)?.toInt() ?? fallback;
  int get overBy => _def('over_by', 5);
  Duration get driveLimit => Duration(minutes: (((_d['drive_hours'] as num?) ?? 4) * 60).round());
  Duration get breakLength => Duration(minutes: _def('break_minutes', 15));

  /// Corrections first, then the nearest OSM road point within 60 m, then hill/plain by area (same rule as the car GPS job).
  int at(double lat, double lng) {
    for (final z in _zones) {
      if (_metres(lat, lng, (z['lat'] as num).toDouble(), (z['lng'] as num).toDouble()) <= (z['radius_m'] as num)) {
        return (z['limit'] as num).toInt();
      }
    }
    var best = 60.0; // points are 100 m apart along the road
    int? limit;
    for (final p in _points) {
      if ((p[0] - lat).abs() > 0.001 || (p[1] - lng).abs() > 0.001) continue; // ~100 m box first: cheap
      final d = _metres(lat, lng, p[0], p[1]);
      if (d <= best) {
        best = d;
        limit = p[2].toInt();
      }
    }
    if (limit != null) return limit;
    final hill = _hills.any((a) => lat >= a[0] && lat <= a[2] && lng >= a[1] && lng <= a[3]);
    return hill ? _def('hill', 40) : _def('plain', 60);
  }
}

class SafetyAlert {
  const SafetyAlert.speeding(this.speed, this.limit) : kind = 'speeding', minutes = 0;
  const SafetyAlert.longDrive(this.minutes) : kind = 'long_drive', speed = 0, limit = 0;
  final String kind;
  final int speed;
  final int limit;
  final int minutes;
}

/// Watches GPS readings: over the limit for 10 s, or driving 4 h without a 15-min break.
class SafetyMonitor {
  SafetyMonitor(this.limits, this.onAlert);
  final SpeedLimits limits;
  final void Function(SafetyAlert alert) onAlert;

  DateTime? _overSince, _lastSpeedAlert, _driveStart, _lastMoving, _lastBreakAlert;

  void onFix(Fix f) {
    final t = f.time;
    final limit = limits.at(f.lat, f.lng);
    if (f.speedKmh > limit + limits.overBy) {
      _overSince ??= t;
      if (t.difference(_overSince!) >= const Duration(seconds: 10) &&
          (_lastSpeedAlert == null || t.difference(_lastSpeedAlert!) >= const Duration(minutes: 2))) {
        _lastSpeedAlert = t;
        onAlert(SafetyAlert.speeding(f.speedKmh.round(), limit));
      }
    } else {
      _overSince = null;
    }

    // A gap of 15 min without moving (no readings come while parked) is a break.
    if (_lastMoving != null && t.difference(_lastMoving!) >= limits.breakLength) _driveStart = null;
    if (f.speedKmh >= 10) {
      _driveStart ??= t;
      _lastMoving = t;
      final driven = t.difference(_driveStart!);
      if (driven >= limits.driveLimit && (_lastBreakAlert == null || t.difference(_lastBreakAlert!) >= const Duration(minutes: 30))) {
        _lastBreakAlert = t;
        onAlert(SafetyAlert.longDrive(driven.inMinutes));
      }
    }
  }
}

/// Runs the monitor while the app is open and shows the latest alert.
class SafetyWatch extends ChangeNotifier {
  SafetyWatch(this.api, this.capture, this.lang);
  final Api api;
  final Capture capture;
  final String Function() lang;

  SafetyAlert? alert;
  StreamSubscription<Fix>? _sub;
  Timer? _hide;
  bool _disposed = false;

  Future<void> start() async {
    Map<String, dynamic> j;
    try {
      j = await api.safetyLimits(); // saved on the phone, so this works offline after the first time
    } on ApiException {
      j = const {}; // defaults only
    }
    if (_disposed) return;
    final monitor = SafetyMonitor(SpeedLimits(j), _raise);
    _sub = capture.positions().listen(monitor.onFix, onError: (_) {});
  }

  void _raise(SafetyAlert a) {
    alert = a;
    HapticFeedback.vibrate();
    capture.play('voice_${a.kind == 'speeding' ? 'slow_down' : 'take_break'}_${lang()}.mp3');
    _hide?.cancel();
    _hide = Timer(const Duration(seconds: 10), close);
    notifyListeners();
    unawaited(api
        .safetyEvent({'kind': a.kind, if (a.kind == 'speeding') ...{'speed': a.speed, 'limit': a.limit}, if (a.minutes > 0) 'minutes': a.minutes})
        .catchError((_) {})); // the log is for the digest; never bother the driver about it
  }

  void close() {
    alert = null;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _hide?.cancel();
    _sub?.cancel();
    super.dispose();
  }
}

/// The alert across the top of the screen; tap to close.
class SafetyAlertCard extends StatelessWidget {
  const SafetyAlertCard({super.key, required this.watch});
  final SafetyWatch watch;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: watch,
        builder: (context, _) {
          final a = watch.alert;
          if (a == null) return const SizedBox.shrink();
          final speeding = a.kind == 'speeding';
          final tt = Theme.of(context).textTheme;
          return Semantics(
            liveRegion: true,
            child: Material(
              key: const Key('safety_alert'),
              color: speeding ? C.red : C.amber,
              borderRadius: BorderRadius.circular(20),
              elevation: 8,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: watch.close,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(children: [
                    Icon(speeding ? Icons.speed_rounded : Icons.free_breakfast_outlined, color: Colors.white, size: 40),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(context.t(speeding ? 'slow_down' : 'take_break'),
                            style: tt.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text(
                            speeding
                                ? context.t('slow_down_sub', {'speed': '${a.speed}', 'limit': '${a.limit}'})
                                : context.t('take_break_sub', {'hours': (a.minutes / 60).toStringAsFixed(1)}),
                            style: tt.bodyLarge?.copyWith(color: Colors.white)),
                      ]),
                    ),
                    const Icon(Icons.close_rounded, color: Colors.white),
                  ]),
                ),
              ),
            ),
          );
        },
      );
}
