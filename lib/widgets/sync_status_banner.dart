import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/connectivity_controller.dart';
import '../controllers/plan_controller.dart';
import '../controllers/session_controller.dart';

enum _SyncState { hidden, offline, syncing, synced }

/// CUSTOM COMPONENT: a slim banner under the app bar that shows the
/// connection and sync state:
///
/// * offline            – amber: changes are kept on the phone
/// * back online + queue – blue: "Syncing N changes…"
/// * back online, done   – green: "Back online · all changes saved"
///
/// It slides in and out, and takes no space when everything is normal.
class SyncStatusBanner extends StatelessWidget {
  const SyncStatusBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final net = context.watch<ConnectivityController>();
    final pending =
        context.watch<SessionController>().pendingIds.length + context.watch<PlanController>().pendingIds.length;

    final state = !net.isOnline
        ? _SyncState.offline
        : (pending > 0 && net.recentlyReconnected)
            ? _SyncState.syncing
            : net.justReconnected
                ? _SyncState.synced
                : _SyncState.hidden;

    final (Color bg, Color fg, IconData icon, String message) = switch (state) {
      _SyncState.offline => (
          const Color(0xFFF59E0B),
          const Color(0xFF3B2300),
          Icons.cloud_off_rounded,
          pending == 0
              ? "You're offline. You can keep using AceCoach; changes are saved on this phone."
              : "You're offline. $pending ${pending == 1 ? 'change is' : 'changes are'} saved on this phone and will sync later.",
        ),
      _SyncState.syncing => (
          const Color(0xFF2563EB),
          Colors.white,
          Icons.cloud_sync_rounded,
          'Back online. Syncing $pending ${pending == 1 ? 'change' : 'changes'}…',
        ),
      _SyncState.synced => (
          const Color(0xFF0E9F6E),
          Colors.white,
          Icons.cloud_done_rounded,
          'Back online. All changes are saved.',
        ),
      _SyncState.hidden => (Colors.transparent, Colors.transparent, Icons.cloud_done_rounded, ''),
    };

    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      child: state == _SyncState.hidden
          ? const SizedBox(width: double.infinity)
          : Semantics(
              liveRegion: true, // screen readers announce changes
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: double.infinity,
                color: bg,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    Icon(icon, color: fg, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(message, style: TextStyle(color: fg, fontWeight: FontWeight.w600)),
                    ),
                    if (state == _SyncState.syncing)
                      SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}
