import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../data/db.dart';
import '../data/models.dart';

class PlayerTile extends StatelessWidget {
  final Player p;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  const PlayerTile(this.p, {super.key, this.subtitle, this.trailing, this.onTap});
  @override
  Widget build(BuildContext context) {
    return FaCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(children: [
        Avatar(p.full),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.full, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            Text(subtitle ?? db.team(p.teamId).name, style: const TextStyle(color: C.muted, fontSize: 13)),
          ]),
        ),
        if (!p.active) const StatusChip('Passiv', C.muted),
        if (p.passivePending) const StatusChip('Sorğu var', C.amber),
        if (trailing != null) trailing!,
        if (onTap != null && trailing == null) const Icon(Icons.chevron_right, color: C.muted),
      ]),
    );
  }
}

class MatchCard extends StatelessWidget {
  final MatchItem m;
  final VoidCallback? onTap;
  final bool showTeam;
  final bool showStatus;
  const MatchCard(this.m, {super.key, this.onTap, this.showTeam = false, this.showStatus = true});
  @override
  Widget build(BuildContext context) {
    return FaCard(
      onTap: onTap,
      child: Row(children: [
        Container(
          width: 54,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(color: C.navy, borderRadius: BorderRadius.circular(10)),
          child: Column(children: [
            Text('${m.startsAt.day}', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
            Text(months[m.startsAt.month - 1].substring(0, 3).toUpperCase(), style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ]),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('vs ${m.opponent}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 2),
            Text('${fmtTime(m.startsAt)} · ${m.venue}', style: const TextStyle(color: C.muted, fontSize: 13)),
            if (showTeam) Text(db.team(m.teamId).name, style: const TextStyle(color: C.navy, fontSize: 12.5, fontWeight: FontWeight.w600)),
          ]),
        ),
        if (showStatus) matchChip(m.status),
      ]),
    );
  }
}

class PaymentTile extends StatelessWidget {
  final Payment p;
  final bool showPlayer;
  final VoidCallback? onTap;
  const PaymentTile(this.p, {super.key, this.showPlayer = false, this.onTap});
  @override
  Widget build(BuildContext context) {
    return FaCard(
      onTap: onTap,
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(showPlayer ? db.player(p.playerId).full : 'Aylıq ödəniş', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            Text('${periodLabel(p.period)}${p.method != null ? ' · ${methodLabel(p.method)}' : ''}', style: const TextStyle(color: C.muted, fontSize: 13)),
          ]),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(gel(p.amount), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: C.navy)),
          const SizedBox(height: 4),
          payChip(p),
        ]),
      ]),
    );
  }
}

class EquipTile extends StatelessWidget {
  final Equip e;
  final bool showPlayer;
  final Widget? trailing;
  const EquipTile(this.e, {super.key, this.showPlayer = false, this.trailing});
  @override
  Widget build(BuildContext context) {
    return FaCard(
      child: Row(children: [
        const Icon(Icons.checkroom_outlined, color: C.navy, size: 28),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(e.item, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            if (showPlayer) Text(db.player(e.playerId).full, style: const TextStyle(color: C.navy, fontWeight: FontWeight.w600, fontSize: 13)),
            Text('Ölçü: ${e.size} · Say: ${e.qty} · ${fmtDate(e.issuedAt)}', style: const TextStyle(color: C.muted, fontSize: 13)),
          ]),
        ),
        e.returned ? const StatusChip('Qaytarılıb', C.muted) : const StatusChip('Verilib', C.green),
        if (trailing != null) trailing!,
      ]),
    );
  }
}
