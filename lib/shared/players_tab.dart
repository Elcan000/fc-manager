import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../data/db.dart';
import '../data/models.dart';
import 'player_detail_screen.dart';
import 'tiles.dart';

class PlayersTab extends StatefulWidget {
  const PlayersTab({super.key});
  @override
  State<PlayersTab> createState() => _PlayersTabState();
}

class _PlayersTabState extends State<PlayersTab> {
  String q = '';
  int teamFilter = 0;

  @override
  Widget build(BuildContext context) {
    return FaScaffold(
      title: 'Futbolçular',
      actions: const [BellButton()],
      body: AnimatedBuilder(
        animation: db,
        builder: (_, __) {
          var list = db.players.where((p) => p.full.toLowerCase().contains(q.toLowerCase())).toList();
          if (teamFilter != 0) list = list.where((p) => p.teamId == teamFilter).toList();
          final pending = db.players.where((p) => p.passivePending).toList();
          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(onChanged: (v) => setState(() => q = v), decoration: const InputDecoration(hintText: 'Futbolçu axtar', prefixIcon: Icon(Icons.search))),
            ),
            SizedBox(
              height: 42,
              child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), children: [
                _chip('Hamısı', 0),
                for (final t in db.teams) _chip(t.name, t.id),
              ]),
            ),
            Expanded(
              child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
                if (db.role == Role.director && pending.isNotEmpty) ...[
                  SectionTitle('Təsdiq sorğuları (${pending.length})'),
                  for (final p in pending) PassiveApprovalCard(p),
                  const SectionTitle('Bütün futbolçular'),
                ],
                if (list.isEmpty) const Padding(padding: EdgeInsets.only(top: 40), child: EmptyState('Futbolçu tapılmadı')),
                for (final p in list) PlayerTile(p, onTap: () => push(context, PlayerDetailScreen(p.id))),
              ]),
            ),
          ]);
        },
      ),
    );
  }

  Widget _chip(String label, int id) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label, style: TextStyle(color: teamFilter == id ? Colors.white : C.text, fontWeight: FontWeight.w600)),
        selected: teamFilter == id,
        selectedColor: C.red,
        showCheckmark: false,
        onSelected: (_) => setState(() => teamFilter = id),
      ),
    );
  }
}
