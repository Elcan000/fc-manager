import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/db.dart';
import '../../data/models.dart';
import '../../shared/account_screen.dart';
import '../../shared/equipment_screen.dart';
import '../../shared/notifications_screen.dart';
import 'trainer_calendar.dart';
import 'trainer_cash.dart';
import 'trainer_squad.dart';

class TrainerShell extends StatelessWidget {
  const TrainerShell({super.key});
  @override
  Widget build(BuildContext context) {
    return const RoleShell([
      TabItem('Əsas', Icons.home_outlined, TrainerHome()),
      TabItem('Taqvim', Icons.calendar_month_outlined, TrainerCalendar()),
      TabItem('Heyət', Icons.groups_outlined, TrainerSquad()),
      TabItem('Bildirişlər', Icons.notifications_none, NotificationsScreen()),
    ]);
  }
}

class TrainerHome extends StatelessWidget {
  const TrainerHome({super.key});
  @override
  Widget build(BuildContext context) {
    return FaScaffold(
      title: 'Məşqçi kabineti',
      actions: const [BellButton()],
      body: AnimatedBuilder(
        animation: db,
        builder: (_, __) {
          final ids = db.trainerTeams.map((t) => t.id).toSet();
          final pendingCash = db.cashPayments(confirmed: false, teamIds: ids).where((p) => p.status == PayStatus.pending).length;
          final pendingMatches = db.matches.where((m) => ids.contains(m.teamId) && m.status == MatchStatus.pendingApproval).length;
          return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
            FaCard(
              onTap: () => push(context, const AccountScreen()),
              child: Row(children: [
                const CircleAvatar(radius: 24, backgroundColor: Color(0xFFFDE8E8), child: Icon(Icons.person, color: C.red)),
                const SizedBox(width: 12),
                Expanded(child: Text(db.trainer.full, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800))),
                const Icon(Icons.chevron_right, color: C.muted),
              ]),
            ),
            Row(children: [
              Expanded(child: _stat('Gözləyən nağd', '$pendingCash', Icons.payments_outlined)),
              const SizedBox(width: 10),
              Expanded(child: _stat('Təsdiq gözləyən yarış', '$pendingMatches', Icons.emoji_events_outlined)),
            ]),
            const SectionTitle('Komandalarım'),
            for (final t in db.trainerTeams)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(color: t.id == db.trainerTeam ? C.red : C.field, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.id == db.trainerTeam ? C.red : C.border)),
                child: ListTile(
                  onTap: () {
                    db.trainerTeam = t.id;
                    db.touch();
                  },
                  leading: Icon(Icons.groups, color: t.id == db.trainerTeam ? Colors.white : C.red),
                  title: Text(t.name, style: TextStyle(fontWeight: FontWeight.w700, color: t.id == db.trainerTeam ? Colors.white : C.text)),
                  subtitle: Text('${db.teamPlayers(t.id).length} futbolçu', style: TextStyle(color: t.id == db.trainerTeam ? Colors.white70 : C.muted)),
                  trailing: t.id == db.trainerTeam ? const Icon(Icons.check, color: Colors.white) : const Icon(Icons.radio_button_unchecked, color: C.muted),
                ),
              ),
            const SizedBox(height: 6),
            MenuTile(Icons.bar_chart_rounded, 'Aylıq hesabım', () => push(context, const MonthlyAccountScreen())),
            MenuTile(Icons.savings_outlined, 'Nağd ödənişlər', () => push(context, const CashPaymentsScreen()), badge: pendingCash > 0 ? '$pendingCash' : null),
            MenuTile(Icons.checkroom_outlined, 'Avadanlıq', () => push(context, EquipmentScreen(teamId: db.trainerTeam))),
            MenuTile(Icons.person_outline, 'Profil', () => push(context, const AccountScreen())),
          ]);
        },
      ),
    );
  }

  Widget _stat(String l, String v, IconData i) => FaCard(
        child: Row(children: [
          Icon(i, color: C.red, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(v, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: C.navy)),
              Text(l, style: const TextStyle(color: C.muted, fontSize: 12)),
            ]),
          ),
        ]),
      );
}
