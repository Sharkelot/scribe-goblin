import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scribegoblin_flutter/core/services.dart';
import 'package:scribegoblin_flutter/fakes/services.dart';
import 'package:scribegoblin_flutter/main.dart';
import 'package:scribegoblin_flutter/screens/settings_screen.dart';

Future<void> _pumpSettings(
  WidgetTester tester,
  FakeModelManager manager,
) async {
  FlutterSecureStorage.setMockInitialValues({});
  await tester.pumpWidget(
    ProviderScope(
      overrides: [modelManagerProvider.overrideWithValue(manager)],
      child: const MaterialApp(home: SettingsScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('whisper row shows Ready when the file exists', (tester) async {
    final manager = FakeModelManager()..whisperExists = true;
    await _pumpSettings(tester, manager);
    for (var i = 0; i < 4 && find.text('whisper.cpp base.en-q8_0').evaluate().isEmpty; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();
    }
    await tester.pumpAndSettle();
    expect(find.text('Ready ✓'), findsWidgets);
    expect(find.text('Not downloaded'), findsNothing);
  });

  testWidgets('whisper row shows progress and disables Download while downloading',
      (tester) async {
    final manager = FakeModelManager()
      ..setWhisperState(
        const WhisperDownloadState(
          status: WhisperDownloadStatus.downloading,
          downloadedBytes: 5242880,
          totalBytes: 10485760,
        ),
      );
    await _pumpSettings(tester, manager);
    for (var i = 0; i < 4 && find.text('whisper.cpp base.en-q8_0').evaluate().isEmpty; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();
    }
    await tester.pumpAndSettle();
    expect(find.textContaining('Downloading… 5.2 MB'), findsOneWidget);
    final progress = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator).first,
    );
    expect(progress.value, 0.5);
    final button = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Download').first,
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('whisper success shows SnackBar and Ready', (tester) async {
    late final FakeModelManager manager;
    manager = FakeModelManager()
      ..whisperDownloadHook = () async {
        manager.whisperExists = true;
        manager.setWhisperState(
          const WhisperDownloadState(status: WhisperDownloadStatus.ready),
        );
      };
    await _pumpSettings(tester, manager);
    for (var i = 0; i < 4 && find.text('whisper.cpp base.en-q8_0').evaluate().isEmpty; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();
    }
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Download').first);
    await tester.pumpAndSettle();
    expect(find.text('Whisper model downloaded'), findsOneWidget);
    expect(find.text('Ready ✓'), findsWidgets);
  });

  testWidgets('whisper download does not flip the notes status', (tester) async {
    final gate = Completer<void>();
    late final FakeModelManager manager;
    manager = FakeModelManager()
      ..whisperDownloadHook = () async {
        manager.setWhisperState(
          const WhisperDownloadState(status: WhisperDownloadStatus.downloading),
        );
        await gate.future;
        manager.whisperExists = true;
        manager.setWhisperState(
          const WhisperDownloadState(status: WhisperDownloadStatus.ready),
        );
      };
    await _pumpSettings(tester, manager);
    for (var i = 0; i < 4 && find.text('whisper.cpp base.en-q8_0').evaluate().isEmpty; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();
    }
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Download').first);
    await tester.pump();
    expect(find.textContaining('Downloading…'), findsOneWidget);
    // Notes row is still Ready (FakeModelManager initial state), not Downloading.
    expect(find.text('Downloading'), findsNothing);
    gate.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('notes model shows Download and progress in every state', (tester) async {
    final manager = FakeModelManager()
      ..setState(const ModelState(ModelStatus.failed, error: 'SHA-256 mismatch'));
    await _pumpSettings(tester, manager);
    for (var i = 0; i < 4 && find.text('Qwen2.5-1.5B-Instruct-Q4_K_M').evaluate().isEmpty; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();
    }
    await tester.pumpAndSettle();
    expect(find.text('Qwen2.5-1.5B-Instruct-Q4_K_M'), findsOneWidget);
    expect(find.textContaining('Not ready — Failed'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Download'), findsWidgets);
    manager.setState(const ModelState(ModelStatus.downloading));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Downloading'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    manager.setState(const ModelState(ModelStatus.ready));
    await tester.pumpAndSettle();
    expect(find.text('Ready ✓'), findsWidgets);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });
}