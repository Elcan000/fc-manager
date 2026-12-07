import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/db.dart';
import '../../data/models.dart';
import '../../shared/equipment_screen.dart';
import '../../shared/lineup_screen.dart';
import '../../shared/player_detail_screen.dart';
import '../../shared/tiles.dart';
import 'trainer_cash.dart';

class TrainerSquad extends StatelessWidget {
  const TrainerSquad({super.key});
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: db,
      builder: (_, __) {
        final team = db.team(db.trainerTeam);
        final players = db.teamPlayers(team.id);
        return FaScaffold(
          title: team.name,
          subtitle: monthYear(db.now),
          actions: const [BellButton()],
          body: TabbedBody(
            tabs: const ['Heyət', 'Ödənişlər', 'Məlumat'],
            pages: [
              Column(children: [
                Expanded(
                  child: players.isEmpty
                      ? const EmptyState('Komandada futbolçu yoxdur')
                      : ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 8), children: [
                          for (var i = 0; i < players.length; i++)
                            PlayerTile(players[i], subtitle: '№ ${i + 1}', onTap: () => push(context, PlayerDetailScreen(players[i].id))),
                        ]),
                ),
                Padding(padding: const EdgeInsets.all(16), child: Btn('Meydanda düzülüş', icon: Icons.sports_soccer, onPressed: () => push(context, LineupScreen(teamId: team.id)))),
              ]),
              ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
                FaCard(
                  padding: EdgeInsets.zero,
                  child: Column(children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(color: Color(0xFFE9EEF6), borderRadius: BorderRadius.vertical(top: Radius.circular(14))),
                      child: const Row(children: [
                        Expanded(flex: 4, child: Text('Futbolçu', style: TextStyle(fontWeight: FontWeight.w700, color: C.muted))),
                        Expanded(flex: 4, child: Text('Aylıq ödəniş', style: TextStyle(fontWeight: FontWeight.w700, color: C.muted))),
                        Expanded(flex: 2, child: Text('Status', style: TextStyle(fontWeight: FontWeight.w700, color: C.muted))),
                      ]),
                    ),
                    for (final p in players)
                      InkWell(
                        onTap: () {
                          final pay = db.currentPayment(p.id);
                          if (pay != null && pay.status == PayStatus.overdue) push(context, RecordCashScreen(payment: pay));
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(border: Border(top: BorderSide(color: C.border))),
                          child: Row(children: [
                            Expanded(flex: 4, child: Text(p.full, style: const TextStyle(fontWeight: FontWeight.w800))),
                            Expanded(flex: 4, child: Align(alignment: Alignment.centerLeft, child: db.currentPayment(p.id) == null ? const Text('—') : payChip(db.currentPayment(p.id)!))),
                            const Expanded(flex: 2, child: Text('Aktiv', style: TextStyle(fontWeight: FontWeight.w700))),
                          ]),
                        ),
                      ),
                  ]),
                ),
                const Padding(padding: EdgeInsets.only(top: 4), child: Text('Ödənilməyib statusunda olan futbolçuya toxunaraq nağd ödənişi qeyd edin.', style: TextStyle(color: C.muted, fontSize: 13))),
              ]),
              ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
                FaCard(
                  child: Column(children: [
                    InfoRow('Komanda', team.name),
                    InfoRow('Məşqçi', db.staffOf(team.trainerId).full),
                    InfoRow('Futbolçu sayı', '${players.length}'),
                    InfoRow('Aylıq haqq', gel(team.monthlyFee)),
                  ]),
                ),
                MenuTile(Icons.checkroom_outlined, 'Komandanın avadanlığı', () => push(context, EquipmentScreen(teamId: team.id))),
                MenuTile(Icons.savings_outlined, 'Nağd ödənişlər', () => push(context, const CashPaymentsScreen())),
              ]),
            ],
          ),
        );
      },
    );
  }
}
