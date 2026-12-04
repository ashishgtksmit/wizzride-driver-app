import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import 'api.dart';
import 'i18n.dart';
import 'me.dart';
import 'theme.dart';
import 'trips.dart';

/// Picks the driver's language from a {en, hi, ne} map, falling back to English.
String pick(BuildContext context, Object? m) {
  final map = (m as Map?)?.cast<String, dynamic>() ?? const {};
  return '${map[LangScope.of(context).value] ?? map['en'] ?? ''}';
}

List<String> _pickList(BuildContext context, Object? m) {
  final map = (m as Map?)?.cast<String, dynamic>() ?? const {};
  return [for (final o in (map[LangScope.of(context).value] ?? map['en'] ?? const []) as List) '$o'];
}

/// Menu → Training: the six modules with their status (item 8e).
class TrainingScreen extends StatelessWidget {
  const TrainingScreen({super.key, required this.api, required this.onLoggedOut});
  final Api api;
  final VoidCallback onLoggedOut;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(context.t('training'))),
      body: Loaded<Map<String, dynamic>>(
        load: api.training,
        onLoggedOut: onLoggedOut,
        builder: (context, d, reload) => [
          if (d['blocking'] == true)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(context.t('training_blocking'), style: tt.bodyLarge?.copyWith(color: C.red, fontWeight: FontWeight.w700)),
            ),
          for (final m in (d['modules'] as List).cast<Map>())
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                key: Key('module_${m['id']}'),
                borderRadius: BorderRadius.circular(20),
                onTap: () async {
                  await Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => ModuleScreen(api: api, module: m.cast<String, dynamic>(), onLoggedOut: onLoggedOut)));
                  reload();
                },
                child: CardBox(
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    Icon(m['status'] == 'done' ? Icons.check_circle_rounded : Icons.play_circle_outline_rounded,
                        color: m['status'] == 'done' ? C.green : C.deepCyan, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(pick(context, m['title']), style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                        Text([if (m['safety'] == true) context.t('tr_safety'), context.t('tr_${m['status']}')].join(' · '),
                            style: tt.bodyMedium?.copyWith(color: m['status'] == 'done' ? C.muted : const Color(0xFF8A5300))),
                      ]),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: C.muted),
                  ]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One module: the video (no skipping ahead), then the quiz once 90% is watched.
class ModuleScreen extends StatefulWidget {
  const ModuleScreen({super.key, required this.api, required this.module, required this.onLoggedOut});
  final Api api;
  final Map<String, dynamic> module;
  final VoidCallback onLoggedOut;

  @override
  State<ModuleScreen> createState() => _ModuleScreenState();
}

class _ModuleScreenState extends State<ModuleScreen> {
  VideoPlayerController? _video;
  late bool _videoDone = widget.module['video_done'] == true;
  int _sent = 0; // last progress sent, in steps of 10%
  final Map<int, int> _answers = {};
  Map<String, dynamic>? _result;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_video != null) return;
    final url = pick(context, widget.module['video']);
    if (url.isEmpty) return;
    _video = VideoPlayerController.networkUrl(Uri.parse(url))
      ..addListener(_progress)
      ..initialize().then((_) => mounted ? setState(() {}) : null);
  }

  void _progress() {
    final v = _video!.value;
    if (!v.isInitialized || v.duration.inMilliseconds == 0) return;
    final pct = (100 * v.position.inMilliseconds / v.duration.inMilliseconds).floor().clamp(0, 100);
    if (pct ~/ 10 <= _sent) return;
    _sent = pct ~/ 10;
    widget.api.trainingVideo('${widget.module['id']}', pct).then((d) {
      if (mounted && pct >= 90) setState(() => _videoDone = true);
    }).catchError((Object _) {}); // progress is sent again at the next 10%
  }

  @override
  void dispose() {
    _video?.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      final quiz = widget.module['quiz'] as List;
      final r = await widget.api.trainingQuiz('${widget.module['id']}', [for (var i = 0; i < quiz.length; i++) _answers[i]!]);
      setState(() => _result = r);
    } on ApiException catch (e) {
      if (e.loggedOut) return widget.onLoggedOut();
      if (mounted) showMessage(context, errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final m = widget.module;
    final quiz = (m['quiz'] as List).cast<Map>();
    final v = _video;
    final results = (_result?['results'] as List?)?.cast<bool>();
    return Scaffold(
      appBar: AppBar(title: Text(pick(context, m['title']))),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 120), children: [
        if (m['status'] == 'refresher') Text(context.t('refresher_note'), style: tt.bodyLarge?.copyWith(color: const Color(0xFF8A5300))),
        const SizedBox(height: 8),
        if (v == null)
          CardBox(child: Text(context.t('video_soon'), key: const Key('video_soon')))
        else if (!v.value.isInitialized)
          const AspectRatio(aspectRatio: 16 / 9, child: Center(child: CircularProgressIndicator(color: C.cyan)))
        else
          Column(children: [
            ClipRRect(borderRadius: BorderRadius.circular(16), child: AspectRatio(aspectRatio: v.value.aspectRatio, child: VideoPlayer(v))),
            // play/pause only, no seek bar: the video can't be skipped ahead (decided 2026-12-04)
            ValueListenableBuilder(
              valueListenable: v,
              builder: (context, value, _) => Row(children: [
                IconButton(
                  iconSize: 40,
                  tooltip: context.t(value.isPlaying ? 'pause' : 'play'),
                  icon: Icon(value.isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded, color: C.deepCyan),
                  onPressed: () => value.isPlaying ? v.pause() : v.play(),
                ),
                Expanded(child: VideoProgressIndicator(v, allowScrubbing: false, colors: const VideoProgressColors(playedColor: C.cyan))),
              ]),
            ),
          ]),
        const SizedBox(height: 20),
        Text(context.t('quiz'), style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        if (!_videoDone)
          Text(context.t('watch_first'), key: const Key('watch_first'), style: tt.bodyLarge?.copyWith(color: C.muted))
        else ...[
          for (var i = 0; i < quiz.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CardBox(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text('${i + 1}. ${pick(context, quiz[i]['q'])}', style: const TextStyle(fontWeight: FontWeight.w700))),
                    if (results != null) Icon(results[i] ? Icons.check_rounded : Icons.close_rounded, color: results[i] ? C.green : C.red),
                  ]),
                  RadioGroup<int>(
                    groupValue: _answers[i],
                    onChanged: (x) => _result == null && x != null ? setState(() => _answers[i] = x) : null,
                    child: Column(children: [
                      for (final (j, o) in _pickList(context, quiz[i]['options']).indexed)
                        RadioListTile<int>(key: Key('q${i}_$j'), contentPadding: EdgeInsets.zero, dense: true, value: j, title: Text(o)),
                    ]),
                  ),
                ]),
              ),
            ),
          if (_result != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                context.t(_result!['passed'] == true ? 'quiz_passed' : 'quiz_failed',
                    {'score': '${_result!['score']}', 'points': '${_result!['points']}'}),
                key: const Key('quiz_result'),
                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: _result!['passed'] == true ? C.green : C.red),
              ),
            )
          else
            FilledButton(
              key: const Key('quiz_submit'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52), backgroundColor: C.cyan, foregroundColor: C.ink),
              onPressed: _busy || _answers.length < quiz.length ? null : _submit,
              child: Text(context.t('quiz_submit')),
            ),
        ],
      ]),
    );
  }
}
