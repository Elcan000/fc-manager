import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/db.dart';
import '../../data/models.dart';
import '../../shared/tiles.dart';

class PlayerPaymentsScreen extends StatelessWidget {
  const PlayerPaymentsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return FaScaffold(
      title: 'Ödənişlərim',
      body: AnimatedBuilder(
        animation: db,
        builder: (_, __) {
          final list = db.paymentsOf(db.me.id);
          final unpaid = list.where((p) => p.status == PayStatus.overdue || (p.status == PayStatus.pending && p.method == null)).toList();
          final debt = unpaid.fold<int>(0, (a, p) => a + p.amount);
          return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
            FaCard(
              child: Row(children: [
                Avatar(db.me.full, size: 48),
                const SizedBox(width: 12),
                Expanded(child: Text(db.me.full, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800))),
              ]),
            ),
            FaCard(
              color: debt > 0 ? const Color(0xFFFFF1F1) : const Color(0xFFEAF7EF),
              child: Row(children: [
                Icon(debt > 0 ? Icons.warning_amber_rounded : Icons.verified_outlined, color: debt > 0 ? C.red : C.green, size: 30),
                const SizedBox(width: 12),
                Expanded(child: Text(debt > 0 ? 'Cari borc: ${gel(debt)}' : 'Borcunuz yoxdur', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800))),
              ]),
            ),
            Btn('Ödəniş et', icon: Icons.payments_outlined, onPressed: unpaid.isEmpty ? null : () => push(context, PayScreen(initial: unpaid.last))),
            const SectionTitle('Ödəniş tarixçəsi'),
            for (final p in list) PaymentTile(p, onTap: () => push(context, PaymentDetailScreen(p))),
          ]);
        },
      ),
    );
  }
}

class PaymentDetailScreen extends StatelessWidget {
  final Payment p;
  const PaymentDetailScreen(this.p, {super.key});
  @override
  Widget build(BuildContext context) {
    return FaScaffold(
      title: 'Ödəniş təfərrüatı',
      body: AnimatedBuilder(
        animation: db,
        builder: (_, __) => ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
          FaCard(
            child: Column(children: [
              Row(children: [
                Expanded(child: Text(gel(p.amount), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: C.navy))),
                payChip(p),
              ]),
              const Divider(height: 24),
              InfoRow('Dövr', periodLabel(p.period)),
              InfoRow('Son tarix', fmtDate(p.due)),
              InfoRow('Üsul', methodLabel(p.method)),
              if (p.method == PayMethod.cash) InfoRow('Qəbul edən', p.cashTo),
              InfoRow('Ödəniş tarixi', p.paidAt == null ? '' : fmtDate(p.paidAt!)),
            ]),
          ),
          const SectionTitle('Hadisələr'),
          for (final e in p.events)
            FaCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(children: [
                const Icon(Icons.circle, size: 10, color: C.red),
                const SizedBox(width: 12),
                Expanded(child: Text(e.label, style: const TextStyle(fontWeight: FontWeight.w600))),
                Text('${fmtDate(e.at)} ${fmtTime(e.at)}', style: const TextStyle(color: C.muted, fontSize: 12.5)),
              ]),
            ),
        ]),
      ),
    );
  }
}

class PayScreen extends StatefulWidget {
  final Payment initial;
  const PayScreen({super.key, required this.initial});
  @override
  State<PayScreen> createState() => _PayScreenState();
}

class _PayScreenState extends State<PayScreen> {
  late Payment sel = widget.initial;
  int method = 0;
  String? receipt;
  int? trainerId;

  @override
  Widget build(BuildContext context) {
    final unpaid = db.paymentsOf(db.me.id).where((p) => p.status == PayStatus.overdue || (p.status == PayStatus.pending && p.method == null)).toList();
    final trainer = db.staffOf(db.team(db.me.teamId).trainerId);
    return FaScaffold(
      title: 'Ödəniş et',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        FaCard(
          child: Row(children: [
            Avatar(db.me.full, size: 48),
            const SizedBox(width: 12),
            Text(db.me.full, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
          ]),
        ),
        FaDropdown<int>(
          'Ödənişin məqsədi',
          value: sel.id,
          icon: Icons.receipt_long_outlined,
          items: [for (final p in unpaid) DropdownMenuItem(value: p.id, child: Text('Aylıq ödəniş · ${periodLabel(p.period)} · ${gel(p.amount)}'))],
          onChanged: (v) => setState(() => sel = unpaid.firstWhere((p) => p.id == v)),
        ),
        const Text('Ödəniş üsulu', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: C.navy)),
        const SizedBox(height: 8),
        Seg(const ['Kartla', 'Bankda', 'Nağd'], method, (v) => setState(() => method = v)),
        const SizedBox(height: 16),
        if (method == 0)
          FaCard(
            child: Column(children: [
              const Icon(Icons.credit_card, size: 52, color: C.navy),
              const SizedBox(height: 8),
              const Text('Bankın ödəniş səhifəsinə keçin.', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              Btn('Kartla ${gel(sel.amount)} ödə', onPressed: () async {
                final ok = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => BankGatewayScreen(amount: sel.amount)));
                if (ok == true) {
                  db.payCard(sel);
                  if (context.mounted) {
                    Navigator.pop(context);
                    snack(context, 'Ödəniş uğurla tamamlandı');
                  }
                } else if (ok == false && context.mounted) {
                  snack(context, 'Ödəniş ləğv edildi');
                }
              }),
              const SizedBox(height: 8),
              const Text('Bank təsdiqindən sonra ödənilib kimi qeyd olunur.', textAlign: TextAlign.center, style: TextStyle(color: C.muted, fontSize: 13)),
            ]),
          ),
        if (method == 1)
          FaCard(
            child: Column(children: [
              InkWell(
                onTap: () async {
                  final f = await pickFileSheet(context);
                  if (f != null) setState(() => receipt = f);
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 22),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: C.navy, width: 1.2)),
                  child: Column(children: [
                    Icon(receipt == null ? Icons.cloud_upload_outlined : Icons.task_alt, size: 44, color: receipt == null ? C.navy : C.green),
                    const SizedBox(height: 6),
                    Text(receipt ?? 'Bank qəbzini yüklə', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    const Text('Şəkil və ya PDF', style: TextStyle(color: C.muted)),
                  ]),
                ),
              ),
              const SizedBox(height: 12),
              Btn('Qəbzi göndər', onPressed: receipt == null
                  ? null
                  : () {
                      db.reportBank(sel);
                      Navigator.pop(context);
                      snack(context, 'Qəbz göndərildi, akademiya yoxlayacaq');
                    }),
              const SizedBox(height: 8),
              const Text('Qəbzi akademiya yoxlayacaq.', style: TextStyle(color: C.muted, fontSize: 13)),
            ]),
          ),
        if (method == 2)
          FaCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              FaDropdown<int>('Kimə verdiniz?', value: trainerId ?? trainer.id, icon: Icons.person_outline, items: [DropdownMenuItem(value: trainer.id, child: Text('${trainer.full} · məşqçi'))], onChanged: (v) => setState(() => trainerId = v)),
              Btn('Nağd ödənişi bildir', onPressed: () {
                db.reportCash(sel, trainer.full);
                db.addNotif('PAYMENT_REMINDER', 'Nağd ödəniş bildirişi', '${db.me.full} ${periodLabel(sel.period)} üçün ${gel(sel.amount)} nağd ödədiyini bildirdi.');
                Navigator.pop(context);
                snack(context, 'Bildiriş göndərildi, məşqçi təsdiqləyəcək');
              }),
              const SizedBox(height: 8),
              const Center(child: Text('Pulu alan şəxs təsdiqləyəcək.', style: TextStyle(color: C.muted, fontSize: 13))),
            ]),
          ),
      ]),
    );
  }
}

class BankGatewayScreen extends StatefulWidget {
  final int amount;
  const BankGatewayScreen({super.key, required this.amount});
  @override
  State<BankGatewayScreen> createState() => _BankGatewayScreenState();
}

class _BankGatewayScreenState extends State<BankGatewayScreen> {
  bool busy = false;
  final card = TextEditingController(text: '4111 1111 1111 1111');
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Bank ödəniş səhifəsi'), leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context, false))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Icon(Icons.lock_outline, size: 40, color: C.navy),
        const SizedBox(height: 8),
        const Center(child: Text('Təhlükəsiz ödəniş', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20))),
        const SizedBox(height: 4),
        Center(child: Text(gel(widget.amount), style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: C.navy))),
        const SizedBox(height: 20),
        TextField(controller: card, decoration: const InputDecoration(labelText: 'Kart nömrəsi', prefixIcon: Icon(Icons.credit_card))),
        const SizedBox(height: 12),
        const Row(children: [
          Expanded(child: TextField(decoration: InputDecoration(labelText: 'MM/YY'))),
          SizedBox(width: 12),
          Expanded(child: TextField(obscureText: true, decoration: InputDecoration(labelText: 'CVV'))),
        ]),
        const SizedBox(height: 22),
        busy
            ? const Center(child: CircularProgressIndicator(color: C.red))
            : Btn('Ödə', onPressed: () async {
                setState(() => busy = true);
                await Future.delayed(const Duration(milliseconds: 1200));
                if (mounted) Navigator.pop(context, true);
              }),
      ]),
    );
  }
}
