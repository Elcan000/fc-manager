import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/db.dart';
import '../../data/models.dart';
import '../../shared/account_screen.dart';
import '../../shared/tiles.dart';
import 'player_payments.dart';

class PlayerShell extends StatelessWidget {
  const PlayerShell({super.key});
  @override
  Widget build(BuildContext context) {
    return const RoleShell([
      TabItem('Əsas', Icons.home_outlined, PlayerHome()),
      TabItem('Taqvim', Icons.calendar_month_outlined, PlayerCalendar()),
      TabItem('Profil', Icons.person_outline, AccountScreen()),
    ]);
  }
}

class PlayerHome extends StatelessWidget {
  const PlayerHome({super.key});
  @override
  Widget build(BuildContext context) {
    return FaScaffold(
      title: 'Şəxsi kabinetim',
      actions: const [BellButton()],
      body: AnimatedBuilder(
        animation: db,
        builder: (_, __) {
          final p = db.me;
          final team = db.team(p.teamId);
          final debt = db.paymentsOf(p.id).where((x) => x.status == PayStatus.overdue).length;
          final age = '${p.birthday.year}';
          return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
            FaCard(
              child: Row(children: [
                Avatar(p.full, size: 88),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.full, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: C.navy)),
                    const SizedBox(height: 8),
                    _pill('Doğum ili', age),
                    const SizedBox(height: 4),
                    _pill('Komanda', team.name),
                  ]),
                ),
              ]),
            ),
            FaCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Column(children: [
                Row(children: [Expanded(child: _cell('Ad', p.first)), Expanded(child: _cell('Soyad', p.last))]),
                const Divider(height: 1),
                Row(children: [Expanded(child: _cell('Atasının adı', p.father)), Expanded(child: _cell('Doğum tarixi', fmtDate(p.birthday)))]),
                const Divider(height: 1),
                Row(children: [Expanded(child: _cell('Boy', '${p.height.toStringAsFixed(0)} sm')), Expanded(child: _cell('Çəki', '${p.weight.toStringAsFixed(0)} kq'))]),
              ]),
            ),
            const SizedBox(height: 4),
            MenuTile(Icons.checkroom_outlined, 'İdman geyimlərim', () => push(context, const PlayerEquipmentScreen())),
            MenuTile(Icons.description_outlined, 'Sənədlərim', () => push(context, const PlayerDocumentsScreen())),
            MenuTile(Icons.credit_card_outlined, 'Ödənişlərim', () => push(context, const PlayerPaymentsScreen()), badge: debt > 0 ? 'Borc: $debt' : null),
          ]);
        },
      ),
    );
  }

  Widget _pill(String l, String v) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(8)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text('$l: ', style: const TextStyle(color: C.muted, fontSize: 12.5)),
          Flexible(child: Text(v, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
        ]),
      );

  Widget _cell(String l, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l, style: const TextStyle(color: C.muted, fontSize: 12.5)),
          const SizedBox(height: 2),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        ]),
      );
}

class PlayerCalendar extends StatefulWidget {
  const PlayerCalendar({super.key});
  @override
  State<PlayerCalendar> createState() => _PlayerCalendarState();
}

class _PlayerCalendarState extends State<PlayerCalendar> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    return FaScaffold(
      title: 'Taqvim',
      actions: const [BellButton()],
      body: AnimatedBuilder(
        animation: db,
        builder: (_, __) {
          final team = db.team(db.me.teamId);
          final trainings = db.trainingsOf(team.id);
          final matches = db.matches.where((m) => m.teamId == team.id && m.status == MatchStatus.approved).toList()..sort((a, b) => a.startsAt.compareTo(b.startsAt));
          final guest = db.transfers.where((t) => t.active && t.playerId == db.me.id).map((t) => db.match(t.matchId)).toList();
          final all = [...matches, ...guest]..sort((a, b) => a.startsAt.compareTo(b.startsAt));
          return Column(children: [
            TopSeg(child: Seg(const ['Məşqlər', 'Yarışlar'], tab, (v) => setState(() => tab = v), icons: const [Icons.sports, Icons.emoji_events_outlined])),
            Expanded(
              child: tab == 0
                  ? (trainings.isEmpty
                      ? const EmptyState('Məşq cədvəli hələ təyin edilməyib')
                      : ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
                          Text(team.name, style: const TextStyle(color: C.muted)),
                          const SizedBox(height: 8),
                          for (final t in trainings)
                            FaCard(
                              child: Row(children: [
                                const Icon(Icons.sports, color: C.red, size: 28),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(weekdays[t.day - 1], style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                                    Text(t.venue, style: const TextStyle(color: C.muted, fontSize: 13)),
                                  ]),
                                ),
                                Text('${fmtTod(t.start)} – ${fmtTod(t.end)}', style: const TextStyle(fontWeight: FontWeight.w800, color: C.navy)),
                              ]),
                            ),
                        ]))
                  : (all.isEmpty
                      ? const EmptyState('Planlaşdırılmış yarış yoxdur', icon: Icons.emoji_events_outlined)
                      : ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
                          for (final m in all)
                            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              if (m.teamId != team.id) const Padding(padding: EdgeInsets.only(left: 4, bottom: 4), child: Text('Qonaq futbolçu kimi', style: TextStyle(color: C.red, fontWeight: FontWeight.w700, fontSize: 12.5))),
                              MatchCard(m, showStatus: false),
                            ]),
                        ])),
            ),
          ]);
        },
      ),
    );
  }
}

class PlayerEquipmentScreen extends StatelessWidget {
  const PlayerEquipmentScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return FaScaffold(
      title: 'İdman geyimlərim',
      body: AnimatedBuilder(
        animation: db,
        builder: (_, __) {
          final list = db.equipment.where((e) => e.playerId == db.me.id).toList();
          if (list.isEmpty) return const EmptyState('Sizə avadanlıq verilməyib', icon: Icons.checkroom_outlined);
          return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [for (final e in list) EquipTile(e)]);
        },
      ),
    );
  }
}

class PlayerDocumentsScreen extends StatefulWidget {
  const PlayerDocumentsScreen({super.key});
  @override
  State<PlayerDocumentsScreen> createState() => _PlayerDocumentsScreenState();
}

class _PlayerDocumentsScreenState extends State<PlayerDocumentsScreen> {
  final docs = <String, String?>{'Doğum şəhadətnaməsi': 'dogum_sehadetname.pdf', 'Sağlamlıq kağızı': null};

  @override
  Widget build(BuildContext context) {
    return FaScaffold(
      title: 'Sənədlərim',
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
        for (final e in docs.entries)
          FaCard(
            child: Row(children: [
              Icon(e.value == null ? Icons.upload_file : Icons.task_alt, color: e.value == null ? C.muted : C.green, size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(e.key, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  Text(e.value ?? 'Yüklənməyib', style: const TextStyle(color: C.muted, fontSize: 13)),
                ]),
              ),
              TextButton(
                onPressed: () async {
                  final f = await pickFileSheet(context);
                  if (f != null) {
                    setState(() => docs[e.key] = f);
                    if (context.mounted) snack(context, 'Sənəd yeniləndi');
                  }
                },
                child: Text(e.value == null ? 'Yüklə' : 'Əvəz et', style: const TextStyle(color: C.red, fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
      ]),
    );
  }
}
