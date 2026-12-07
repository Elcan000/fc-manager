import 'package:flutter/material.dart';
import '../data/db.dart';
import '../data/models.dart';
import '../shared/notifications_screen.dart';
import 'theme.dart';

const months = ['yanvar', 'fevral', 'mart', 'aprel', 'may', 'iyun', 'iyul', 'avqust', 'sentyabr', 'oktyabr', 'noyabr', 'dekabr'];
const weekdays = ['Bazar ertəsi', 'Çərşənbə axşamı', 'Çərşənbə', 'Cümə axşamı', 'Cümə', 'Şənbə', 'Bazar'];
const weekdaysShort = ['B.e.', 'Ç.a.', 'Çər.', 'C.a.', 'Cümə', 'Şən.', 'Baz.'];

String cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
String two(int n) => n.toString().padLeft(2, '0');
String fmtDate(DateTime d) => '${two(d.day)}.${two(d.month)}.${d.year}';
String fmtDateLong(DateTime d) => '${d.day} ${months[d.month - 1]} ${d.year}';
String fmtTime(DateTime d) => '${two(d.hour)}:${two(d.minute)}';
String fmtTod(TimeOfDay t) => '${two(t.hour)}:${two(t.minute)}';
String monthYear(DateTime d) => '${cap(months[d.month - 1])} ${d.year}';
String periodLabel(String p) {
  final a = p.split('-');
  return '${cap(months[int.parse(a[1]) - 1])} ${a[0]}';
}

String gel(int v) => '$v ₾';

void push(BuildContext c, Widget w) => Navigator.of(c).push(MaterialPageRoute(builder: (_) => w));
void pushReplaceAll(BuildContext c, Widget w) => Navigator.of(c).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => w), (r) => false);

void snack(BuildContext c, String msg) {
  ScaffoldMessenger.of(c)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating, backgroundColor: C.navy));
}

Future<bool> confirmDialog(BuildContext c, String title, String msg, {String ok = 'Bəli'}) async {
  final r = await showDialog<bool>(
    context: c,
    builder: (_) => AlertDialog(
      title: Text(title),
      content: Text(msg),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Xeyr')),
        TextButton(onPressed: () => Navigator.pop(c, true), child: Text(ok, style: const TextStyle(color: C.red, fontWeight: FontWeight.w700))),
      ],
    ),
  );
  return r ?? false;
}

Future<String?> askText(BuildContext c, String title, String hint, {String ok = 'Göndər', TextInputType type = TextInputType.text}) async {
  final ctrl = TextEditingController();
  final r = await showDialog<String>(
    context: c,
    builder: (_) => AlertDialog(
      title: Text(title),
      content: TextField(controller: ctrl, autofocus: true, keyboardType: type, maxLines: type == TextInputType.number ? 1 : 3, minLines: 1, decoration: InputDecoration(hintText: hint)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text('Ləğv et')),
        TextButton(
          onPressed: () {
            if (ctrl.text.trim().isEmpty) return;
            Navigator.pop(c, ctrl.text.trim());
          },
          child: Text(ok, style: const TextStyle(color: C.red, fontWeight: FontWeight.w700)),
        ),
      ],
    ),
  );
  return r;
}

Future<String?> pickFileSheet(BuildContext c) {
  return showModalBottomSheet<String>(
    context: c,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const SizedBox(height: 8),
        ListTile(leading: const Icon(Icons.photo_camera_outlined), title: const Text('Kamera ilə çək'), onTap: () => Navigator.pop(c, 'foto_${DateTime.now().millisecondsSinceEpoch % 10000}.jpg')),
        ListTile(leading: const Icon(Icons.photo_library_outlined), title: const Text('Qalereyadan seç'), onTap: () => Navigator.pop(c, 'sekil_${DateTime.now().millisecondsSinceEpoch % 10000}.jpg')),
        ListTile(leading: const Icon(Icons.picture_as_pdf_outlined), title: const Text('PDF faylı seç'), onTap: () => Navigator.pop(c, 'sened_${DateTime.now().millisecondsSinceEpoch % 10000}.pdf')),
        const SizedBox(height: 8),
      ]),
    ),
  );
}

Future<DateTime?> pickDate(BuildContext c, DateTime initial, {DateTime? first, DateTime? last}) {
  return showDatePicker(context: c, initialDate: initial, firstDate: first ?? DateTime(2000), lastDate: last ?? DateTime(2100));
}

Future<TimeOfDay?> pickTime(BuildContext c, TimeOfDay initial) => showTimePicker(context: c, initialTime: initial);

// class FaLogo extends StatelessWidget {
//   final double size;
//   const FaLogo({super.key, this.size = 40});
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       width: size,
//       height: size,
//       child: Stack(alignment: Alignment.center, children: [
//         Icon(Icons.shield, size: size, color: Colors.white),
//         Icon(Icons.shield, size: size * 0.86, color: C.red),
//         Icon(Icons.pets, size: size * 0.4, color: Colors.white),
//       ]),
//     );
//   }
// }
class FaLogo extends StatelessWidget {
  final double size;

  const FaLogo({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}

PreferredSizeWidget faAppBar(BuildContext context, {List<Widget> actions = const []}) {
  return AppBar(
    toolbarHeight: 64,
    titleSpacing: 0,
    title: Row(children: [
      const FaLogo(size: 38),
      const SizedBox(width: 10),
      Container(width: 1, height: 26, color: Colors.white30),
      const SizedBox(width: 12),
      const Text('F.A. Manager', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 19)),
    ]),
    actions: [...actions, const SizedBox(width: 4)],
  );
}

class BellButton extends StatelessWidget {
  const BellButton({super.key});
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: db,
      builder: (_, __) => IconButton(
        onPressed: () => push(context, const NotificationsScreen()),
        icon: Badge(
          isLabelVisible: db.unread > 0,
          label: Text('${db.unread}'),
          backgroundColor: C.red,
          child: const Icon(Icons.notifications_none_rounded, color: Colors.white),
        ),
      ),
    );
  }
}

class FaScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget body;
  final List<Widget> actions;
  final Widget? fab;
  final Widget? bottom;
  const FaScaffold({super.key, required this.title, required this.body, this.subtitle, this.actions = const [], this.fab, this.bottom});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.bg,
      appBar: faAppBar(context, actions: actions),
      floatingActionButton: fab,
      bottomNavigationBar: bottom,
      body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: C.navy)),
            if (subtitle != null) Padding(padding: const EdgeInsets.only(top: 2), child: Text(subtitle!, style: const TextStyle(color: C.muted, fontSize: 14))),
          ]),
        ),
        Expanded(child: body),
      ]),
    );
  }
}

class Btn extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool outlined;
  final bool danger;
  final bool compact;
  const Btn(this.label, {super.key, this.onPressed, this.icon, this.outlined = false, this.danger = false, this.compact = false});
  @override
  Widget build(BuildContext context) {
    final h = compact ? 44.0 : 52.0;
    final child = Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
      if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
      Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
    ]);
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
    return SizedBox(
      width: double.infinity,
      height: h,
      child: outlined
          ? OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(foregroundColor: danger ? C.red : C.navy, side: BorderSide(color: danger ? C.red : C.navy, width: 1.3), shape: shape),
              child: child,
            )
          : FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(backgroundColor: danger ? C.red : C.red, foregroundColor: Colors.white, disabledBackgroundColor: C.border, shape: shape),
              child: child,
            ),
    );
  }
}

class FaCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final Color? color;
  final EdgeInsets margin;
  const FaCard({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(14), this.color, this.margin = const EdgeInsets.only(bottom: 10)});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(color: color ?? Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: C.border)),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(borderRadius: BorderRadius.circular(14), onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  final String text;
  final Color color;
  const StatusChip(this.text, this.color, {super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
      child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12.5)),
    );
  }
}

Widget payChip(Payment p) {
  switch (p.status) {
    case PayStatus.paid:
      return const StatusChip('Ödənilib', C.green);
    case PayStatus.pending:
      return p.method == null ? const StatusChip('Gözləyir', C.muted) : const StatusChip('Təsdiq gözləyir', C.amber);
    case PayStatus.overdue:
      return const StatusChip('Ödənilməyib', C.red);
    case PayStatus.failed:
      return const StatusChip('Uğursuz', C.red);
    case PayStatus.cancelled:
      return const StatusChip('Ləğv edilib', C.muted);
    case PayStatus.refunded:
      return const StatusChip('Qaytarılıb', C.muted);
  }
}

Widget matchChip(MatchStatus s) {
  switch (s) {
    case MatchStatus.approved:
      return const StatusChip('Təsdiqlənib', C.green);
    case MatchStatus.pendingApproval:
      return const StatusChip('Təsdiq gözləyir', C.amber);
    case MatchStatus.rejected:
      return const StatusChip('Rədd edilib', C.red);
  }
}

String methodLabel(PayMethod? m) {
  switch (m) {
    case PayMethod.card:
      return 'Kartla';
    case PayMethod.cash:
      return 'Nağd';
    case PayMethod.bank:
      return 'Bankda';
    case null:
      return '—';
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionTitle(this.text, {super.key, this.trailing});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 14, 2, 8),
      child: Row(children: [
        Expanded(child: Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: C.navy))),
        if (trailing != null) trailing!,
      ]),
    );
  }
}

class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const InfoRow(this.label, this.value, {super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 130, child: Text(label, style: const TextStyle(color: C.muted, fontSize: 14))),
        Expanded(child: Text(value.isEmpty ? '—' : value, style: const TextStyle(fontWeight: FontWeight.w600, color: C.text, fontSize: 14.5))),
      ]),
    );
  }
}

class Avatar extends StatelessWidget {
  final String name;
  final double size;
  const Avatar(this.name, {super.key, this.size = 44});
  @override
  Widget build(BuildContext context) {
    final parts = name.trim().split(' ');
    final ini = parts.map((e) => e.isEmpty ? '' : e[0]).take(2).join().toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: C.navy.withOpacity(0.1), border: Border.all(color: C.border)),
      child: Text(ini, style: TextStyle(color: C.navy, fontWeight: FontWeight.w800, fontSize: size * 0.36)),
    );
  }
}

class EmptyState extends StatelessWidget {
  final String text;
  final IconData icon;
  const EmptyState(this.text, {super.key, this.icon = Icons.inbox_outlined});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 56, color: C.border),
          const SizedBox(height: 10),
          Text(text, textAlign: TextAlign.center, style: const TextStyle(color: C.muted, fontSize: 15)),
        ]),
      ),
    );
  }
}

class FaField extends StatelessWidget {
  final String label;
  final TextEditingController? controller;
  final IconData? icon;
  final TextInputType? keyboard;
  final bool obscure;
  final bool required;
  final int maxLines;
  final String? hint;
  final String? prefixText;
  final String? Function(String?)? validator;
  const FaField(this.label, {super.key, this.controller, this.icon, this.keyboard, this.obscure = false, this.required = true, this.maxLines = 1, this.hint, this.prefixText, this.validator});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: C.text)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboard,
          obscureText: obscure,
          maxLines: maxLines,
          validator: validator ?? (required ? (v) => (v == null || v.trim().isEmpty) ? 'Məcburi sahə' : null : null),
          decoration: InputDecoration(hintText: hint, prefixText: prefixText, prefixIcon: icon == null ? null : Icon(icon, color: C.navy, size: 22)),
        ),
      ]),
    );
  }
}

class FaDropdown<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final IconData? icon;
  final String? hint;
  const FaDropdown(this.label, {super.key, required this.value, required this.items, required this.onChanged, this.icon, this.hint});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: C.text)),
        const SizedBox(height: 6),
        DropdownButtonFormField<T>(
          value: value,
          isExpanded: true,
          items: items,
          onChanged: onChanged,
          validator: (v) => v == null ? 'Seçim edin' : null,
          hint: hint == null ? null : Text(hint!),
          decoration: InputDecoration(prefixIcon: icon == null ? null : Icon(icon, color: C.navy, size: 22)),
        ),
      ]),
    );
  }
}

class PickBox extends StatelessWidget {
  final String label;
  final String text;
  final IconData icon;
  final VoidCallback onTap;
  const PickBox(this.label, this.text, this.icon, this.onTap, {super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: C.text)),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(color: C.field, borderRadius: BorderRadius.circular(12), border: Border.all(color: C.border)),
            child: Row(children: [
              Icon(icon, color: C.navy, size: 22),
              const SizedBox(width: 10),
              Expanded(child: Text(text, style: TextStyle(fontSize: 16, color: text.isEmpty ? C.muted : C.text))),
              const Icon(Icons.keyboard_arrow_down, color: C.muted),
            ]),
          ),
        ),
      ]),
    );
  }
}

class Seg extends StatelessWidget {
  final List<String> options;
  final int index;
  final ValueChanged<int> onChanged;
  final List<IconData>? icons;
  const Seg(this.options, this.index, this.onChanged, {super.key, this.icons});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: C.border)),
      child: Row(children: [
        for (var i = 0; i < options.length; i++)
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(color: i == index ? C.red : Colors.transparent, borderRadius: BorderRadius.circular(10)),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  if (icons != null) ...[Icon(icons![i], size: 18, color: i == index ? Colors.white : C.navy), const SizedBox(width: 6)],
                  Flexible(child: Text(options[i], overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, color: i == index ? Colors.white : C.text))),
                ]),
              ),
            ),
          ),
      ]),
    );
  }
}

class RadioRow extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const RadioRow(this.label, this.selected, this.onTap, {super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: selected ? C.red.withOpacity(0.08) : C.field, borderRadius: BorderRadius.circular(12), border: Border.all(color: selected ? C.red : C.border)),
      child: ListTile(
        dense: true,
        onTap: onTap,
        leading: Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: selected ? C.red : C.muted),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? badge;
  const MenuTile(this.icon, this.label, this.onTap, {super.key, this.badge});
  @override
  Widget build(BuildContext context) {
    return FaCard(
      onTap: onTap,
      child: Row(children: [
        Icon(icon, color: C.navy, size: 26),
        const SizedBox(width: 14),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: C.text))),
        if (badge != null) ...[StatusChip(badge!, C.red), const SizedBox(width: 6)],
        const Icon(Icons.chevron_right, color: C.muted),
      ]),
    );
  }
}

class TabItem {
  final String label;
  final IconData icon;
  final Widget page;
  const TabItem(this.label, this.icon, this.page);
}

class RoleShell extends StatefulWidget {
  final List<TabItem> tabs;
  const RoleShell(this.tabs, {super.key});
  @override
  State<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends State<RoleShell> {
  int i = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: i, children: [for (final t in widget.tabs) t.page]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: i,
        onDestinationSelected: (v) => setState(() => i = v),
        destinations: [
          for (final t in widget.tabs) NavigationDestination(icon: Icon(t.icon, color: C.muted), selectedIcon: Icon(t.icon, color: C.red), label: t.label),
        ],
      ),
    );
  }
}

class TopSeg extends StatelessWidget {
  final Widget child;
  const TopSeg({super.key, required this.child});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 10), child: child);
}

class FaTabBar extends StatelessWidget implements PreferredSizeWidget {
  final List<String> tabs;
  const FaTabBar(this.tabs, {super.key});
  @override
  Size get preferredSize => const Size.fromHeight(46);
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: TabBar(
        isScrollable: tabs.length > 3,
        tabAlignment: tabs.length > 3 ? TabAlignment.start : null,
        labelColor: C.red,
        unselectedLabelColor: C.muted,
        indicatorColor: C.red,
        labelStyle: const TextStyle(fontWeight: FontWeight.w700),
        tabs: [for (final t in tabs) Tab(text: t)],
      ),
    );
  }
}

class TabbedBody extends StatelessWidget {
  final List<String> tabs;
  final List<Widget> pages;
  const TabbedBody({super.key, required this.tabs, required this.pages});
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: tabs.length,
      child: Column(children: [
        FaTabBar(tabs),
        Expanded(child: TabBarView(children: pages)),
      ]),
    );
  }
}
