import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:scribegoblin_flutter/data_control/data_services.dart';
import 'package:scribegoblin_flutter/data/database.dart';
import 'package:scribegoblin_flutter/models/model_manager.dart';
import 'package:scribegoblin_flutter/core/services.dart';
import 'package:drift/native.dart';

class _PausedDownloadClient extends http.BaseClient {
  final started = Completer<void>();
  final body = StreamController<List<int>>();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    started.complete();
    return http.StreamedResponse(body.stream, 200);
  }

  @override
  void close() {
    if (body.isClosed) return;
    body.addError(StateError('closed while reading'));
    body.close();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('whisper download emits whisper progress without touching notes states',
      () async {
    final root = await Directory.systemTemp.createTemp('sg-whisper-states-');
    addTearDown(() => root.delete(recursive: true));
    const pathChannel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(pathChannel, (_) async => root.path);
    addTearDown(
      () => messenger.setMockMethodCallHandler(pathChannel, null),
    );
    final client = _PausedDownloadClient();
    final manager = AppModelManager(client: client);
    final notesStates = <ModelState>[];
    final whisperStates = <WhisperDownloadState>[];
    final sub1 = manager.states.listen(notesStates.add);
    final sub2 = manager.whisperStates.listen(whisperStates.add);
    final download = manager.downloadWhisper().catchError((_) {});
    await client.started.future;
    // Give the async _initialize a chance to settle; it must not emit notes states.
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(
      notesStates.where((s) => s.status == ModelStatus.downloading),
      isEmpty,
    );
    expect(
      whisperStates.any(
        (s) => s.status == WhisperDownloadStatus.downloading,
      ),
      isTrue,
    );
    await manager.cancelDownloadsAndWait();
    await download;
    await sub1.cancel();
    await sub2.cancel();
  });

  for (final whisper in [false, true]) {
    test(
      'wipe deletes private data when ${whisper ? 'Whisper' : 'notes'} transfer errors on close',
      () async {
        final root = await Directory.systemTemp.createTemp('sg-model-wipe-');
        addTearDown(() => root.delete(recursive: true));
        const pathChannel = MethodChannel('plugins.flutter.io/path_provider');
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(pathChannel, (_) async => root.path);
        addTearDown(
          () => messenger.setMockMethodCallHandler(pathChannel, null),
        );

        final client = _PausedDownloadClient();
        FlutterSecureStorage.setMockInitialValues({});
        const storage = FlutterSecureStorage();
        await storage.write(key: 'private', value: 'secret');
        final manager = AppModelManager(client: client);
        final states = <ModelState>[];
        final subscription = manager.states.listen(states.add);
        final download =
            (whisper
                    ? manager.downloadWhisper()
                    : manager.download(
                        url: 'https://example.test/model',
                        sha256: List.filled(64, 'a').join(),
                      ))
                .catchError((_) {});
        await client.started.future;
        await Directory('${root.path}/sessions').create();
        await Directory('${root.path}/models').create();
        await File('${root.path}/sessions/private').writeAsString('secret');
        await File('${root.path}/scribe_goblin.sqlite')
            .writeAsString('private');
        final database = AppDatabase.forTesting(NativeDatabase.memory());
        final wipe = AppWipeService(database, storage);
        await wipe.wipe();
        await download;
        await subscription.cancel();

        expect(await Directory('${root.path}/sessions').exists(), isFalse);
        expect(await Directory('${root.path}/models').exists(), isFalse);
        expect(
          await File('${root.path}/scribe_goblin.sqlite').exists(),
          isFalse,
        );
        expect(await storage.read(key: 'private'), isNull);
        expect(
          states.where((state) => state.status == ModelStatus.ready),
          isEmpty,
        );
        expect(
          await File('${root.path}/models/$localNotesModelName.part').exists(),
          isFalse,
        );
        expect(
          await File('${root.path}/models/ggml-base.en-q8_0.bin.part').exists(),
          isFalse,
        );
      },
    );
  }
}
