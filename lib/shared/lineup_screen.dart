import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../data/db.dart';

class LineupScreen extends StatefulWidget {
  final int teamId;
  const LineupScreen({super.key, required this.teamId});
  @override
  State<LineupScreen> createState() => _LineupScreenState();
}

class _LineupScreenState extends State<LineupScreen> {
  static const formations = {
    5: ['2-2', '1-2-1'],
    7: ['3-2-1', '2-3-1', '2-2-2'],
    9: ['3-3-2', '3-2-3'],
    11: ['4-4-2', '4-3-3', '3-5-2'],
  };
  int size = 7;
  String formation = '3-2-1';
  List<int?> slots = List.filled(7, null);

  List<int> get rows => formation.split('-').map(int.parse).toList();

  void _resize() {
    final n = size;
    final old = slots;
    slots = List.generate(n, (i) => i < old.length ? old[i] : null);
  }

  @override
  Widget build(BuildContext context) {
    final team = db.team(widget.teamId);
    return FaScaffold(
      title: 'Meydanda düzülüş',
      subtitle: team.name,
      body: Column(children: [
        SizedBox(
          height: 46,
          child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), children: [
            for (final s in formations.keys)
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: ChoiceChip(
                  label: Text('$s', style: TextStyle(fontWeight: FontWeight.w800, color: size == s ? Colors.white : C.text)),
                  selected: size == s,
                  selectedColor: C.red,
                  showCheckmark: false,
                  onSelected: (_) => setState(() {
                    size = s;
                    formation = formations[s]!.first;
                    _resize();
                  }),
                ),
              ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: DropdownButtonFormField<String>(
            value: formation,
            items: [for (final f in formations[size]!) DropdownMenuItem(value: f, child: Text(f))],
            onChanged: (v) => setState(() => formation = v!),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: LayoutBuilder(builder: (context, c) {
              final w = c.maxWidth;
              final h = c.maxHeight;
              final pos = <Offset>[Offset(0.5, 0.9)];
              final r = rows;
              for (var i = 0; i < r.length; i++) {
                final y = r.length == 1 ? 0.45 : 0.72 - i * (0.6 / (r.length - 1));
                for (var k = 0; k < r[i]; k++) {
                  pos.add(Offset((k + 1) / (r[i] + 1), y));
                }
              }
              return Container(
                decoration: BoxDecoration(color: const Color(0xFF2E9E3F), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white, width: 2)),
                child: Stack(children: [
                  Positioned.fill(child: CustomPaint(painter: _PitchPainter())),
                  for (var i = 0; i < pos.length && i < slots.length; i++)
                    Positioned(
                      left: pos[i].dx * w - 34,
                      top: pos[i].dy * h - 30,
                      width: 68,
                      child: GestureDetector(
                        onTap: () => _pick(i),
                        child: Column(children: [
                          Container(
                            width: 38,
                            height: 38,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: C.red, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                            child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                            child: Text(slots[i] == null ? 'Seç' : db.player(slots[i]!).first, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                          ),
                        ]),
                      ),
                    ),
                ]),
              );
            }),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Btn('Yadda saxla', icon: Icons.check, onPressed: () {
            Navigator.pop(context);
            snack(context, 'Düzülüş yadda saxlandı');
          }),
        ),
      ]),
    );
  }

  Future<void> _pick(int slot) async {
    final players = db.teamPlayers(widget.teamId);
    final r = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Futbolçu seç · №${slot + 1}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Flexible(
              child: ListView(shrinkWrap: true, children: [
                for (final p in players) RadioRow(p.full, slots[slot] == p.id, () => Navigator.pop(c, p.id)),
                if (slots[slot] != null) TextButton(onPressed: () => Navigator.pop(c, -1), child: const Text('Boşalt', style: TextStyle(color: C.red))),
              ]),
            ),
          ]),
        ),
      ),
    );
    if (r == null) return;
    setState(() {
      if (r == -1) {
        slots[slot] = null;
      } else {
        for (var i = 0; i < slots.length; i++) {
          if (slots[i] == r) slots[i] = null;
        }
        slots[slot] = r;
      }
    });
  }
}

class _PitchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = Colors.white70
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawLine(Offset(0, s.height / 2), Offset(s.width, s.height / 2), p);
    canvas.drawCircle(Offset(s.width / 2, s.height / 2), s.width * 0.14, p);
    final bw = s.width * 0.5;
    final bh = s.height * 0.13;
    canvas.drawRect(Rect.fromLTWH((s.width - bw) / 2, 0, bw, bh), p);
    canvas.drawRect(Rect.fromLTWH((s.width - bw) / 2, s.height - bh, bw, bh), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
