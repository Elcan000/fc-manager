import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../data/db.dart';
import '../data/models.dart';
import 'lineup_screen.dart';
import 'tiles.dart';

class MatchDetailScreen extends StatelessWidget {
  final int id;
  const MatchDetailScreen(this.id, {super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: db,
      builder: (_, __) {
        if (!db.matches.any((m) => m.id == id)) {
          return const FaScaffold(title: 'Yarış', body: EmptyState('Yarış silinib'));
        }
        final m = db.match(id);
        final r = db.role;
        final approver = r == Role.headCoach || r == Role.director;
        final transfers = db.transfersOf(id);
        return FaScaffold(
          title: 'vs ${m.opponent}',
          subtitle: db.team(m.teamId).name,
          body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 28), children: [
            FaCard(
              child: Column(children: [
                Row(children: [const Expanded(child: Text('Status', style: TextStyle(color: C.muted))), matchChip(m.status)]),
                const Divider(),
                InfoRow('Tarix', fmtDateLong(m.startsAt)),
                InfoRow('Saat', fmtTime(m.startsAt)),
                InfoRow('Məkan', m.venue),
                InfoRow('Rəqib', m.opponent),
                InfoRow('Forma', m.kit),
                InfoRow('Əlavə edən', m.createdBy),
              ]),
            ),
            if (m.status == MatchStatus.rejected)
              FaCard(
                color: const Color(0xFFFFF1F1),
                child: Row(children: [
                  const Icon(Icons.error_outline, color: C.red),
                  const SizedBox(width: 10),
                  Expanded(child: Text('Rədd səbəbi: ${m.rejectedReason}')),
                ]),
              ),
            if (approver && m.status == MatchStatus.pendingApproval) ...[
              const SizedBox(height: 6),
              Row(children: [
                Expanded(child: Btn('Təsdiqlə', icon: Icons.check, onPressed: () {
                  db.approveMatch(m);
                  snack(context, 'Maç saatı təsdiqləndi');
                })),
                const SizedBox(width: 10),
                Expanded(child: Btn('Rədd et', outlined: true, danger: true, icon: Icons.close, onPressed: () async {
                  final reason = await askText(context, 'Rədd səbəbi', 'Səbəbi yazın');
                  if (reason != null) db.rejectMatch(m, reason);
                })),
              ]),
            ],
            SectionTitle('Qonaq futbolçular', trailing: m.status == MatchStatus.approved || r != Role.player ? TextButton.icon(onPressed: () => _addGuest(context, m), icon: const Icon(Icons.person_add_alt, size: 18), label: const Text('Əlavə et')) : null),
            if (transfers.isEmpty) const FaCard(child: Text('Müvəqqəti keçid yoxdur', style: TextStyle(color: C.muted))),
            for (final t in transfers)
              PlayerTile(
                db.player(t.playerId),
                subtitle: '${db.team(t.fromTeam).name} → bu oyun',
                trailing: IconButton(
                  icon: const Icon(Icons.link_off, color: C.red),
                  tooltip: 'Keçidi bitir',
                  onPressed: () async {
                    if (await confirmDialog(context, 'Keçidi bitir?', 'Futbolçu oyun heyətindən çıxarılsın?')) db.endTransfer(t);
                  },
                ),
              ),
            const SizedBox(height: 14),
            if (r == Role.trainer && m.status == MatchStatus.approved) Btn('Meydanda düzülüş', icon: Icons.sports_soccer, onPressed: () => push(context, LineupScreen(teamId: m.teamId))),
            if (r != Role.player) ...[
              const SizedBox(height: 10),
              Row(children: [
                if (r == Role.trainer || r == Role.director) Expanded(child: Btn('Redaktə et', outlined: true, icon: Icons.edit_outlined, onPressed: () => push(context, MatchFormScreen(match: m)))),
                if (r == Role.trainer || r == Role.director) const SizedBox(width: 10),
                Expanded(child: Btn('Sil', outlined: true, danger: true, icon: Icons.delete_outline, onPressed: () async {
                  if (await confirmDialog(context, 'Yarışı sil?', 'Bu əməliyyat geri qaytarılmır.', ok: 'Sil')) {
                    db.deleteMatch(m);
                    if (context.mounted) Navigator.pop(context);
                  }
                })),
              ]),
            ],
          ]),
        );
      },
    );
  }

  Future<void> _addGuest(BuildContext context, MatchItem m) async {
    final others = db.players.where((p) => p.active && p.teamId != m.teamId && !db.transfersOf(m.id).any((t) => t.playerId == p.id)).toList();
    final picked = await showModalBottomSheet<Player>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (c) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (_, sc) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Başqa komandadan futbolçu seçin', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Expanded(
              child: ListView(controller: sc, children: [
                for (final p in others) PlayerTile(p, onTap: () => Navigator.pop(c, p)),
              ]),
            ),
          ]),
        ),
      ),
    );
    if (picked == null || !context.mounted) return;
    final clash = db.trainings.where((t) => t.teamId == picked.teamId && t.day == m.startsAt.weekday).toList();
    if (clash.isNotEmpty) {
      final ok = await confirmDialog(context, 'Xəbərdarlıq', '${picked.full} həmin gün məşqi var (${fmtTod(clash.first.start)}). Yenə də əlavə edilsin?', ok: 'Əlavə et');
      if (!ok) return;
    }
    db.addTransfer(m, picked);
    db.addNotif('MATCH_REMINDER', 'Qonaq futbolçu', '${picked.full} ${m.opponent} oyununa qonaq kimi əlavə edildi.');
    if (context.mounted) snack(context, 'Futbolçu əlavə edildi, öz məşqçisinə bildiriş getdi');
  }
}

class MatchFormScreen extends StatefulWidget {
  final MatchItem? match;
  final int? teamId;
  const MatchFormScreen({super.key, this.match, this.teamId});
  @override
  State<MatchFormScreen> createState() => _MatchFormScreenState();
}

class _MatchFormScreenState extends State<MatchFormScreen> {
  final key = GlobalKey<FormState>();
  final opponent = TextEditingController();
  final venue = TextEditingController();
  int? teamId;
  late DateTime date;
  late TimeOfDay time;
  int kit = 0;
  static const kits = ['Ev', 'Səfər', 'Alternativ'];
  static const kitColors = [C.red, C.navy, Color(0xFF1EB6C8)];

  @override
  void initState() {
    super.initState();
    final m = widget.match;
    teamId = m?.teamId ?? widget.teamId ?? db.trainerTeam;
    date = m?.startsAt ?? DateTime.now().add(const Duration(days: 7));
    time = m == null ? const TimeOfDay(hour: 11, minute: 0) : TimeOfDay(hour: m.startsAt.hour, minute: m.startsAt.minute);
    if (m != null) {
      opponent.text = m.opponent;
      venue.text = m.venue;
      kit = kits.indexOf(m.kit) < 0 ? 0 : kits.indexOf(m.kit);
    } else {
      venue.text = 'Qardabani stadionu';
    }
  }

  @override
  Widget build(BuildContext context) {
    final trainer = db.role == Role.trainer;
    return FaScaffold(
      title: widget.match == null ? 'Yarış planı' : 'Yarışı redaktə et',
      body: Form(
        key: key,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          FaDropdown<int>(
            'Komanda',
            value: teamId,
            icon: Icons.groups_outlined,
            items: [for (final t in (trainer ? db.trainerTeams : db.teams)) DropdownMenuItem(value: t.id, child: Text(t.name))],
            onChanged: (v) => setState(() => teamId = v),
          ),
          FaField('Rəqib', controller: opponent, icon: Icons.shield_outlined),
          FaField('Məkan', controller: venue, icon: Icons.place_outlined),
          Row(children: [
            Expanded(child: PickBox('Tarix', fmtDateLong(date), Icons.calendar_today_outlined, () async {
              final d = await pickDate(context, date, first: DateTime.now().subtract(const Duration(days: 1)));
              if (d != null) setState(() => date = d);
            })),
            const SizedBox(width: 10),
            Expanded(child: PickBox('Saat', fmtTod(time), Icons.schedule, () async {
              final t = await pickTime(context, time);
              if (t != null) setState(() => time = t);
            })),
          ]),
          const Text('Yarış formasını seç', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: C.navy)),
          const SizedBox(height: 10),
          Row(children: [
            for (var i = 0; i < 3; i++)
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => kit = i),
                  child: Container(
                    margin: EdgeInsets.only(right: i < 2 ? 8 : 0),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: kit == i ? C.red : C.border, width: kit == i ? 2 : 1)),
                    child: Column(children: [
                      Icon(Icons.checkroom, size: 44, color: kitColors[i]),
                      const SizedBox(height: 6),
                      Text(kits[i], style: const TextStyle(fontWeight: FontWeight.w700)),
                    ]),
                  ),
                ),
              ),
          ]),
          const SizedBox(height: 20),
          Btn(trainer ? 'Təsdiqə göndər' : 'Yadda saxla', icon: Icons.groups_outlined, onPressed: _save),
        ]),
      ),
    );
  }

  void _save() {
    if (!key.currentState!.validate()) return;
    final dt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    final m = widget.match;
    if (m == null) {
      db.saveMatch(
        MatchItem(
          id: db.nid(),
          teamId: teamId!,
          startsAt: dt,
          venue: venue.text.trim(),
          opponent: opponent.text.trim(),
          kit: kits[kit],
          createdBy: db.userName,
          status: db.role == Role.trainer ? MatchStatus.pendingApproval : MatchStatus.approved,
        ),
        isNew: true,
      );
    } else {
      m
        ..teamId = teamId!
        ..startsAt = dt
        ..venue = venue.text.trim()
        ..opponent = opponent.text.trim()
        ..kit = kits[kit];
      db.saveMatch(m);
    }
    Navigator.pop(context);
    snack(context, db.role == Role.trainer ? 'Yarış təsdiq üçün göndərildi' : 'Yarış yadda saxlandı');
  }
}
