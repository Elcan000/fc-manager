import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../data/db.dart';
import '../data/models.dart';
import 'tiles.dart';

class EquipmentScreen extends StatefulWidget {
  final int? teamId;
  const EquipmentScreen({super.key, this.teamId});
  @override
  State<EquipmentScreen> createState() => _EquipmentScreenState();
}

class _EquipmentScreenState extends State<EquipmentScreen> {
  int filter = 0;

  @override
  Widget build(BuildContext context) {
    final canIssue = db.role == Role.trainer && widget.teamId != null;
    return FaScaffold(
      title: 'Avadanlıq',
      subtitle: widget.teamId == null ? 'Bütün komandalar' : db.team(widget.teamId!).name,
      fab: canIssue ? FloatingActionButton.extended(onPressed: () => push(context, IssueEquipScreen(teamId: widget.teamId!)), icon: const Icon(Icons.add), label: const Text('Avadanlıq ver')) : null,
      body: AnimatedBuilder(
        animation: db,
        builder: (_, __) {
          var list = widget.teamId == null ? db.equipment.toList() : db.equipOfTeam(widget.teamId!);
          if (filter == 1) list = list.where((e) => !e.returned).toList();
          if (filter == 2) list = list.where((e) => e.returned).toList();
          return Column(children: [
            TopSeg(child: Seg(const ['Hamısı', 'Verilib', 'Qaytarılıb'], filter, (v) => setState(() => filter = v))),
            Expanded(
              child: list.isEmpty
                  ? const EmptyState('Qeyd tapılmadı')
                  : ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 90), children: [
                      for (final e in list)
                        EquipTile(
                          e,
                          showPlayer: true,
                          trailing: (db.role == Role.trainer && !e.returned)
                              ? IconButton(
                                  tooltip: 'Qaytarıldı',
                                  icon: const Icon(Icons.assignment_return_outlined, color: C.navy),
                                  onPressed: () async {
                                    if (await confirmDialog(context, 'Avadanlıq qaytarıldı?', '${e.item} qaytarılmış kimi qeyd olunsun?')) db.returnEquip(e);
                                  },
                                )
                              : null,
                        ),
                    ]),
            ),
          ]);
        },
      ),
    );
  }
}

class IssueEquipScreen extends StatefulWidget {
  final int teamId;
  final int? playerId;
  const IssueEquipScreen({super.key, required this.teamId, this.playerId});
  @override
  State<IssueEquipScreen> createState() => _IssueEquipScreenState();
}

class _IssueEquipScreenState extends State<IssueEquipScreen> {
  final key = GlobalKey<FormState>();
  int? playerId;
  String? item;
  final size = TextEditingController();
  final qty = TextEditingController(text: '1');
  final note = TextEditingController();
  DateTime date = DateTime.now();

  @override
  void initState() {
    super.initState();
    playerId = widget.playerId;
  }

  @override
  Widget build(BuildContext context) {
    final players = db.teamPlayers(widget.teamId);
    return FaScaffold(
      title: 'Avadanlıq ver',
      subtitle: db.team(widget.teamId).name,
      body: Form(
        key: key,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          FaDropdown<int>('Futbolçu', value: playerId, icon: Icons.person_outline, items: [for (final p in players) DropdownMenuItem(value: p.id, child: Text(p.full))], onChanged: (v) => setState(() => playerId = v)),
          FaDropdown<String>('Növü', value: item, icon: Icons.checkroom_outlined, items: [for (final i in const ['Oyun forması', 'Məşq forması', 'Məşq şortu', 'Qetr', 'Ayaqqabı', 'Top']) DropdownMenuItem(value: i, child: Text(i))], onChanged: (v) => setState(() => item = v)),
          Row(children: [
            Expanded(child: FaField('Ölçü', controller: size, icon: Icons.straighten)),
            const SizedBox(width: 12),
            Expanded(child: FaField('Say', controller: qty, keyboard: TextInputType.number, icon: Icons.numbers)),
          ]),
          PickBox('Verilmə tarixi', fmtDate(date), Icons.calendar_today_outlined, () async {
            final d = await pickDate(context, date);
            if (d != null) setState(() => date = d);
          }),
          FaField('Qeyd (istəyə bağlı)', controller: note, required: false, maxLines: 2),
          Btn('Yadda saxla', icon: Icons.check, onPressed: () {
            if (!key.currentState!.validate()) return;
            db.issueEquip(Equip(id: db.nid(), playerId: playerId!, item: item!, size: size.text.trim(), qty: int.tryParse(qty.text) ?? 1, issuedAt: date, issuedBy: db.trainer.full, note: note.text.trim()));
            Navigator.pop(context);
            snack(context, 'Avadanlıq qeyd edildi');
          }),
        ]),
      ),
    );
  }
}
