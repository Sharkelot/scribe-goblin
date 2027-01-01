import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../main.dart';
import '../widgets/goblin_art.dart';
import 'recording_screen.dart';
import 'session_detail_screen.dart';

String _formatDate(int millisecondsSinceEpoch) {
  final d = DateTime.fromMillisecondsSinceEpoch(
    millisecondsSinceEpoch,
  ).toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
}

String sessionSubtitle(Session s) {
  final date = _formatDate(s.createdAt);
  return s.durationMs == 0
      ? '${s.status} • $date'
      : '${s.status} • $date • ${formatElapsed(Duration(milliseconds: s.durationMs))}';
}

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});
  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  String query = '';

  Future<void> _create() async {
    final title = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New session'),
        content: TextField(
          controller: title,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Session name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, title.text),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    if (value == null) return;
    final id = await ref.read(databaseProvider).createSession(value);
    if (mounted) _open(id);
  }

  void _open(int id) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => SessionDetailScreen(sessionId: id)),
  );

  Future<void> _rename(Session session) async {
    final title = TextEditingController(text: session.title);
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename session'),
        content: TextField(
          controller: title,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Session name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, title.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (value != null && value.trim().isNotEmpty) {
      await ref.read(databaseProvider).renameSession(session.id, value);
    }
  }

  Future<void> _delete(Session session) async {
    final remove = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete session?'),
        content: Text('Delete “${session.title}” and its notes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (remove == true) {
      await ref.read(databaseProvider).deleteSession(session.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final database = ref.watch(databaseProvider);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scribe Goblin'),
        actions: [
          IconButton(
            tooltip: 'Export library',
            onPressed: () async {
              final message = await ref
                  .read(exportServiceProvider)
                  .exportLibrary();
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(message)));
              }
            },
            icon: const Icon(Icons.ios_share),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _create,
        icon: const Icon(Icons.add),
        label: const Text('New session'),
      ),
      body: Column(
        children: [
          const ScreenHeader(
            title: 'Your chronicles',
            subtitle: 'Sessions, notes and recordings for your table.',
            art: GoblinArtAssets.mascot,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              onChanged: (value) => setState(() => query = value),
              decoration: const InputDecoration(
                labelText: 'Search sessions',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Session>>(
              stream: database.watchSessions(query: query),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Could not load sessions: ${snapshot.error}'),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final sessions = snapshot.data!;
                if (sessions.isEmpty) {
                  return const EmptyState(
                    title: 'No sessions yet',
                    message: 'Tap New session to start recording and taking notes for your table.',
                    alignTop: true,
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: sessions.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final session = sessions[index];
                    return ListTile(
                      minVerticalPadding: 12,
                      leading: Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: const GoblinArt(
                          asset: GoblinArtAssets.d20,
                          width: 32,
                          height: 32,
                          decorative: true,
                        ),
                      ),
                      title: Text(session.title),
                      subtitle: Text(sessionSubtitle(session)),
                      onTap: () => _open(session.id),
                      trailing: PopupMenuButton<String>(
                        tooltip: 'Session actions',
                        onSelected: (action) => action == 'rename'
                            ? _rename(session)
                            : _delete(session),
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'rename', child: Text('Rename')),
                          PopupMenuItem(value: 'delete', child: Text('Delete')),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
