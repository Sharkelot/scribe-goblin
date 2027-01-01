import 'dart:async';
import 'dart:io' show Platform;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../main.dart';
import '../core/services.dart';
import '../store/store.dart';
import '../widgets/goblin_art.dart';

String formatElapsed(Duration d) {
  final totalSeconds = d.inSeconds < 0 ? 0 : d.inSeconds;
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;
  String two(int n) => n.toString().padLeft(2, '0');
  return hours > 0
      ? '$hours:${two(minutes)}:${two(seconds)}'
      : '${two(minutes)}:${two(seconds)}';
}

Future<bool> requiresUnlockAfterRecovery(
  RecorderController recorder,
  EntitlementStore entitlements,
) async {
  await recorder.ready;
  return requiresUnlock(
    await entitlements.recordedSessions,
    await entitlements.unlocked,
  );
}

class RecordingScreen extends ConsumerStatefulWidget {
  const RecordingScreen({super.key});
  @override
  ConsumerState<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends ConsumerState<RecordingScreen> {
  final title = TextEditingController(text: 'New session');
  int? sessionId;
  bool recording = false;
  bool paused = false;
  bool busy = false;
  DateTime? _startedAt;
  Duration _pausedTotal = Duration.zero;
  DateTime? _pausedAt;
  Timer? _elapsedTimer;

  Duration? get _elapsed {
    final started = _startedAt;
    if (started == null) return null;
    return (_pausedAt ?? DateTime.now()).difference(started) - _pausedTotal;
  }

  Future<void> _start() async {
    final database = ref.read(databaseProvider);
    final entitlements = ref.read(entitlementStoreProvider);
    final recorder = ref.read(recorderProvider);
    bool needsUnlock;
    try {
      needsUnlock = await requiresUnlockAfterRecovery(recorder, entitlements);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not verify recording access: $error')),
        );
      }
      return;
    }
    if (needsUnlock) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Unlock Scribe Goblin'),
          content: const Text(
            'Record two sessions for free, then unlock unlimited sessions for \$4.99.',
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await entitlements.restore();
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Restore purchases'),
            ),
            FilledButton(
              onPressed: () async {
                await entitlements.buy();
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Unlock'),
            ),
          ],
        ),
      );
      if (!await entitlements.unlocked) return;
    }
    if (!await ref.read(microphonePermissionProvider).request()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Microphone permission is needed to record.'),
          ),
        );
      }
      return;
    }
    if (Platform.isAndroid) await Permission.notification.request();
    final id = await database.createSession(title.text);
    await recorder.start(id);
    await database.updateStatus(id, 'RECORDING');
    _elapsedTimer?.cancel();
    _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && recording) setState(() {});
    });
    setState(() {
      sessionId = id;
      recording = true;
      _startedAt = DateTime.now();
      _pausedTotal = Duration.zero;
      _pausedAt = null;
    });
  }

  Future<void> _togglePause() async {
    final recorder = ref.read(recorderProvider);
    final next = !paused;
    if (next) {
      await recorder.pause();
      _pausedAt = DateTime.now();
    } else {
      await recorder.resume();
      final pausedAt = _pausedAt;
      if (pausedAt != null) {
        _pausedTotal += DateTime.now().difference(pausedAt);
      }
      _pausedAt = null;
    }
    await ref
        .read(databaseProvider)
        .updateStatus(sessionId!, next ? 'PAUSED' : 'RECORDING');
    setState(() => paused = next);
  }

  Future<void> _stop() async {
    setState(() => busy = true);
    final id = sessionId!;
    await ref.read(recorderProvider).stop();
    await ref.read(databaseProvider).updateStatus(id, 'RECORDED');
    _elapsedTimer?.cancel();
    _elapsedTimer = null;
    if (mounted) {
      setState(() {
        recording = false;
        paused = false;
        busy = false;
        _startedAt = null;
        _pausedTotal = Duration.zero;
        _pausedAt = null;
      });
    }
  }

  @override
  void dispose() {
    _elapsedTimer?.cancel();
    title.dispose();
    super.dispose();
  }

  // The parent Scaffold shrinks this page for the keyboard (nested pages never see
  // viewInsets), so short available height means the keyboard is up: drop the art
  // so the name field and Start recording stay visible.
  static bool compact(BoxConstraints c) =>
      c.hasBoundedHeight && c.maxHeight < 440;

  @override
  Widget build(BuildContext context) {
    final elapsed = _elapsed;
    return Scaffold(
      appBar: AppBar(title: const Text('Recording')),
      // Scrolls so the keyboard on short screens cannot overflow the column.
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.hasBoundedHeight
                  ? constraints.maxHeight
                  : 0,
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: GoblinArt(
                      asset: recording
                          ? GoblinArtAssets.d20
                          : GoblinArtAssets.mascot,
                      width: recording ? 112 : (compact(constraints) ? 0 : 120),
                      height: recording
                          ? 112
                          : (compact(constraints) ? 0 : 160),
                      semanticLabel: 'Recording flow',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    recording
                        ? paused
                              ? 'Recording paused'
                              : 'Recording in progress'
                        : 'Start a session',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  if (recording && elapsed != null) ...[
                    const SizedBox(height: 8),
                    Semantics(
                      label: 'Elapsed recording time',
                      excludeSemantics: true,
                      child: Text(
                        formatElapsed(elapsed),
                        style: Theme.of(context).textTheme.displayMedium
                            ?.copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (!recording)
                    TextField(
                      controller: title,
                      autofocus: false,
                      decoration: const InputDecoration(
                        labelText: 'Session name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  const SizedBox(height: 16),
                  if (!recording)
                    FilledButton.icon(
                      onPressed: _start,
                      icon: const Icon(Icons.mic),
                      label: const Text('Start recording'),
                    ),
                  if (recording)
                    Wrap(
                      spacing: 12,
                      children: [
                        OutlinedButton.icon(
                          onPressed: busy ? null : _togglePause,
                          icon: Icon(paused ? Icons.play_arrow : Icons.pause),
                          label: Text(paused ? 'Resume' : 'Pause'),
                        ),
                        FilledButton.icon(
                          onPressed: busy ? null : _stop,
                          icon: const Icon(Icons.stop),
                          label: Text(busy ? 'Saving…' : 'Stop recording'),
                        ),
                      ],
                    ),
                  if (!recording && sessionId != null)
                    const Padding(
                      padding: EdgeInsets.only(top: 16),
                      child: Text(
                        'Recording saved. Audio segments are in the library.',
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
