import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/db.dart';
import '../../data/models.dart';

class DirectorTeams extends StatelessWidget {
  const DirectorTeams({super.key});
  @override
  Widget build(BuildContext context) {
    return FaScaffold(
      title: 'İdarəetmə',
      actions: const [BellButton()],
      body: AnimatedBuilder(
        animation: db,
        builder: (_, __) => TabbedBody(
          tabs: const ['Komandalar', 'Trenerlər'],
          pages: [
            ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
              Btn('Komanda yarat', icon: Icons.add, onPressed: () => push(context, const TeamFormScreen())),
              const SizedBox(height: 12),
              for (final t in db.teams)
                FaCard(
                  onTap: () => push(context, TeamFormScreen(team: t)),
                  child: Row(children: [
                    const Icon(Icons.shield_outlined, color: C.red, size: 30),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(t.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                        Text('${db.staffOf(t.trainerId).full} · ${db.teamPlayers(t.id).length} futbolçu', style: const TextStyle(color: C.muted, fontSize: 13)),
                      ]),
                    ),
                    Text(gel(t.monthlyFee), style: const TextStyle(fontWeight: FontWeight.w800, color: C.navy)),
                  ]),
                ),
            ]),
            ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
              Btn('Məşqçi yarat', icon: Icons.person_add_alt, onPressed: () => push(context, const TrainerFormScreen())),
              const SizedBox(height: 12),
              for (final s in db.staff)
                FaCard(
                  child: Row(children: [
                    Avatar(s.full),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(s.full, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                        Text('+995 ${s.phone}', style: const TextStyle(color: C.muted, fontSize: 13)),
                        Text(s.email, style: const TextStyle(color: C.muted, fontSize: 13)),
                      ]),
                    ),
                    s.isHead
                        ? const StatusChip('Baş məşqçi', C.navy)
                        : TextButton(
                            onPressed: () async {
                              if (await confirmDialog(context, 'Baş məşqçi təyin et', '${s.full} baş məşqçi olsun?', ok: 'Təyin et')) db.setHead(s);
                            },
                            child: const Text('Baş məşqçi et', style: TextStyle(color: C.red, fontWeight: FontWeight.w700)),
                          ),
                  ]),
                ),
            ]),
          ],
        ),
      ),
    );
  }
}

class TeamFormScreen extends StatefulWidget {
  final Team? team;
  const TeamFormScreen({super.key, this.team});
  @override
  State<TeamFormScreen> createState() => _TeamFormScreenState();
}

class _TeamFormScreenState extends State<TeamFormScreen> {
  final key = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.team?.name);
  late final fee = TextEditingController(text: widget.team == null ? '' : '${widget.team!.monthlyFee}');
  late int? trainerId = widget.team?.trainerId;

  @override
  Widget build(BuildContext context) {
    return FaScaffold(
      title: widget.team == null ? 'Komanda yarat' : 'Komandanı dəyiş',
      body: Form(
        key: key,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          FaField('Komanda adı', controller: name, icon: Icons.shield_outlined),
          FaDropdown<int>('Məşqçi', value: trainerId, icon: Icons.person_outline, items: [for (final s in db.trainersOnly) DropdownMenuItem(value: s.id, child: Text(s.full))], onChanged: (v) => setState(() => trainerId = v)),
          FaField('Aylıq haqq (₾)', controller: fee, keyboard: TextInputType.number, icon: Icons.payments_outlined),
          Btn('Yadda saxla', icon: Icons.check, onPressed: () {
            if (!key.currentState!.validate()) return;
            final t = widget.team;
            if (t == null) {
              db.saveTeam(Team(id: db.nid(), name: name.text.trim(), trainerId: trainerId!, monthlyFee: int.parse(fee.text)), isNew: true);
            } else {
              t
                ..name = name.text.trim()
                ..trainerId = trainerId!
                ..monthlyFee = int.tryParse(fee.text) ?? t.monthlyFee;
              db.saveTeam(t);
            }
            Navigator.pop(context);
            snack(context, 'Komanda yadda saxlandı');
          }),
        ]),
      ),
    );
  }
}

class TrainerFormScreen extends StatefulWidget {
  const TrainerFormScreen({super.key});
  @override
  State<TrainerFormScreen> createState() => _TrainerFormScreenState();
}

class _TrainerFormScreenState extends State<TrainerFormScreen> {
  final key = GlobalKey<FormState>();
  final first = TextEditingController();
  final last = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final pass = TextEditingController();
  int? teamId;

  @override
  Widget build(BuildContext context) {
    return FaScaffold(
      title: 'Məşqçi yarat',
      body: Form(
        key: key,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          FaField('Ad', controller: first, icon: Icons.person_outline),
          FaField('Soyad', controller: last, icon: Icons.person_outline),
          FaField('Mobil nömrə', controller: phone, keyboard: TextInputType.phone, prefixText: '+995  ', icon: Icons.phone_outlined),
          FaField('E-poçt', controller: email, keyboard: TextInputType.emailAddress, icon: Icons.mail_outline, validator: (v) => (v == null || !v.contains('@')) ? 'Düzgün e-poçt daxil edin' : null),
          FaField('Müvəqqəti parol', controller: pass, obscure: true, icon: Icons.lock_outline, validator: (v) => (v == null || v.length < 6) ? 'Ən azı 6 simvol' : null),
          FaDropdown<int>('Komanda', value: teamId, icon: Icons.shield_outlined, items: [for (final t in db.teams) DropdownMenuItem(value: t.id, child: Text(t.name))], onChanged: (v) => setState(() => teamId = v)),
          Btn('Yarat', icon: Icons.check, onPressed: () {
            if (!key.currentState!.validate()) return;
            final s = Staff(id: db.nid(), first: first.text.trim(), last: last.text.trim(), phone: phone.text.trim(), email: email.text.trim());
            db.addStaff(s);
            db.team(teamId!).trainerId = s.id;
            db.touch();
            Navigator.pop(context);
            snack(context, 'Məşqçi yaradıldı');
          }),
        ]),
      ),
    );
  }
}
