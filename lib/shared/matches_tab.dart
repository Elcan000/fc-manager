import 'package:flutter/material.dart';
import '../core/widgets.dart';
import '../data/db.dart';
import '../data/models.dart';
import 'match_screens.dart';
import 'tiles.dart';

class MatchesTab extends StatelessWidget {
  const MatchesTab({super.key});
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: db,
      builder: (_, __) {
        List<MatchItem> of(MatchStatus s) => db.matches.where((m) => m.status == s).toList()..sort((a, b) => a.startsAt.compareTo(b.startsAt));
        final pending = of(MatchStatus.pendingApproval);
        final approved = of(MatchStatus.approved);
        final rejected = of(MatchStatus.rejected);
        Widget list(List<MatchItem> l, String empty) => l.isEmpty
            ? EmptyState(empty, icon: Icons.emoji_events_outlined)
            : ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 90), children: [for (final m in l) MatchCard(m, showTeam: true, showStatus: false, onTap: () => push(context, MatchDetailScreen(m.id)))]);
        return FaScaffold(
          title: 'Yarışlar',
          actions: const [BellButton()],
          fab: FloatingActionButton.extended(onPressed: () => push(context, const MatchFormScreen()), icon: const Icon(Icons.add), label: const Text('Yarış əlavə et')),
          body: TabbedBody(
            tabs: ['Gözləyən (${pending.length})', 'Təsdiqlənmiş', 'Rədd edilmiş'],
            pages: [list(pending, 'Təsdiq gözləyən yarış yoxdur'), list(approved, 'Təsdiqlənmiş yarış yoxdur'), list(rejected, 'Rədd edilmiş yarış yoxdur')],
          ),
        );
      },
    );
  }
}
