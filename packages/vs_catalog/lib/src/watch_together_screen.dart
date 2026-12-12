import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vs_core/vs_core.dart';
import 'package:vs_ui/vs_ui.dart';

enum _RoomStep { choose, join, create }

class _Playable {
  const _Playable({required this.id, required this.title, required this.kind});

  final String id;
  final String title;
  final String kind;
}

class WatchTogetherScreen extends StatefulWidget {
  const WatchTogetherScreen({
    super.key,
    required this.api,
    required this.settings,
    this.library,
  });

  final VintageStreamApi api;
  final AppSettings settings;
  final Library? library;

  @override
  State<WatchTogetherScreen> createState() => _WatchTogetherScreenState();
}

class _WatchTogetherScreenState extends State<WatchTogetherScreen> {
  _RoomStep _step = _RoomStep.choose;
  late final TextEditingController _nameController;
  late final TextEditingController _codeController;
  late final TextEditingController _queryController;
  Library? _library;
  _Playable? _selected;
  var _busy = false;
  var _loadingLibrary = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _library = widget.library;
    _nameController = TextEditingController(text: widget.settings.displayName);
    _codeController = TextEditingController();
    _queryController = TextEditingController();
    if (_library == null) _loadLibrary();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _loadLibrary() async {
    setState(() {
      _loadingLibrary = true;
      _error = null;
    });
    try {
      final library = await widget.api.fetchLibrary();
      if (!mounted) return;
      setState(() {
        _library = library;
        _loadingLibrary = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _loadingLibrary = false;
        _error = err.toString();
      });
    }
  }

  List<_Playable> get _playable {
    final library = _library;
    if (library == null) return const [];
    final items = <_Playable>[];
    for (final movie in library.movies) {
      items.add(_Playable(id: movie.id, title: movie.title, kind: 'Movie'));
    }
    for (final show in library.shows) {
      for (final ep in show.episodes) {
        items.add(
          _Playable(
            id: ep.id,
            title: _episodeTitle(show.title, ep),
            kind: 'Episode',
          ),
        );
      }
    }
    for (final item in library.marvel) {
      if (item.isShow) {
        for (final ep in item.episodes) {
          items.add(
            _Playable(
              id: ep.id,
              title: _episodeTitle(item.title, ep),
              kind: 'Marvel',
            ),
          );
        }
      } else {
        items.add(_Playable(id: item.id, title: item.title, kind: 'Marvel'));
      }
    }
    return items;
  }

  String _episodeTitle(String showTitle, Episode ep) {
    if (ep.season != null && ep.episode != null) {
      final season = ep.season!.toString().padLeft(2, '0');
      final episode = ep.episode!.toString().padLeft(2, '0');
      return '$showTitle · S${season}E$episode · ${ep.title}';
    }
    return '$showTitle · ${ep.title}';
  }

  Future<String> _saveName() =>
      widget.settings.setDisplayName(_nameController.text);

  Future<void> _join() async {
    final code = _codeController.text.trim().toUpperCase().replaceAll(
      RegExp(r'[^A-Z0-9]'),
      '',
    );
    if (code.length < 4) {
      setState(() => _error = 'Enter the 4-character room code.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final name = await _saveName();
      final room = await widget.api.joinWatchRoom(
        code: code,
        deviceId: widget.settings.deviceId,
        name: name,
      );
      if (!mounted) return;
      Navigator.of(context).pop(room);
    } on ApiException catch (err) {
      if (!mounted) return;
      setState(() => _error = err.message);
    } catch (err) {
      if (!mounted) return;
      setState(() => _error = err.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _create() async {
    final selected = _selected;
    if (selected == null) {
      setState(() => _error = 'Pick a title to watch together.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final name = await _saveName();
      final room = await widget.api.createWatchRoom(
        mediaId: selected.id,
        title: selected.title,
        deviceId: widget.settings.deviceId,
        name: name,
      );
      if (!mounted) return;
      Navigator.of(context).pop(room);
    } on ApiException catch (err) {
      if (!mounted) return;
      setState(() => _error = err.message);
    } catch (err) {
      if (!mounted) return;
      setState(() => _error = err.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _goChoose() {
    setState(() {
      _step = _RoomStep.choose;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final title = switch (_step) {
      _RoomStep.choose => 'Watch together',
      _RoomStep.join => 'Join a room',
      _RoomStep.create => 'Create a room',
    };
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: _step == _RoomStep.choose ? 'Back' : 'Choose again',
          onPressed: _step == _RoomStep.choose
              ? () => Navigator.of(context).maybePop()
              : _goChoose,
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(title),
      ),
      body: switch (_step) {
        _RoomStep.choose => _buildChoose(),
        _RoomStep.join => _buildJoin(),
        _RoomStep.create => _buildCreate(),
      },
    );
  }

  Widget _buildChoose() {
    final name = widget.settings.displayName;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        const Text(
          'Start a room or enter a code from the host. Everyone lands on the same playhead.',
          style: TextStyle(color: VsTheme.muted, height: 1.4),
        ),
        const SizedBox(height: 8),
        Text(
          'You appear as $name. Change that any time in Settings.',
          style: const TextStyle(color: VsTheme.muted, height: 1.4),
        ),
        const SizedBox(height: 24),
        _ChoiceCard(
          color: VsTheme.brandRed,
          icon: Icons.add,
          title: 'Create a room',
          subtitle: 'Pick a title and share the code',
          onTap: () => setState(() {
            _step = _RoomStep.create;
            _error = null;
          }),
        ),
        const SizedBox(height: 12),
        _ChoiceCard(
          color: VsTheme.card,
          icon: Icons.meeting_room_outlined,
          title: 'Join a room',
          subtitle: 'Enter the host’s 4-character code',
          bordered: true,
          onTap: () => setState(() {
            _step = _RoomStep.join;
            _error = null;
          }),
        ),
      ],
    );
  }

  Widget _buildJoin() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        const Text(
          'Ask the host for the code on their player.',
          style: TextStyle(color: VsTheme.muted, height: 1.4),
        ),
        const SizedBox(height: 20),
        const Text('Room code', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        TextField(
          controller: _codeController,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          textAlign: TextAlign.center,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
            LengthLimitingTextInputFormatter(4),
            _UpperCaseFormatter(),
          ],
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            letterSpacing: 10,
          ),
          decoration: const InputDecoration(hintText: 'K7MQ'),
          onSubmitted: (_) => _busy ? null : _join(),
        ),
        const SizedBox(height: 20),
        const Text(
          'Display name',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          maxLength: 32,
          decoration: const InputDecoration(
            hintText: 'How others see you',
            counterText: '',
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(
            _error!,
            style: const TextStyle(color: VsTheme.brandRed, height: 1.35),
          ),
        ],
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _busy ? null : _join,
          style: FilledButton.styleFrom(
            backgroundColor: VsTheme.brandRed,
            minimumSize: const Size.fromHeight(52),
          ),
          child: Text(_busy ? 'Joining…' : 'Join room'),
        ),
      ],
    );
  }

  Widget _buildCreate() {
    final query = _queryController.text.trim().toLowerCase();
    final all = _playable;
    final filtered = query.isEmpty
        ? all
        : all
              .where((item) => item.title.toLowerCase().contains(query))
              .toList();
    final shown = filtered.length > 80 ? filtered.sublist(0, 80) : filtered;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'You become the host. Guests follow your play, pause, and seek. Anyone can sync to the person furthest behind.',
                style: TextStyle(color: VsTheme.muted, height: 1.4),
              ),
              const SizedBox(height: 16),
              const Text(
                'Display name',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                maxLength: 32,
                decoration: const InputDecoration(
                  hintText: 'How others see you',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Title',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _queryController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Search movies or episodes',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(child: _buildTitleList(shown, filtered.length, all.isEmpty)),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_selected != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Selected: ${_selected!.title}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: VsTheme.muted),
                  ),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      color: VsTheme.brandRed,
                      height: 1.35,
                    ),
                  ),
                ),
              FilledButton(
                onPressed: _busy || _selected == null ? null : _create,
                style: FilledButton.styleFrom(
                  backgroundColor: VsTheme.brandRed,
                  minimumSize: const Size.fromHeight(52),
                ),
                child: Text(_busy ? 'Creating…' : 'Create room'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTitleList(
    List<_Playable> shown,
    int matchCount,
    bool libraryEmpty,
  ) {
    if (_loadingLibrary) {
      return const Center(
        child: CircularProgressIndicator(color: VsTheme.brandRed),
      );
    }
    if (libraryEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No titles in the library yet.',
            style: TextStyle(color: VsTheme.muted),
          ),
        ),
      );
    }
    if (shown.isEmpty) {
      return const Center(
        child: Text('No titles match.', style: TextStyle(color: VsTheme.muted)),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: shown.length + (matchCount > shown.length ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        if (index >= shown.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Keep typing to narrow the list.',
              style: TextStyle(color: VsTheme.muted),
            ),
          );
        }
        final item = shown[index];
        final active = _selected?.id == item.id;
        return Material(
          color: active
              ? VsTheme.brandRed.withValues(alpha: 0.18)
              : VsTheme.card,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() {
              _selected = item;
              _error = null;
            }),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.kind.toUpperCase(),
                          style: const TextStyle(
                            color: VsTheme.muted,
                            fontSize: 11,
                            letterSpacing: 0.6,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (active)
                    const Icon(Icons.check_circle, color: VsTheme.brandRed),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.color,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.bordered = false,
  });

  final Color color;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: bordered ? Border.all(color: Colors.white12) : null,
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: bordered ? 0.25 : 0.18),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: bordered
                            ? VsTheme.muted
                            : Colors.white.withValues(alpha: 0.85),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white70),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final upper = newValue.text.toUpperCase();
    return newValue.copyWith(text: upper, selection: newValue.selection);
  }
}
