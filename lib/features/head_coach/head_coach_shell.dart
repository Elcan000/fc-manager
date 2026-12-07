import 'package:flutter/material.dart';
import '../../core/widgets.dart';
import '../../shared/account_screen.dart';
import '../../shared/equipment_screen.dart';
import '../../shared/matches_tab.dart';
import '../../shared/notifications_screen.dart';
import '../../shared/players_tab.dart';

class HeadCoachShell extends StatelessWidget {
  const HeadCoachShell({super.key});
  @override
  Widget build(BuildContext context) {
    return const RoleShell([
      TabItem('Yarışlar', Icons.emoji_events_outlined, MatchesTab()),
      TabItem('Futbolçular', Icons.groups_outlined, PlayersTab()),
      TabItem('Avadanlıq', Icons.checkroom_outlined, EquipmentScreen()),
      TabItem('Bildirişlər', Icons.notifications_none, NotificationsScreen()),
      TabItem('Profil', Icons.person_outline, AccountScreen()),
    ]);
  }
}
