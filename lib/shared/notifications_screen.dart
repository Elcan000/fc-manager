import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../data/db.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return FaScaffold(
      title: 'Bildirişlərim',
      actions: [
        TextButton(onPressed: db.readAll, child: const Text('Hamısını oxu', style: TextStyle(color: Colors.white))),
      ],
      body: AnimatedBuilder(
        animation: db,
        builder: (_, __) {
          if (db.notifs.isEmpty) return const EmptyState('Bildiriş yoxdur', icon: Icons.notifications_none);
          return RefreshIndicator(
            onRefresh: () async => db.touch(),
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
              for (final n in db.notifs)
                FaCard(
                  onTap: () => db.readNotif(n),
                  color: n.read ? Colors.white : const Color(0xFFFFF4F4),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(n.type == 'PAYMENT_REMINDER' ? Icons.payments_outlined : Icons.emoji_events_outlined, color: C.red, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Text(n.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                          if (!n.read) const CircleAvatar(radius: 5, backgroundColor: C.red),
                        ]),
                        const SizedBox(height: 4),
                        Text(n.body, style: const TextStyle(color: C.text)),
                        const SizedBox(height: 6),
                        Text('${fmtDate(n.at)} · ${fmtTime(n.at)}', style: const TextStyle(color: C.muted, fontSize: 12.5)),
                      ]),
                    ),
                  ]),
                ),
            ]),
          );
        },
      ),
    );
  }
}
