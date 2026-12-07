import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../data/db.dart';
import '../data/models.dart';
import 'equipment_screen.dart';
import 'tiles.dart';

class PlayerDetailScreen extends StatelessWidget {
  final int id;
  const PlayerDetailScreen(this.id, {super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: db,
      builder: (_, __) {
        final p = db.player(id);
        final r = db.role;
        final money = r == Role.director || r == Role.trainer;
        final eq = db.equipment.where((e) => e.playerId == id).toList();
        return FaScaffold(
          title: p.full,
          subtitle: db.team(p.teamId).name,
          body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 28), children: [
            FaCard(
              child: Row(children: [
                Avatar(p.full, size: 60),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.full, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text('Atasının adı: ${p.father}', style: const TextStyle(color: C.muted)),
                  ]),
                ),
                p.passivePending ? const StatusChip('Passiv sorğusu', C.amber) : (p.active ? const StatusChip('Aktiv', C.green) : const StatusChip('Passiv', C.muted)),
              ]),
            ),
            const SectionTitle('Əsas məlumat'),
            FaCard(
              child: Column(children: [
                InfoRow('Doğum tarixi', fmtDate(p.birthday)),
                InfoRow('Vətəndaşlıq', p.citizenship),
                InfoRow('Doğulduğu yer', p.birthPlace),
                InfoRow('Boy / Çəki', '${p.height.toStringAsFixed(0)} sm / ${p.weight.toStringAsFixed(0)} kq'),
                if (r == Role.director) InfoRow('Şəxsi nömrə', p.idNumber),
              ]),
            ),
            const SectionTitle('Əlaqə'),
            FaCard(
              child: Column(children: [
                InfoRow('Əsas nömrə', '+995 ${p.phone}'),
                InfoRow('Əlavə nömrə', p.phone2.isEmpty ? '' : '+995 ${p.phone2}'),
                InfoRow('E-poçt', p.email),
                InfoRow('Rayon/kənd', p.region),
                InfoRow('Ünvan', p.address),
              ]),
            ),
            if (money) ...[
              const SectionTitle('Ödənişlər'),
              for (final pay in db.paymentsOf(id).take(4)) PaymentTile(pay),
            ],
            SectionTitle('Avadanlıq', trailing: r == Role.trainer ? TextButton.icon(onPressed: () => push(context, IssueEquipScreen(teamId: p.teamId, playerId: p.id)), icon: const Icon(Icons.add, size: 18), label: const Text('Ver')) : null),
            if (eq.isEmpty) const FaCard(child: Text('Avadanlıq verilməyib', style: TextStyle(color: C.muted))),
            for (final e in eq) EquipTile(e),
            const SizedBox(height: 10),
            if (r == Role.trainer && p.active && !p.passivePending) Btn('Passiv et', icon: Icons.person_off_outlined, outlined: true, danger: true, onPressed: () => push(context, PassiveRequestScreen(p))),
            if (r == Role.director) ...[
              if (p.passivePending) PassiveApprovalCard(p),
              Btn('Komandanı dəyiş', icon: Icons.swap_horiz, outlined: true, onPressed: () => _changeTeam(context, p)),
            ],
          ]),
        );
      },
    );
  }

  Future<void> _changeTeam(BuildContext context, Player p) async {
    final t = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Yeni komanda seçin', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            for (final t in db.teams) RadioRow(t.name, t.id == p.teamId, () => Navigator.pop(c, t.id)),
          ]),
        ),
      ),
    );
    if (t != null && t != p.teamId) {
      db.assignTeam(p, t);
      if (context.mounted) snack(context, 'Komanda dəyişdirildi');
    }
  }
}

class PassiveRequestScreen extends StatefulWidget {
  final Player p;
  const PassiveRequestScreen(this.p, {super.key});
  @override
  State<PassiveRequestScreen> createState() => _PassiveRequestScreenState();
}

class _PassiveRequestScreenState extends State<PassiveRequestScreen> {
  final ctrl = TextEditingController();
  final key = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    return FaScaffold(
      title: 'Futbolçunun statusu',
      body: Form(
        key: key,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          FaCard(
            child: Row(children: [
              Avatar(p.full, size: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(db.team(p.teamId).name, style: const TextStyle(color: C.muted, fontSize: 13)),
                  Text(p.full, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  const StatusChip('Aktiv', C.green),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 10),
          const Text('Passiv et', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          FaField('Səbəb', controller: ctrl, maxLines: 3, hint: 'Məsələn: Məşqlərə gəlmir'),
          FaCard(
            color: const Color(0xFFEAF0FA),
            child: const Row(children: [
              Icon(Icons.info_outline, color: C.navy),
              SizedBox(width: 10),
              Expanded(child: Text('Direktor təsdiq edənədək futbolçu heyətdə qalır.')),
            ]),
          ),
          const SizedBox(height: 10),
          Btn('Təsdiqə göndər', onPressed: () {
            if (!key.currentState!.validate()) return;
            db.requestPassive(p, ctrl.text.trim());
            Navigator.pop(context);
            snack(context, 'Sorğu direktora göndərildi');
          }),
        ]),
      ),
    );
  }
}

class PassiveApprovalCard extends StatelessWidget {
  final Player p;
  const PassiveApprovalCard(this.p, {super.key});
  @override
  Widget build(BuildContext context) {
    final team = db.team(p.teamId);
    return FaCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Təsdiq sorğusu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: C.navy)),
        const SizedBox(height: 6),
        InfoRow('Futbolçu', p.full),
        InfoRow('Məşqçi', db.staffOf(team.trainerId).full),
        InfoRow('Heyət', team.name),
        const InfoRow('Əməliyyat', 'Passivə keçid'),
        InfoRow('Səbəb', p.passiveReason),
        const Padding(padding: EdgeInsets.symmetric(vertical: 6), child: StatusChip('Təsdiq gözləyir', C.amber)),
        const Text('Təsdiqdən sonra futbolçu bu heyətdən çıxarılacaq.', style: TextStyle(color: C.muted, fontSize: 13)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: Btn('Təsdiqlə', compact: true, onPressed: () {
            db.decidePassive(p, true);
            snack(context, 'Futbolçu passiv edildi');
          })),
          const SizedBox(width: 10),
          Expanded(child: Btn('Rədd et', compact: true, outlined: true, onPressed: () {
            db.decidePassive(p, false);
            snack(context, 'Sorğu rədd edildi');
          })),
        ]),
      ]),
    );
  }
}
