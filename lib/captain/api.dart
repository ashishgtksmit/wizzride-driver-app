import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

const String kCallsApi = 'https://www.wizzride.com/app/api/calls-v1';
const String kCaptainApi = 'https://www.wizzride.com/app/api/captain-v1';

/// An error from the server ({success:false, error:{code,message}}) or the network.
class ApiException implements Exception {
  ApiException(this.code, this.message, [this.status = 0]);
  final String code;
  final String message;
  final int status;

  bool get loggedOut => status == 401;

  @override
  String toString() => '$code: $message';
}

class Driver {
  Driver(this.id, this.firstName, this.lastName);
  factory Driver.fromJson(Map<String, dynamic> j) =>
      Driver((j['id'] as num).toInt(), '${j['first_name'] ?? ''}'.trim(), '${j['last_name'] ?? ''}'.trim());

  final int id;
  final String firstName;
  final String lastName;

  String get fullName => '$firstName $lastName'.trim();
  String get initials =>
      [firstName, lastName].where((s) => s.isNotEmpty).map((s) => s[0].toUpperCase()).take(2).join();
}

/// One passenger on today's trip. The server never sends phone numbers.
class Passenger {
  Passenger(this.json);
  final Map<String, dynamic> json;

  String get pnr => json['pnr'] as String;
  String get name => json['name'] as String? ?? '';
  String get seat => json['seat'] as String? ?? '';
  String get pickup => json['pickup'] as String? ?? '';
  String get drop => json['drop'] as String? ?? '';
  String get time => json['time'] as String? ?? '';
  String get status => json['status'] as String? ?? 'waiting'; // waiting | boarded | dropped
  double? get rating => (json['rating'] as num?)?.toDouble();
  String get type => json['type'] as String? ?? 'wizzshare';
}

/// One trip today: a WizzShare run, a WizzBlack booking, or a sightseeing departure/booking.
class Trip {
  Trip(Map<String, dynamic> j)
      : json = j,
        passengers = [for (final p in (j['passengers'] as List? ?? [])) Passenger((p as Map).cast<String, dynamic>())];
  final Map<String, dynamic> json;
  final List<Passenger> passengers;

  String get key => json['key'] as String;
  String get type => json['type'] as String? ?? 'wizzshare'; // wizzshare | wizzblack | sightseeing
  String get title => json['title'] as String? ?? '';
  String get from => json['from'] as String? ?? '';
  String get to => json['to'] as String? ?? '';
  String get departure => json['departure'] as String? ?? '';
  int get total => (json['total'] as num? ?? 0).toInt();
  int get boarded => (json['boarded'] as num? ?? 0).toInt();
  int get dropped => (json['dropped'] as num? ?? 0).toInt();
  bool get canBoard => json['can_board'] as bool? ?? true;
  bool get done => total > 0 && dropped == total;
}

class Today {
  Today(Map<String, dynamic> j) : trips = [for (final t in (j['trips'] as List? ?? [])) Trip((t as Map).cast<String, dynamic>())];
  final List<Trip> trips;

  /// The trip to show on Home: the first one not finished yet.
  Trip? get current => trips.where((t) => !t.done).firstOrNull ?? trips.lastOrNull;
}

/// Minimal key-value store so tests can run without the platform plugin.
abstract class TokenStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class SecureTokenStore implements TokenStore {
  static const _s = FlutterSecureStorage(aOptions: AndroidOptions(encryptedSharedPreferences: true));
  @override
  Future<String?> read(String key) => _s.read(key: key);
  @override
  Future<void> write(String key, String value) => _s.write(key: key, value: value);
  @override
  Future<void> delete(String key) => _s.delete(key: key);
}

class Api {
  Api({http.Client? client, TokenStore? store, this.base = kCallsApi, this.captainBase = kCaptainApi})
      : _http = client ?? http.Client(),
        _store = store ?? SecureTokenStore();

  final http.Client _http;
  final TokenStore _store;
  final String base;
  final String captainBase;
  String? _token;

  /// Set when the server ended the session (e.g. SESSION_ENDED), so the login screen can say why.
  String? logoutReason;

  // Offline mode: screens show the last saved copy of these lists, and trip actions
  // (board, drop, no-show) are saved on the phone and sent in order once back online.
  static const _cachedPaths = {'/trips/today', '/checklist/today', '/me', '/me/ratings', '/leave', '/wall', '/fuel', '/safety/limits', '/points'};

  /// True after a request failed for lack of internet; false again after any answer from the server.
  final offline = ValueNotifier<bool>(false);

  /// Trip actions saved on the phone, waiting to be sent.
  final pending = ValueNotifier<int>(0);

  /// Saved actions the server refused when they were finally sent ("PNR: reason"); the shell shows and clears them.
  final rejected = ValueNotifier<List<String>>([]);

  Future<String?> get token async => _token ??= await _store.read('token');

  /// A random id for this install, sent at login (one phone per driver).
  Future<String> deviceId() async {
    var id = await _store.read('device_id');
    if (id == null) {
      final r = Random.secure();
      id = List.generate(16, (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
      await _store.write('device_id', id);
    }
    return id;
  }

  Future<Map<String, dynamic>> _send(String method, String path,
      [Map<String, dynamic>? body, String? root, Map<String, String>? fields, Map<String, Uint8List>? files]) async {
    final t = await token;
    final headers = {
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (t != null) 'Authorization': 'Bearer $t',
    };
    final uri = Uri.parse('${root ?? base}$path');
    http.Response res;
    try {
      if (files != null) {
        // Photos: multipart upload (longer timeout for slow hill networks).
        final req = http.MultipartRequest('POST', uri)
          ..headers.addAll(headers)
          ..fields.addAll(fields ?? {})
          ..files.addAll([for (final f in files.entries) http.MultipartFile.fromBytes(f.key, f.value, filename: '${f.key}.jpg')]);
        res = await http.Response.fromStream(await _http.send(req)).timeout(const Duration(seconds: 90));
      } else {
        res = await (method == 'GET'
                ? _http.get(uri, headers: headers)
                : _http.post(uri, headers: headers, body: jsonEncode(body ?? {})))
            .timeout(const Duration(seconds: 20));
      }
    } on Exception catch (e) {
      if (e is! SocketException && e is! TimeoutException && e is! http.ClientException) rethrow;
      offline.value = true;
      final saved = method == 'GET' && root == captainBase ? await _cached(path) : null;
      if (saved != null) return saved;
      throw ApiException('NO_INTERNET', 'No internet.');
    }
    offline.value = false;

    Map<String, dynamic> json;
    try {
      json = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException('BAD_RESPONSE', 'Something went wrong.', res.statusCode);
    }
    if (json['success'] == true) {
      final data = (json['data'] as Map?)?.cast<String, dynamic>() ?? {};
      if (method == 'GET' && root == captainBase && _cachedPaths.contains(path)) await _saveCache(path, data);
      if (pending.value > 0) unawaited(flush()); // back online: send what was saved
      return data;
    }
    final err = (json['error'] as Map?) ?? {};
    final e = ApiException('${err['code'] ?? 'ERROR'}', '${err['message'] ?? 'Something went wrong.'}', res.statusCode);
    if (e.loggedOut && t != null) {
      logoutReason = e.code;
      await _clearToken();
    }
    throw e;
  }

  Future<void> _clearToken() async {
    _token = null;
    await _store.delete('token');
    await _store.delete('driver');
    for (final p in _cachedPaths) {
      await _store.delete('cache:$p'); // passenger names must not outlive the login
    }
  }

  static String _today() => _ymd(DateTime.now());

  Future<void> _saveCache(String path, Map<String, dynamic> data) =>
      _store.write('cache:$path', jsonEncode({'day': _today(), 'data': data}));

  /// The last saved copy; for "today" lists only if it was saved today.
  Future<Map<String, dynamic>?> _cached(String path) async {
    final s = await _store.read('cache:$path');
    if (s == null) return null;
    final j = jsonDecode(s) as Map<String, dynamic>;
    if (path.endsWith('/today') && j['day'] != _today()) return null;
    return (j['data'] as Map).cast<String, dynamic>();
  }

  // The outbox: saved trip actions. Every change goes through _outbox, one at a time.
  Future<void> _outboxLock = Future.value();

  Future<List<Map<String, dynamic>>> _outbox([void Function(List<Map<String, dynamic>> box)? change]) {
    final run = _outboxLock.then((_) async {
      final s = await _store.read('outbox');
      final box = [for (final i in (s == null ? const [] : jsonDecode(s) as List)) (i as Map).cast<String, dynamic>()];
      if (change != null) {
        change(box);
        await _store.write('outbox', jsonEncode(box));
      }
      pending.value = box.length;
      return box;
    });
    _outboxLock = run.then((_) {}, onError: (_) {});
    return run;
  }

  /// Sends a trip action now, or saves it when offline (or when older saved actions must go first).
  Future<void> _queueable(String path, Map<String, dynamic> body) async {
    if ((await _outbox()).isEmpty) {
      try {
        await _send('POST', path, body, captainBase);
        return;
      } on ApiException catch (e) {
        if (e.code != 'NO_INTERNET') rethrow;
      }
    }
    await _outbox((box) => box.add({'path': path, 'body': body, 'at': DateTime.now().toIso8601String()}));
    await _showInSavedTrip(path, body);
    await flush();
  }

  /// Shows a saved action in the saved trip list, so the driver sees the passenger as boarded/dropped.
  Future<void> _showInSavedTrip(String path, Map<String, dynamic> body) async {
    final status = {'/trips/board': 'boarded', '/trips/drop': 'dropped'}[path];
    final today = await _cached('/trips/today');
    if (status == null || today == null) return;
    final code = '${body['pnr']}'.toUpperCase();
    for (final t in (today['trips'] as List? ?? []).cast<Map>()) {
      final ps = (t['passengers'] as List? ?? []).cast<Map>();
      for (final p in ps) {
        final pnr = '${p['pnr']}'.toUpperCase();
        if (pnr.isNotEmpty && (code == pnr || code.contains(pnr))) p['status'] = status; // board takes the raw QR text
      }
      t['boarded'] = ps.where((p) => p['status'] != 'waiting').length;
      t['dropped'] = ps.where((p) => p['status'] == 'dropped').length;
    }
    await _saveCache('/trips/today', today);
  }

  Future<void>? _flushing;

  /// Sends saved actions in order. Stops at the first one that can't go yet (no internet, server down).
  Future<void> flush() => _flushing ??= _flush().whenComplete(() => _flushing = null);

  Future<void> _flush() async {
    while (true) {
      final box = await _outbox();
      if (box.isEmpty || await token == null) return;
      final item = box.first;
      try {
        await _send('POST', item['path'] as String, (item['body'] as Map).cast<String, dynamic>(), captainBase);
      } on ApiException catch (e) {
        if (e.code == 'NO_INTERNET' || e.status >= 500 || e.loggedOut) return; // try again later
        // shortcut: a drop that reached the server just before the line broke can come back as NOT_ON_YOUR_TRIP; shown as refused
        rejected.value = [...rejected.value, '${(item['body'] as Map)['pnr'] ?? (item['body'] as Map)['kind']}: ${e.message}'];
      }
      await _outbox((b) => b.isNotEmpty ? b.removeAt(0) : null);
    }
  }

  Future<void> requestOtp(String phone) => _send('POST', '/auth/driver/otp', {'phone': phone});

  Future<Driver> verifyOtp(String phone, String otp) async {
    final data = await _send('POST', '/auth/driver/verify', {'phone': phone, 'otp': otp, 'device_id': await deviceId()});
    _token = data['token'] as String;
    await _store.write('token', _token!);
    return _saveDriver(data);
  }

  Future<Driver> _saveDriver(Map<String, dynamic> data) async {
    final j = (data['driver'] as Map).cast<String, dynamic>();
    await _store.write('driver', jsonEncode(j));
    return Driver.fromJson(j);
  }

  /// The driver saved at the last successful check, for when the phone is offline.
  Future<Driver?> savedDriver() async {
    final s = await _store.read('driver');
    return (s == null || await token == null) ? null : Driver.fromJson(jsonDecode(s) as Map<String, dynamic>);
  }

  /// The logged-in driver, or null if there's no valid session. Offline: the saved driver.
  Future<Driver?> me() async {
    if (await token == null) return null;
    try {
      return _saveDriver(await _send('GET', '/auth/me'));
    } on ApiException catch (e) {
      if (e.code == 'NO_INTERNET') return savedDriver();
      if (e.loggedOut || e.status == 403) return null;
      rethrow;
    }
  }

  Future<void> logout() async {
    await _outbox((box) => box.clear()); // shortcut: unsent actions are dropped at logout; warn in the dialog if drivers lose some
    try {
      await _send('POST', '/auth/logout');
    } on ApiException {
      // Logged out locally either way.
    }
    await _clearToken();
  }

  // Today's trip (captain-v1)
  Future<Today> today() async => Today(await _send('GET', '/trips/today', null, captainBase));
  // Board, drop and no-show also work offline: they are saved and sent later (the server accepts repeats).
  Future<void> board(String pnrOrQr) => _queueable('/trips/board', {'pnr': pnrOrQr});
  Future<void> drop(String pnr, int rating, String comments) =>
      _queueable('/trips/drop', {'pnr': pnr, 'rating': rating, 'comments': comments});
  Future<void> noShow(String pnr) => _queueable('/trips/no-show', {'pnr': pnr});
  Future<void> call(String pnr) => _send('POST', '/trips/call', {'pnr': pnr}, captainBase);

  // Profile, documents, ratings, leave, SOS (captain-v1)
  Future<Map<String, dynamic>> profile() => _send('GET', '/me', null, captainBase);
  Future<Map<String, dynamic>> ratings() => _send('GET', '/me/ratings', null, captainBase);
  Future<List<Map<String, dynamic>>> leaves() async =>
      [for (final l in (await _send('GET', '/leave', null, captainBase))['leaves'] as List) (l as Map).cast<String, dynamic>()];
  Future<void> applyLeave(DateTime start, DateTime end, String reason) => _send('POST', '/leave',
      {'start': _ymd(start), 'end': _ymd(end), 'reason': reason}, captainBase);
  Future<void> sos(String kind, double? lat, double? lng) =>
      _send('POST', '/sos', {'kind': kind, if (lat != null) 'lat': lat, if (lng != null) 'lng': lng}, captainBase);
  static String _ymd(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  // Wall (captain-v1): every call returns the fresh list of posts
  Future<List<Map<String, dynamic>>> _posts(Future<Map<String, dynamic>> r) async =>
      [for (final p in (await r)['posts'] as List) (p as Map).cast<String, dynamic>()];
  Future<List<Map<String, dynamic>>> wall() => _posts(_send('GET', '/wall', null, captainBase));
  Future<List<Map<String, dynamic>>> wallPost(String kind, String text) => _posts(_send('POST', '/wall', {'kind': kind, 'text': text}, captainBase));
  Future<List<Map<String, dynamic>>> wallLike(int id) => _posts(_send('POST', '/wall/like', {'id': id}, captainBase));
  Future<List<Map<String, dynamic>>> wallReport(int id) => _posts(_send('POST', '/wall/report', {'id': id}, captainBase));
  Future<List<Map<String, dynamic>>> wallDelete(int id) => _posts(_send('POST', '/wall/delete', {'id': id}, captainBase));

  // Fuel log (captain-v1)
  Future<Map<String, dynamic>> fuel() => _send('GET', '/fuel', null, captainBase);
  /// Saves a fill-up; returns the server's flag (odd numbers, saved anyway) and the fill-to-fill km/l, if any.
  Future<({String? flag, double? kmpl})> addFuel(Uint8List photo, double litres, double rate, double amount, int? odometer,
      {required bool typed, String? ocrText, bool fullTank = true}) async {
    final r = await _send('POST', '/fuel', null, captainBase, {
      'litres': '$litres',
      'rate': '$rate',
      'amount': '$amount',
      if (odometer != null) 'odometer': '$odometer',
      'source': typed ? 'manual' : 'ocr',
      'full_tank': fullTank ? '1' : '0',
      if (ocrText != null && ocrText.isNotEmpty) 'ocr_text': ocrText,
    }, {'photo': photo});
    return (flag: r['flag'] as String?, kmpl: (r['km_per_litre'] as num?)?.toDouble());
  }

  // Training (captain-v1): modules + progress; the server marks the quiz
  Future<Map<String, dynamic>> training() => _send('GET', '/training', null, captainBase);
  Future<Map<String, dynamic>> trainingVideo(String module, int pct) =>
      _send('POST', '/training/video', {'module': module, 'pct': pct}, captainBase);
  Future<Map<String, dynamic>> trainingQuiz(String module, List<int> answers) =>
      _send('POST', '/training/quiz', {'module': module, 'answers': answers}, captainBase);

  // Points, streak, badges, leaderboard, mileage card (captain-v1)
  Future<Map<String, dynamic>> points() => _send('GET', '/points', null, captainBase);

  // Safety alerts (captain-v1): limits are saved on the phone; alerts are logged for the weekly digest, offline too
  Future<Map<String, dynamic>> safetyLimits() => _send('GET', '/safety/limits', null, captainBase);
  Future<void> safetyEvent(Map<String, dynamic> event) =>
      _queueable('/safety/event', {...event, 'at': DateTime.now().toUtc().toIso8601String()});

  // Start checklist + odometer (captain-v1)
  Future<Checklist> checklist() async => Checklist(await _send('GET', '/checklist/today', null, captainBase));
  // lat/lng: the server checks the phone is near the car's GPS (flag only, never blocks)
  static Map<String, String> _at((double, double)? loc) => loc == null ? {} : {'lat': '${loc.$1}', 'lng': '${loc.$2}'};
  Future<Checklist> selfie(Uint8List photo, int faces, {bool accept = false, (double, double)? at}) async => Checklist(await _send(
      'POST', '/checklist/selfie', null, captainBase, {'faces': '$faces', if (accept) 'accept': '1', ..._at(at)}, {'photo': photo}));
  Future<Checklist> vehicle(Map<String, Uint8List> photos, Map<String, bool> items, {(double, double)? at}) async =>
      Checklist(await _send('POST', '/checklist/vehicle', null, captainBase, {'items': jsonEncode(items), ..._at(at)}, photos));
  Future<Checklist> skipCamera() async => Checklist(await _send('POST', '/checklist/skip', {}, captainBase));
  Future<Checklist> odometer({required String kind, required int reading, required bool typed, String? ocrText,
          Uint8List? photo, double? lat, double? lng, bool confirm = false}) async =>
      Checklist(await _send('POST', '/odometer', null, captainBase, {
        'kind': kind,
        'reading': '$reading',
        'source': typed ? 'manual' : 'ocr',
        if (ocrText != null) 'ocr_text': ocrText,
        if (lat != null) 'lat': '$lat',
        if (lng != null) 'lng': '$lng',
        if (confirm) 'confirm': '1',
      }, {if (photo != null) 'photo': photo}));
}

/// Today's start checklist (selfie, vehicle check, odometer).
class Checklist {
  Checklist(this.json);
  final Map<String, dynamic> json;

  bool get selfie => json['selfie'] == true;
  bool get vehicle => json['vehicle'] == true;
  bool get skipped => json['skipped'] == true;
  bool get canSkip => json['can_skip'] == true;
  bool get ready => json['ready'] == true;
  int? get start => ((json['odometer_start'] as Map?)?['reading'] as num?)?.toInt();
  int? get end => ((json['odometer_end'] as Map?)?['reading'] as num?)?.toInt();
  int? get lastReading => (json['last_reading'] as num?)?.toInt();
  String? get carNumber => (json['car'] as Map?)?['number'] as String?;
  String? get flag => json['flag'] as String?;
  int get doneSteps => [selfie, vehicle, start != null].where((d) => d).length;
  /// Speeding / long drives the car's own GPS logged today, even while the app was closed.
  int get carSpeeding => ((json['car_alerts'] as Map?)?['speeding'] as num?)?.toInt() ?? 0;
  int get carLongDrives => ((json['car_alerts'] as Map?)?['long_drive'] as num?)?.toInt() ?? 0;
  int get trainingDue => ((json['training'] as Map?)?['due'] as num?)?.toInt() ?? 0;
  bool get trainingBlocking => (json['training'] as Map?)?['blocking'] == true;
}
