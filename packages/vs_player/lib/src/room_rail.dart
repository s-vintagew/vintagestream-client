import 'package:flutter/material.dart';
import 'package:vs_core/vs_core.dart';

const _brandRed = Color(0xFFE50914);

class RoomRail extends StatelessWidget {
  const RoomRail({
    super.key,
    required this.code,
    required this.isHost,
    required this.room,
    required this.showMembers,
    required this.syncBusy,
    required this.copied,
    required this.error,
    required this.closed,
    required this.onCopy,
    required this.onToggleMembers,
    required this.onSync,
    required this.onLeave,
  });

  final String code;
  final bool isHost;
  final WatchRoom? room;
  final bool showMembers;
  final bool syncBusy;
  final bool copied;
  final String? error;
  final String? closed;
  final VoidCallback onCopy;
  final VoidCallback onToggleMembers;
  final VoidCallback? onSync;
  final VoidCallback onLeave;

  bool get _panelOpen =>
      showMembers ||
      (error != null && error!.isNotEmpty) ||
      (closed != null && closed!.isNotEmpty);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {},
            onDoubleTap: () {},
            onPanStart: (_) {},
            onPanUpdate: (_) {},
            onPanEnd: (_) {},
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _Rail(
                  code: code,
                  isHost: isHost,
                  count: room?.memberCount,
                  syncBusy: syncBusy,
                  copied: copied,
                  onCopy: onCopy,
                  onToggleMembers: onToggleMembers,
                  onSync: onSync,
                  onLeave: onLeave,
                ),
                if (_panelOpen) ...[
                  const SizedBox(width: 8),
                  _MembersPanel(
                    room: room,
                    isHost: isHost,
                    error: error,
                    closed: closed,
                    showMembers: showMembers,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({
    required this.code,
    required this.isHost,
    required this.count,
    required this.syncBusy,
    required this.copied,
    required this.onCopy,
    required this.onToggleMembers,
    required this.onSync,
    required this.onLeave,
  });

  final String code;
  final bool isHost;
  final int? count;
  final bool syncBusy;
  final bool copied;
  final VoidCallback onCopy;
  final VoidCallback onToggleMembers;
  final VoidCallback? onSync;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.72),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 76,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.groups, color: _brandRed, size: 18),
            const SizedBox(height: 2),
            Text(
              isHost ? 'HOST' : 'GUEST',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 6),
            InkWell(
              onTap: onCopy,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    Text(
                      code,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Icon(
                      copied ? Icons.check : Icons.copy,
                      size: 14,
                      color: copied ? Colors.greenAccent : Colors.white54,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            _RailButton(
              tooltip: 'Members',
              onPressed: onToggleMembers,
              child: Text(
                count == null ? '…' : '$count in',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            _RailButton(
              tooltip: 'Sync to whoever is furthest behind',
              onPressed: syncBusy ? null : onSync,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  syncBusy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _brandRed,
                          ),
                        )
                      : const Icon(
                          Icons.refresh,
                          color: Colors.white,
                          size: 18,
                        ),
                  const SizedBox(height: 2),
                  const Text(
                    'SYNC',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
            ),
            _RailButton(
              tooltip: 'Leave room',
              onPressed: onLeave,
              child: const Icon(Icons.logout, color: Colors.white, size: 18),
            ),
          ],
        ),
      ),
    );
  }
}

class _RailButton extends StatelessWidget {
  const _RailButton({
    required this.tooltip,
    required this.onPressed,
    required this.child,
  });

  final String tooltip;
  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 4),
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }
}

class _MembersPanel extends StatelessWidget {
  const _MembersPanel({
    required this.room,
    required this.isHost,
    required this.error,
    required this.closed,
    required this.showMembers,
  });

  final WatchRoom? room;
  final bool isHost;
  final String? error;
  final String? closed;
  final bool showMembers;

  @override
  Widget build(BuildContext context) {
    final members = room?.members ?? const <WatchRoomMember>[];
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 240),
      child: Material(
        color: const Color(0xF2141418),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showMembers && members.isNotEmpty) ...[
                const Text(
                  'IN THIS ROOM',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 8),
                for (final member in members) _MemberRow(member: member),
                const SizedBox(height: 8),
                Text(
                  isHost
                      ? 'Sync jumps everyone to the furthest-behind viewer.'
                      : 'Sync jumps everyone to the furthest-behind viewer. The host still owns play, pause, and seek.',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
              ] else if (showMembers) ...[
                const Text(
                  'Waiting for the room…',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
              if (error != null && error!.isNotEmpty) ...[
                if (showMembers) const SizedBox(height: 8),
                Text(
                  error!,
                  style: const TextStyle(color: Color(0xFFFF8A80), height: 1.3),
                ),
              ],
              if (closed != null && closed!.isNotEmpty) ...[
                if (showMembers || (error != null && error!.isNotEmpty))
                  const SizedBox(height: 8),
                Text(
                  closed!,
                  style: const TextStyle(color: Color(0xFFFFE082), height: 1.3),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.member});

  final WatchRoomMember member;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              member.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (member.positionMs != null) ...[
            Text(
              _fmt(Duration(milliseconds: member.positionMs!)),
              style: const TextStyle(color: Colors.white54, fontSize: 11),
            ),
            const SizedBox(width: 6),
          ],
          if (member.isHost)
            const Text(
              'HOST',
              style: TextStyle(
                color: _brandRed,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
        ],
      ),
    );
  }

  String _fmt(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (h > 0) return '$h:$m:$s';
    return '$m:$s';
  }
}
