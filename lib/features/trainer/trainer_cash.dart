import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/db.dart';
import '../../data/models.dart';

int _balance() => db.trainerSalary - db.cashReceivedThisMonth() + db.handedOver;

class MonthlyAccountScreen extends StatefulWidget {
  const MonthlyAccountScreen({super.key});
  @override
  State<MonthlyAccountScreen> createState() => _MonthlyAccountScreenState();
}

class _MonthlyAccountScreenState extends State<MonthlyAccountScreen> {
  int offset = 0;

  @override
  Widget build(BuildContext context) {
    final d = DateTime(db.now.year, db.now.month + offset, 1);
    return FaScaffold(
      title: 'Aylıq hesabım',
      subtitle: db.trainer.full,
      body: AnimatedBuilder(
        animation: db,
        builder: (_, __) {
          final cur = offset == 0;
          final salary = db.trainerSalary;
          final received = cur ? db.cashReceivedThisMonth() : 600;
          final handed = cur ? db.handedOver : 600;
          final bal = salary - received + handed;
          final owe = bal < 0 ? -bal : 0;
          return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
            FaCard(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(children: [
                IconButton(onPressed: () => setState(() => offset--), icon: const Icon(Icons.chevron_left)),
                Expanded(child: Center(child: Text(monthYear(d), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)))),
                IconButton(onPressed: offset >= 0 ? null : () => setState(() => offset++), icon: const Icon(Icons.chevron_right)),
              ]),
            ),
            FaCard(
              color: const Color(0xFFFFF0D0),
              child: Row(children: [
                const Icon(Icons.layers_outlined, color: C.amber, size: 30),
                const SizedBox(width: 12),
                const Expanded(child: Text('Akademiyaya ödəniləcək', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                Text(gel(owe), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Color(0xFF7A5200))),
              ]),
            ),
            FaCard(
              padding: EdgeInsets.zero,
              child: Column(children: [
                _row(Icons.account_balance_wallet_outlined, 'Aylıq maaş', '+${gel(salary)}', C.green),
                _row(Icons.payments_outlined, 'Alınan nağd ödənişlər', '−${gel(received)}', C.red),
                _row(Icons.arrow_forward, 'Akademiyaya təhvil verilib', '+${gel(handed)}', C.green),
                Container(
                  color: const Color(0xFFE9EEF6),
                  child: _row(Icons.balance, 'Yekun balans', '${bal < 0 ? '−' : '+'}${gel(bal.abs())}', bal < 0 ? C.red : C.green, bold: true),
                ),
              ]),
            ),
            const SizedBox(height: 6),
            Btn('Təhvil verdiyim pulu bildir', icon: Icons.send_outlined, outlined: true, danger: true, onPressed: cur
                ? () async {
                    final v = await askText(context, 'Təhvil verilən məbləğ', 'Məbləğ (₾)', type: TextInputType.number);
                    final n = int.tryParse(v ?? '');
                    if (n != null && n > 0) {
                      db.reportHandover(n);
                      if (context.mounted) snack(context, 'Təhvil məlumatı direktora göndərildi');
                    }
                  }
                : null),
          ]);
        },
      ),
    );
  }

  Widget _row(IconData i, String l, String v, Color c, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(children: [
          Icon(i, color: C.navy),
          const SizedBox(width: 12),
          Expanded(child: Text(l, style: TextStyle(fontSize: 15.5, fontWeight: bold ? FontWeight.w800 : FontWeight.w500))),
          Text(v, style: TextStyle(color: c, fontWeight: FontWeight.w800, fontSize: 17)),
        ]),
      );
}

class CashPaymentsScreen extends StatelessWidget {
  const CashPaymentsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: db,
      builder: (_, __) {
        final ids = db.trainerTeams.map((t) => t.id).toSet();
        final pending = db.cashPayments(confirmed: false, teamIds: ids).where((p) => p.status == PayStatus.pending).toList();
        final done = db.cashPayments(confirmed: true, teamIds: ids);
        return FaScaffold(
          title: 'Nağd ödənişlər',
          subtitle: db.trainer.full,
          fab: FloatingActionButton.extended(onPressed: () => push(context, const RecordCashScreen()), icon: const Icon(Icons.add), label: const Text('Nağd qeyd et')),
          body: TabbedBody(
            tabs: ['Gözləyən (${pending.length})', 'Təsdiqlənmiş'],
            pages: [
              pending.isEmpty
                  ? const EmptyState('Gözləyən nağd ödəniş yoxdur', icon: Icons.savings_outlined)
                  : ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 90), children: [for (final p in pending) _PendingCard(p)]),
              done.isEmpty
                  ? const EmptyState('Təsdiqlənmiş ödəniş yoxdur')
                  : ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 90), children: [
                      for (final p in done)
                        FaCard(
                          child: Row(children: [
                            const Icon(Icons.check_circle, color: C.green),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(db.player(p.playerId).full, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                                Text(periodLabel(p.period), style: const TextStyle(color: C.muted, fontSize: 13)),
                              ]),
                            ),
                            Text(gel(p.amount), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                          ]),
                        ),
                    ]),
            ],
          ),
        );
      },
    );
  }
}

class _PendingCard extends StatelessWidget {
  final Payment p;
  const _PendingCard(this.p);
  @override
  Widget build(BuildContext context) {
    final pl = db.player(p.playerId);
    final bal = _balance();
    return FaCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.sports_soccer, color: C.navy),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(pl.full, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
              Text(db.team(p.teamId).name, style: const TextStyle(color: C.muted, fontSize: 13)),
            ]),
          ),
        ]),
        const SizedBox(height: 10),
        Text('Aylıq ödəniş · ${periodLabel(p.period)}', style: const TextStyle(color: C.muted)),
        Row(children: [
          Expanded(child: Text(gel(p.amount), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800))),
          const StatusChip('Təsdiq gözləyir', C.amber),
        ]),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(10)),
          child: Column(children: [
            Row(children: [const Expanded(child: Text('Cari balans')), Text('${bal < 0 ? '−' : '+'}${gel(bal.abs())}', style: const TextStyle(color: C.red, fontWeight: FontWeight.w800))]),
            const SizedBox(height: 4),
            Row(children: [const Expanded(child: Text('Təsdiqdən sonra')), Text('${bal - p.amount < 0 ? '−' : '+'}${gel((bal - p.amount).abs())}', style: const TextStyle(color: C.red, fontWeight: FontWeight.w800))]),
          ]),
        ),
        const SizedBox(height: 10),
        Btn('Pulu aldım', icon: Icons.check_circle_outline, onPressed: () async {
          if (await confirmDialog(context, 'Pulu aldım?', '${gel(p.amount)} nağd ödənişi aldığınızı təsdiq edirsiniz?', ok: 'Təsdiqlə')) {
            db.confirmCash(p);
            if (context.mounted) snack(context, 'Ödəniş təsdiqləndi');
          }
        }),
        TextButton.icon(
          onPressed: () async {
            final r = await askText(context, 'Uyğunsuzluq bildir', 'Nə uyğun gəlmir?');
            if (r != null) {
              db.rejectCash(p, r);
              if (context.mounted) snack(context, 'Uyğunsuzluq bildirildi');
            }
          },
          icon: const Icon(Icons.warning_amber_rounded, color: C.red),
          label: const Text('Uyğunsuzluq bildir', style: TextStyle(color: C.red, fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }
}

class RecordCashScreen extends StatefulWidget {
  final Payment? payment;
  const RecordCashScreen({super.key, this.payment});
  @override
  State<RecordCashScreen> createState() => _RecordCashScreenState();
}

class _RecordCashScreenState extends State<RecordCashScreen> {
  final key = GlobalKey<FormState>();
  int? playerId;
  int? paymentId;
  final amount = TextEditingController();
  final note = TextEditingController();
  DateTime date = DateTime.now();

  @override
  void initState() {
    super.initState();
    final p = widget.payment;
    if (p != null) {
      playerId = p.playerId;
      paymentId = p.id;
      amount.text = '${p.amount}';
    }
  }

  List<Payment> get unpaid => playerId == null ? [] : db.paymentsOf(playerId!).where((p) => p.status == PayStatus.overdue).toList();

  @override
  Widget build(BuildContext context) {
    final players = <Player>[for (final t in db.trainerTeams) ...db.teamPlayers(t.id)];
    return FaScaffold(
      title: 'Nağd ödənişi qeyd et',
      body: Form(
        key: key,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          FaDropdown<int>('Futbolçu', value: playerId, icon: Icons.person_outline, items: [for (final p in players) DropdownMenuItem(value: p.id, child: Text(p.full))], onChanged: (v) => setState(() {
                playerId = v;
                paymentId = null;
              })),
          FaDropdown<int>('Ödəniş', value: paymentId, icon: Icons.receipt_long_outlined, hint: 'Dövrü seçin', items: [for (final p in unpaid) DropdownMenuItem(value: p.id, child: Text('${periodLabel(p.period)} · ${gel(p.amount)}'))], onChanged: (v) => setState(() {
                paymentId = v;
                amount.text = '${unpaid.firstWhere((p) => p.id == v).amount}';
              })),
          FaField('Məbləğ (₾)', controller: amount, keyboard: TextInputType.number, icon: Icons.payments_outlined),
          PickBox('Qəbul tarixi', fmtDate(date), Icons.calendar_today_outlined, () async {
            final d = await pickDate(context, date, last: DateTime.now());
            if (d != null) setState(() => date = d);
          }),
          FaField('Qeyd (istəyə bağlı)', controller: note, required: false, maxLines: 2),
          Btn('Qeyd et', icon: Icons.check, onPressed: () {
            if (!key.currentState!.validate()) return;
            final pay = db.payments.firstWhere((p) => p.id == paymentId);
            db.reportCash(pay, db.trainer.full, note: note.text.trim());
            Navigator.pop(context);
            snack(context, 'Nağd ödəniş qeyd edildi, təsdiq gözləyir');
          }),
        ]),
      ),
    );
  }
}
