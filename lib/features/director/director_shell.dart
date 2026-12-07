import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/db.dart';
import '../../data/models.dart';
import '../../shared/account_screen.dart';
import '../../shared/equipment_screen.dart';
import '../../shared/matches_tab.dart';
import '../../shared/notifications_screen.dart';
import '../../shared/players_tab.dart';
import '../trainer/trainer_calendar.dart';
import 'director_finance.dart';
import 'director_teams.dart';

class DirectorShell extends StatelessWidget {
  const DirectorShell({super.key});
  @override
  Widget build(BuildContext context) {
    return const RoleShell([
      TabItem('Panel', Icons.dashboard_outlined, DirectorDashboard()),
      TabItem('Komandalar', Icons.shield_outlined, DirectorTeams()),
      TabItem('Futbolçular', Icons.groups_outlined, PlayersTab()),
      TabItem('Maliyyə', Icons.account_balance_wallet_outlined, DirectorFinance()),
      TabItem('Daha çox', Icons.more_horiz, DirectorMore()),
    ]);
  }
}

class DirectorDashboard extends StatefulWidget {
  const DirectorDashboard({super.key});
  @override
  State<DirectorDashboard> createState() => _DirectorDashboardState();
}

class _DirectorDashboardState extends State<DirectorDashboard> {
  int range = 0;

  bool _in(Payment p) {
    if (range == 2) return true;
    final d = DateTime(db.now.year, db.now.month - range, 1);
    return p.period == '${d.year}-${two(d.month)}';
  }

  @override
  Widget build(BuildContext context) {
    return FaScaffold(
      title: 'Hesabatlar',
      subtitle: 'Maliyyə və fəaliyyət icmalı',
      actions: const [BellButton()],
      body: AnimatedBuilder(
        animation: db,
        builder: (_, __) {
          final ps = db.payments.where(_in).toList();
          int sum(Iterable<Payment> l) => l.fold(0, (a, p) => a + p.amount);
          final collected = sum(ps.where((p) => p.status == PayStatus.paid));
          final outstanding = sum(ps.where((p) => p.status == PayStatus.overdue || (p.status == PayStatus.pending && p.method == null)));
          final card = sum(ps.where((p) => p.status == PayStatus.paid && p.method == PayMethod.card));
          final cash = sum(ps.where((p) => p.status == PayStatus.paid && p.method == PayMethod.cash));
          final recs = db.attendance.values.expand((m) => m.values).toList();
          final rate = recs.isEmpty ? '—' : '${(recs.where((a) => a == Att.present).length * 100 / recs.length).round()}%';
          final pendingMatches = db.matches.where((m) => m.status == MatchStatus.pendingApproval).length;
          final pendingPassive = db.players.where((p) => p.passivePending).length;
          return ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
            Seg(const ['Bu ay', 'Keçən ay', 'Hamısı'], range, (v) => setState(() => range = v)),
            const SizedBox(height: 12),
            Row(children: [Expanded(child: _kpi('Yığılan', gel(collected), C.green, Icons.trending_up)), const SizedBox(width: 10), Expanded(child: _kpi('Borc', gel(outstanding), C.red, Icons.trending_down))]),
            Row(children: [Expanded(child: _kpi('Kartla', gel(card), C.navy, Icons.credit_card)), const SizedBox(width: 10), Expanded(child: _kpi('Nağd', gel(cash), C.navy, Icons.payments_outlined))]),
            Row(children: [Expanded(child: _kpi('Aktiv futbolçu', '${db.players.where((p) => p.active).length}', C.navy, Icons.groups_outlined)), const SizedBox(width: 10), Expanded(child: _kpi('Davamiyyət', rate, C.navy, Icons.fact_check_outlined))]),
            if (pendingMatches + pendingPassive > 0)
              FaCard(
                color: const Color(0xFFFFF6DD),
                child: Row(children: [
                  const Icon(Icons.pending_actions, color: C.amber, size: 28),
                  const SizedBox(width: 12),
                  Expanded(child: Text('Təsdiq gözləyir: $pendingMatches yarış, $pendingPassive passiv sorğusu', style: const TextStyle(fontWeight: FontWeight.w700))),
                ]),
              ),
            const SectionTitle('Komanda üzrə gəlir'),
            for (final t in db.teams) _teamIncome(t, ps.where((p) => p.teamId == t.id).toList()),
          ]);
        },
      ),
    );
  }

  Widget _kpi(String l, String v, Color c, IconData i) => FaCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(i, color: c, size: 24),
          const SizedBox(height: 8),
          Text(v, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: c)),
          Text(l, style: const TextStyle(color: C.muted, fontSize: 13)),
        ]),
      );

  Widget _teamIncome(Team t, List<Payment> l) {
    final expected = l.fold<int>(0, (a, p) => a + p.amount);
    final got = l.where((p) => p.status == PayStatus.paid).fold<int>(0, (a, p) => a + p.amount);
    return FaCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 8),
        ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: expected == 0 ? 0 : got / expected, minHeight: 10, backgroundColor: C.border, color: C.green)),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: Text('Gözlənilən: ${gel(expected)}', style: const TextStyle(color: C.muted, fontSize: 13))),
          Text('Yığılan: ${gel(got)}', style: const TextStyle(fontWeight: FontWeight.w700, color: C.green, fontSize: 13)),
        ]),
        Text('Qalıq: ${gel(expected - got)}', style: const TextStyle(color: C.red, fontSize: 13, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

class DirectorMore extends StatelessWidget {
  const DirectorMore({super.key});
  @override
  Widget build(BuildContext context) {
    return FaScaffold(
      title: 'Daha çox',
      actions: const [BellButton()],
      body: AnimatedBuilder(
        animation: db,
        builder: (_, __) => ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
          MenuTile(Icons.schedule, 'Məşq cədvəli', () => push(context, const DirectorSchedule()), badge: db.conflicts.isEmpty ? null : '${db.conflicts.length} toqquşma'),
          MenuTile(Icons.emoji_events_outlined, 'Yarışlar', () => push(context, const MatchesTab())),
          MenuTile(Icons.checkroom_outlined, 'Avadanlıq', () => push(context, const EquipmentScreen())),
          MenuTile(Icons.notifications_none, 'Bildirişlər', () => push(context, const NotificationsScreen()), badge: db.unread > 0 ? '${db.unread}' : null),
          MenuTile(Icons.person_outline, 'Profil', () => push(context, const AccountScreen())),
        ]),
      ),
    );
  }
}

class DirectorSchedule extends StatelessWidget {
  const DirectorSchedule({super.key});
  @override
  Widget build(BuildContext context) {
    return FaScaffold(
      title: 'Məşq cədvəli',
      subtitle: 'Bütün komandalar',
      body: AnimatedBuilder(
        animation: db,
        builder: (_, __) {
          final conflicts = db.conflicts;
          return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
            if (conflicts.isEmpty) const FaCard(color: Color(0xFFEAF7EF), child: Row(children: [Icon(Icons.check_circle, color: C.green), SizedBox(width: 10), Text('Vaxt toqquşması yoxdur')])),
            for (final c in conflicts)
              FaCard(
                color: const Color(0xFFFFF1F1),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Row(children: [Icon(Icons.warning_amber_rounded, color: C.red), SizedBox(width: 8), Text('Vaxt toqquşması', style: TextStyle(fontWeight: FontWeight.w800, color: C.red))]),
                  const SizedBox(height: 6),
                  Text('${weekdays[c.a.day - 1]}: ${db.team(c.a.teamId).name} (${fmtTod(c.a.start)}–${fmtTod(c.a.end)}) və ${db.team(c.b.teamId).name} (${fmtTod(c.b.start)}–${fmtTod(c.b.end)})'),
                  Text(c.reason, style: const TextStyle(color: C.muted, fontSize: 13)),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(child: Btn('1-ci vaxtı dəyiş', compact: true, outlined: true, onPressed: () => push(context, TrainingFormScreen(teamId: c.a.teamId, training: c.a)))),
                    const SizedBox(width: 8),
                    Expanded(child: Btn('2-ci vaxtı dəyiş', compact: true, outlined: true, onPressed: () => push(context, TrainingFormScreen(teamId: c.b.teamId, training: c.b)))),
                  ]),
                ]),
              ),
            for (final t in db.teams) ...[
              SectionTitle(t.name, trailing: Text(db.staffOf(t.trainerId).full, style: const TextStyle(color: C.muted, fontSize: 13))),
              for (final tr in db.trainingsOf(t.id))
                FaCard(
                  onTap: () => push(context, TrainingFormScreen(teamId: t.id, training: tr)),
                  child: Row(children: [
                    SizedBox(width: 110, child: Text(weekdays[tr.day - 1], style: const TextStyle(fontWeight: FontWeight.w800))),
                    Expanded(child: Text('${fmtTod(tr.start)} – ${fmtTod(tr.end)} · ${tr.venue}', style: const TextStyle(color: C.muted, fontSize: 13))),
                    const Icon(Icons.edit_outlined, color: C.navy, size: 20),
                  ]),
                ),
            ],
          ]);
        },
      ),
    );
  }
}
