import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scribegoblin_flutter/fakes/services.dart';
import 'package:scribegoblin_flutter/main.dart';
import 'package:scribegoblin_flutter/screens/recording_screen.dart';
import 'package:scribegoblin_flutter/screens/settings_screen.dart';

void main() {
  test('formatElapsed formats mm:ss and h:mm:ss', () {
    expect(formatElapsed(Duration.zero), '00:00');
    expect(formatElapsed(const Duration(seconds: 65)), '01:05');
    expect(formatElapsed(const Duration(seconds: 3725)), '1:02:05');
  });

  testWidgets('settings hides cloud fields while local and reveals per engine', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [modelManagerProvider.overrideWithValue(FakeModelManager())],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('OpenAI-compatible base URL'), findsNothing);
    expect(find.text('OpenAI-compatible model name'), findsNothing);
    expect(find.text('Cloud transcription model name'), findsNothing);
    expect(find.text('API key (stored in secure storage)'), findsNothing);

    final transcription = find.byType(SegmentedButton<String>).at(0);
    final notes = find.byType(SegmentedButton<String>).at(1);

    await tester.tap(
      find.descendant(of: transcription, matching: find.text('Cloud')),
    );
    await tester.pumpAndSettle();
    expect(find.text('OpenAI-compatible base URL'), findsOneWidget);
    expect(find.text('Cloud transcription model name'), findsOneWidget);
    expect(find.text('API key (stored in secure storage)'), findsOneWidget);
    expect(find.text('OpenAI-compatible model name'), findsNothing);

    await tester.tap(find.descendant(of: notes, matching: find.text('Cloud')));
    await tester.pumpAndSettle();
    expect(find.text('OpenAI-compatible model name'), findsOneWidget);
  });

  testWidgets('settings save preserves hidden cloud values', (tester) async {
    FlutterSecureStorage.setMockInitialValues({
      'cloudEndpoint': 'https://example.test/v1',
      'cloudApiKey': 'sk-test',
      'cloudModel': 'notes-model',
      'cloudTranscriptionModel': 'stt-model',
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [modelManagerProvider.overrideWithValue(FakeModelManager())],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('OpenAI-compatible base URL'), findsNothing);

    await tester.ensureVisible(find.text('Save settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save settings'));
    await tester.pumpAndSettle();

    const storage = FlutterSecureStorage();
    expect(await storage.read(key: 'cloudEndpoint'), 'https://example.test/v1');
    expect(await storage.read(key: 'cloudApiKey'), 'sk-test');
    expect(await storage.read(key: 'cloudModel'), 'notes-model');
    expect(await storage.read(key: 'cloudTranscriptionModel'), 'stt-model');
    expect(await storage.read(key: 'notesEngine'), 'local');
    expect(await storage.read(key: 'transcriptionEngine'), 'local');
  });
}
