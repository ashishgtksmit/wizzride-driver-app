import 'dart:io';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path_provider/path_provider.dart';

import 'i18n.dart';
import 'theme.dart';

/// Camera, on-phone AI and location, behind plain functions so tests can swap them.
/// One GPS reading while driving.
class Fix {
  const Fix(this.lat, this.lng, this.speedKmh, this.altitude, this.time);
  final double lat;
  final double lng;
  final double speedKmh;
  final double altitude; // metres; 0 = unknown on many phones
  final DateTime time;
}

Stream<Fix> _noPositions() => const Stream.empty();
void _noSound(String asset) {}
final _player = AudioPlayer();

class Capture {
  const Capture({required this.photo, required this.countFaces, required this.readText, required this.location, required this.faceYaw,
      this.positions = _noPositions, this.play = _noSound});

  /// Plays a clip from assets/ (spoken alerts, recorded in each language so they work offline).
  final void Function(String asset) play;

  /// GPS readings while the app is open (safety alerts). Empty if location isn't allowed.
  final Stream<Fix> Function() positions;

  /// Live camera only (no gallery). Null if the driver backs out.
  final Future<Uint8List?> Function(BuildContext context, {required bool selfie, required String hintKey}) photo;

  /// Faces found in a photo (ML Kit, on the phone).
  final Future<int> Function(Uint8List jpeg) countFaces;

  /// All text read from a photo (ML Kit, on the phone).
  final Future<String> Function(Uint8List jpeg) readText;

  /// How far the one face in the photo is turned left/right, in degrees (ML Kit), or null unless exactly one face.
  final Future<double?> Function(Uint8List jpeg) faceYaw;

  /// Current position, or null if not allowed / not found quickly.
  final Future<(double, double)?> Function() location;

  static Capture device() => Capture(
        photo: (context, {required selfie, required hintKey}) => Navigator.push<Uint8List>(
          context,
          MaterialPageRoute(fullscreenDialog: true, builder: (_) => CameraScreen(selfie: selfie, hintKey: hintKey)),
        ),
        countFaces: (jpeg) => _withFile(jpeg, (path) async {
          final d = FaceDetector(options: FaceDetectorOptions(performanceMode: FaceDetectorMode.accurate));
          try {
            return (await d.processImage(InputImage.fromFilePath(path))).length;
          } finally {
            await d.close();
          }
        }),
        readText: (jpeg) => _withFile(jpeg, (path) async {
          final r = TextRecognizer();
          try {
            return (await r.processImage(InputImage.fromFilePath(path))).text;
          } finally {
            await r.close();
          }
        }),
        faceYaw: (jpeg) => _withFile(jpeg, (path) async {
          final d = FaceDetector(options: FaceDetectorOptions(performanceMode: FaceDetectorMode.accurate));
          try {
            final faces = await d.processImage(InputImage.fromFilePath(path));
            return faces.length == 1 ? faces.single.headEulerAngleY : null;
          } finally {
            await d.close();
          }
        }),
        location: () async {
          try {
            var p = await Geolocator.checkPermission();
            if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
            if (p == LocationPermission.denied || p == LocationPermission.deniedForever) return null;
            final pos = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(timeLimit: Duration(seconds: 8)));
            return (pos.latitude, pos.longitude);
          } catch (_) {
            return null; // location helps the review, but never blocks the driver
          }
        },
        play: (asset) => _player.play(AssetSource(asset)).catchError((_) {}), // a missing clip must never break an alert
        positions: () async* {
          var p = await Geolocator.checkPermission();
          if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
          if (p == LocationPermission.denied || p == LocationPermission.deniedForever) return;
          // shortcut: foreground only (no background service); drivers keep the app open on the dashboard
          yield* Geolocator.getPositionStream(locationSettings: const LocationSettings(distanceFilter: 10))
              .where((pos) => pos.speed >= 0)
              .map((pos) => Fix(pos.latitude, pos.longitude, pos.speed * 3.6, pos.altitude, pos.timestamp));
        },
      );

  static Future<T> _withFile<T>(Uint8List bytes, Future<T> Function(String path) job) async {
    final f = File('${(await getTemporaryDirectory()).path}/cap_${DateTime.now().microsecondsSinceEpoch}.jpg');
    await f.writeAsBytes(bytes);
    try {
      return await job(f.path);
    } finally {
      if (await f.exists()) await f.delete();
    }
  }
}

/// The odometer number in OCR text: the longest run of 4–7 digits, either solid ("052140") or one digit
/// per box ("0 5 2 1 4 0"). Ignores trip meters (0.0), clocks (12:45) and speed marks (120 60).
String? pickOdometer(String text) {
  final runs = RegExp(r'(?<![\d.:])(?:\d{4,7}|\d(?: \d){3,6})(?![\d.:])')
      .allMatches(text)
      .map((m) => m.group(0)!.replaceAll(' ', ''))
      .toList();
  if (runs.isEmpty) return null;
  runs.sort((a, b) => b.length.compareTo(a.length));
  return int.parse(runs.first).toString(); // drops leading zeros: 052140 -> 52140
}

/// Full-screen live camera with a guide (circle for the selfie, frame otherwise). Pops with JPEG bytes.
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key, required this.selfie, required this.hintKey});
  final bool selfie;
  final String hintKey;

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _cam;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    try {
      final cams = await availableCameras();
      final want = widget.selfie ? CameraLensDirection.front : CameraLensDirection.back;
      final cam = cams.firstWhere((c) => c.lensDirection == want, orElse: () => cams.first);
      final c = CameraController(cam, ResolutionPreset.high, enableAudio: false, imageFormatGroup: ImageFormatGroup.jpeg);
      await c.initialize();
      if (!mounted) return c.dispose();
      setState(() => _cam = c);
    } catch (_) {
      if (mounted) setState(() => _error = 'camera_error');
    }
  }

  @override
  void dispose() {
    _cam?.dispose();
    super.dispose();
  }

  Future<void> _shoot() async {
    if (_busy || _cam == null) return;
    setState(() => _busy = true);
    try {
      final file = await _cam!.takePicture();
      final bytes = await file.readAsBytes();
      if (mounted) Navigator.pop(context, bytes);
    } catch (_) {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cam = _cam;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(fit: StackFit.expand, children: [
        if (cam != null) Center(child: CameraPreview(cam)),
        if (_error != null)
          Center(child: Text(context.t(_error!), style: const TextStyle(color: Colors.white, fontSize: 18), textAlign: TextAlign.center)),
        IgnorePointer(child: CustomPaint(painter: _GuidePainter(circle: widget.selfie))),
        SafeArea(
          child: Column(children: [
            Align(
              alignment: Alignment.topLeft,
              child: IconButton(
                tooltip: context.t('cancel'),
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded, color: Colors.white, size: 30),
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(context.t(widget.hintKey),
                  textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 24),
            Semantics(
              button: true,
              label: context.t('take_photo'),
              child: GestureDetector(
                key: const Key('shutter'),
                onTap: _shoot,
                child: Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 5)),
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: _busy ? C.muted : C.cyan)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ]),
        ),
      ]),
    );
  }
}

class _GuidePainter extends CustomPainter {
  _GuidePainter({required this.circle});
  final bool circle;

  @override
  void paint(Canvas canvas, Size size) {
    final hole = circle
        ? (Path()..addOval(Rect.fromCenter(center: Offset(size.width / 2, size.height * 0.4), width: size.width * 0.7, height: size.width * 0.9)))
        : (Path()
          ..addRRect(RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset(size.width / 2, size.height * 0.4), width: size.width * 0.85, height: size.width * 0.5),
              const Radius.circular(20))));
    canvas.drawPath(Path.combine(PathOperation.difference, Path()..addRect(Offset.zero & size), hole),
        Paint()..color = Colors.black.withValues(alpha: 0.55));
    canvas.drawPath(hole, Paint()
      ..color = C.cyan
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3);
  }

  @override
  bool shouldRepaint(_GuidePainter old) => old.circle != circle;
}
