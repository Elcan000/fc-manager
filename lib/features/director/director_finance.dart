import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/db.dart';
import '../../data/models.dart';
import '../../shared/tiles.dart';
import '../player/player_payments.dart';

class DirectorFinance extends StatefulWidget {
  const DirectorFinance({super.key});
  @override
  State<DirectorFinance> createState() => _DirectorFinanceState();
}

class _DirectorFinanceState extends State<DirectorFinance> {
  int filter = 0;
  int teamFilter = 0;

  @override
  Widget build(BuildContext context) {
    return FaScaffold(
      title: 'Maliyyə',
      actions: const [BellButton()],
      body: AnimatedBuilder(
        animation: db,
        builder: (_, __) => TabbedBody(
          tabs: const ['Ödənişlər', 'Nağd', 'Borclar', 'Planlar'],
          pages: [_payments(context), _cash(), _debts(), _plans(context)],
        ),
      ),
    );
  }

  Widget _payments(BuildContext context) {
    var l = db.payments.toList()..sort((a, b) => b.due.compareTo(a.due));
    if (teamFilter != 0) l = l.where((p) => p.teamId == teamFilter).toList();
    bool unpaid(Payment p) => p.status == PayStatus.overdue || (p.status == PayStatus.pending && p.method == null);
    if (filter == 1) l = l.where((p) => p.status == PayStatus.paid).toList();
    if (filter == 2) l = l.where((p) => p.status == PayStatus.pending && p.method != null).toList();
    if (filter == 3) l = l.where(unpaid).toList();
    return Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 8), child: Seg(const ['Hamısı', 'Ödənilib', 'Gözləyir', 'Borc'], filter, (v) => setState(() => filter = v))),
      SizedBox(
        height: 42,
        child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), children: [
          _chip('Bütün komandalar', 0),
          for (final t in db.teams) _chip(t.name, t.id),
        ]),
      ),
      Expanded(
        child: l.isEmpty
            ? const EmptyState('Ödəniş tapılmadı')
            : ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [for (final p in l.take(60)) PaymentTile(p, showPlayer: true, onTap: () => push(context, PaymentDetailScreen(p)))]),
      ),
    ]);
  }

  Widget _chip(String label, int id) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label, style: TextStyle(color: teamFilter == id ? Colors.white : C.text, fontWeight: FontWeight.w600)),
          selected: teamFilter == id,
          selectedColor: C.red,
          showCheckmark: false,
          onSelected: (_) => setState(() => teamFilter = id),
        ),
      );

  Widget _cash() {
    final cash = db.payments.where((p) => p.method == PayMethod.cash).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
      for (final s in db.trainersOnly) ...[
        () {
          final mine = cash.where((p) => p.cashTo == s.full).toList()..sort((a, b) => b.due.compareTo(a.due));
          final conf = mine.where((p) => p.cashConfirmed).fold<int>(0, (a, p) => a + p.amount);
          final wait = mine.where((p) => !p.cashConfirmed).fold<int>(0, (a, p) => a + p.amount);
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SectionTitle(s.full),
            Row(children: [
              Expanded(child: FaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Təsdiqlənmiş', style: TextStyle(color: C.muted, fontSize: 12.5)), Text(gel(conf), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: C.green))]))),
              const SizedBox(width: 10),
              Expanded(child: FaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Gözləyən', style: TextStyle(color: C.muted, fontSize: 12.5)), Text(gel(wait), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: C.amber))]))),
            ]),
            for (final p in mine.take(6)) PaymentTile(p, showPlayer: true),
          ]);
        }(),
      ],
    ]);
  }

  Widget _debts() {
    final map = <int, List<Payment>>{};
    for (final p in db.payments.where((p) => p.status == PayStatus.overdue)) {
      map.putIfAbsent(p.playerId, () => []).add(p);
    }
    final items = map.entries.toList()..sort((a, b) => b.value.fold<int>(0, (x, p) => x + p.amount).compareTo(a.value.fold<int>(0, (x, p) => x + p.amount)));
    if (items.isEmpty) return const EmptyState('Borc yoxdur', icon: Icons.verified_outlined);
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
      for (final e in items)
        FaCard(
          child: Row(children: [
            Avatar(db.player(e.key).full),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(db.player(e.key).full, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                Text(db.team(e.value.first.teamId).name, style: const TextStyle(color: C.muted, fontSize: 13)),
                Text(e.value.map((p) => periodLabel(p.period)).join(', '), style: const TextStyle(color: C.red, fontSize: 12.5)),
              ]),
            ),
            Text(gel(e.value.fold<int>(0, (a, p) => a + p.amount)), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: C.red)),
          ]),
        ),
    ]);
  }

  Widget _plans(BuildContext context) {
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
      Btn('Aylıq üzvlük haqqı təyin et', icon: Icons.add, onPressed: () => push(context, const PaymentPlanScreen())),
      const SizedBox(height: 12),
      for (final t in db.teams)
        FaCard(
          child: Row(children: [
            const Icon(Icons.shield_outlined, color: C.red),
            const SizedBox(width: 12),
            Expanded(child: Text(t.name, style: const TextStyle(fontWeight: FontWeight.w800))),
            Text('${gel(t.monthlyFee)} / ay', style: const TextStyle(fontWeight: FontWeight.w800, color: C.navy)),
          ]),
        ),
    ]);
  }
}

class PaymentPlanScreen extends StatefulWidget {
  const PaymentPlanScreen({super.key});
  @override
  State<PaymentPlanScreen> createState() => _PaymentPlanScreenState();
}

class _PaymentPlanScreenState extends State<PaymentPlanScreen> {
  final key = GlobalKey<FormState>();
  int? teamId;
  final amount = TextEditingController();
  final dueDay = TextEditingController(text: '5');
  DateTime from = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return FaScaffold(
      title: 'Aylıq üzvlük haqqı',
      body: Form(
        key: key,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          FaDropdown<int>('Komanda', value: teamId, icon: Icons.shield_outlined, items: [for (final t in db.teams) DropdownMenuItem(value: t.id, child: Text(t.name))], onChanged: (v) => setState(() {
                teamId = v;
                amount.text = '${db.team(v!).monthlyFee}';
              })),
          FaField('Məbləğ (₾)', controller: amount, keyboard: TextInputType.number, icon: Icons.payments_outlined),
          FaField('Ödəniş günü (1–28)', controller: dueDay, keyboard: TextInputType.number, icon: Icons.event_outlined, validator: (v) {
            final n = int.tryParse(v ?? '');
            return (n == null || n < 1 || n > 28) ? '1 ilə 28 arasında olmalıdır' : null;
          }),
          PickBox('Qüvvəyə minmə tarixi', fmtDate(from), Icons.calendar_today_outlined, () async {
            final d = await pickDate(context, from);
            if (d != null) setState(() => from = d);
          }),
          Btn('Təyin et', icon: Icons.check, onPressed: () {
            if (!key.currentState!.validate()) return;
            db.team(teamId!).monthlyFee = int.parse(amount.text);
            db.touch();
            Navigator.pop(context);
            snack(context, 'Aylıq haqq təyin edildi');
          }),
        ]),
      ),
    );
  }
}
