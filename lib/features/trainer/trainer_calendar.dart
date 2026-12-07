import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/db.dart';
import '../../data/models.dart';
import '../../shared/match_screens.dart';
import '../../shared/tiles.dart';

class TrainerCalendar extends StatefulWidget {
  const TrainerCalendar({super.key});
  @override
  State<TrainerCalendar> createState() => _TrainerCalendarState();
}

class _TrainerCalendarState extends State<TrainerCalendar> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: db,
      builder: (_, __) {
        final teamId = db.trainerTeam;
        final trainings = db.trainingsOf(teamId);
        final matches = db.matches.where((m) => m.teamId == teamId).toList()..sort((a, b) => a.startsAt.compareTo(b.startsAt));
        return FaScaffold(
          title: 'Məşqçi təqvimi',
          actions: const [BellButton()],
          fab: FloatingActionButton.extended(
            onPressed: () => push(context, tab == 0 ? TrainingFormScreen(teamId: teamId) : MatchFormScreen(teamId: teamId)),
            icon: const Icon(Icons.add),
            label: Text(tab == 0 ? 'Məşq əlavə et' : 'Yarış əlavə et'),
          ),
          body: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: DropdownButtonFormField<int>(
                value: teamId,
                items: [for (final t in db.trainerTeams) DropdownMenuItem(value: t.id, child: Text(t.name))],
                onChanged: (v) {
                  db.trainerTeam = v!;
                  db.touch();
                },
                decoration: const InputDecoration(prefixIcon: Icon(Icons.groups_outlined, color: C.navy)),
              ),
            ),
            TopSeg(child: Seg(const ['Məşq', 'Yarış'], tab, (v) => setState(() => tab = v), icons: const [Icons.sports, Icons.emoji_events_outlined])),
            Expanded(
              child: tab == 0
                  ? (trainings.isEmpty
                      ? const EmptyState('Məşq günü əlavə edilməyib', icon: Icons.sports)
                      : ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 90), children: [
                          for (final t in trainings)
                            FaCard(
                              onTap: () => push(context, AttendanceScreen(t)),
                              child: Row(children: [
                                const Icon(Icons.sports, color: C.red, size: 28),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(weekdays[t.day - 1], style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                                    Text('${fmtTod(t.start)} – ${fmtTod(t.end)} · ${t.venue}', style: const TextStyle(color: C.muted, fontSize: 13)),
                                  ]),
                                ),
                                IconButton(icon: const Icon(Icons.edit_outlined, color: C.navy), onPressed: () => push(context, TrainingFormScreen(teamId: teamId, training: t))),
                                const Icon(Icons.fact_check_outlined, color: C.red),
                              ]),
                            ),
                        ]))
                  : (matches.isEmpty
                      ? const EmptyState('Yarış planlaşdırılmayıb', icon: Icons.emoji_events_outlined)
                      : ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 90), children: [
                          for (final m in matches) MatchCard(m, onTap: () => push(context, MatchDetailScreen(m.id))),
                        ])),
            ),
          ]),
        );
      },
    );
  }
}

class TrainingFormScreen extends StatefulWidget {
  final int teamId;
  final Training? training;
  const TrainingFormScreen({super.key, required this.teamId, this.training});
  @override
  State<TrainingFormScreen> createState() => _TrainingFormScreenState();
}

class _TrainingFormScreenState extends State<TrainingFormScreen> {
  final key = GlobalKey<FormState>();
  late int day = widget.training?.day ?? 1;
  late TimeOfDay start = widget.training?.start ?? const TimeOfDay(hour: 16, minute: 30);
  late TimeOfDay end = widget.training?.end ?? const TimeOfDay(hour: 18, minute: 0);
  late final venue = TextEditingController(text: widget.training?.venue ?? 'Qardabani stadionu');

  @override
  Widget build(BuildContext context) {
    final t = widget.training;
    return FaScaffold(
      title: t == null ? 'Yeni məşq' : 'Məşqi redaktə et',
      subtitle: db.team(widget.teamId).name,
      body: Form(
        key: key,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          FaDropdown<int>('Həftənin günü', value: day, icon: Icons.calendar_today_outlined, items: [for (var i = 1; i <= 7; i++) DropdownMenuItem(value: i, child: Text(weekdays[i - 1]))], onChanged: (v) => setState(() => day = v!)),
          Row(children: [
            Expanded(child: PickBox('Başlama', fmtTod(start), Icons.schedule, () async {
              final v = await pickTime(context, start);
              if (v != null) setState(() => start = v);
            })),
            const SizedBox(width: 10),
            Expanded(child: PickBox('Bitmə', fmtTod(end), Icons.schedule, () async {
              final v = await pickTime(context, end);
              if (v != null) setState(() => end = v);
            })),
          ]),
          FaField('Məkan', controller: venue, icon: Icons.place_outlined),
          Btn('Yadda saxla', icon: Icons.check, onPressed: () {
            if (!key.currentState!.validate()) return;
            if (end.hour * 60 + end.minute <= start.hour * 60 + start.minute) {
              snack(context, 'Bitmə vaxtı başlamadan sonra olmalıdır');
              return;
            }
            if (t == null) {
              db.saveTraining(Training(id: db.nid(), teamId: widget.teamId, day: day, start: start, end: end, venue: venue.text.trim()), isNew: true);
            } else {
              t
                ..day = day
                ..start = start
                ..end = end
                ..venue = venue.text.trim();
              db.saveTraining(t);
            }
            Navigator.pop(context);
            snack(context, 'Məşq cədvəli yeniləndi');
          }),
          if (t != null) ...[
            const SizedBox(height: 10),
            Btn('Sil', outlined: true, danger: true, icon: Icons.delete_outline, onPressed: () async {
              if (await confirmDialog(context, 'Məşqi sil?', 'Bu məşq günü cədvəldən silinəcək.', ok: 'Sil')) {
                db.deleteTraining(t);
                if (context.mounted) Navigator.pop(context);
              }
            }),
          ],
        ]),
      ),
    );
  }
}

class AttendanceScreen extends StatefulWidget {
  final Training training;
  const AttendanceScreen(this.training, {super.key});
  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  DateTime date = DateTime.now();
  late Map<int, Att> rec = Map.of(db.attendanceOf(widget.training.id, date));

  void _reload() => rec = Map.of(db.attendanceOf(widget.training.id, date));

  @override
  Widget build(BuildContext context) {
    final players = db.teamPlayers(widget.training.teamId);
    const labels = ['İştirak', 'Qayıb', 'İcazəli'];
    const colors = [C.green, C.red, C.amber];
    final present = rec.values.where((a) => a == Att.present).length;
    return FaScaffold(
      title: 'Davamiyyət',
      subtitle: '${weekdays[widget.training.day - 1]} · ${fmtTod(widget.training.start)} – ${fmtTod(widget.training.end)}',
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: PickBox('Tarix', fmtDateLong(date), Icons.calendar_today_outlined, () async {
            final d = await pickDate(context, date, last: DateTime.now().add(const Duration(days: 1)));
            if (d != null) setState(() {
              date = d;
              _reload();
            });
          }),
        ),
        Expanded(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), children: [
            for (final p in players)
              FaCard(
                padding: const EdgeInsets.all(12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.full, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 8),
                  Row(children: [
                    for (var i = 0; i < 3; i++)
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => rec[p.id] = Att.values[i]),
                          child: Container(
                            margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: rec[p.id] == Att.values[i] ? colors[i] : C.field, borderRadius: BorderRadius.circular(10), border: Border.all(color: rec[p.id] == Att.values[i] ? colors[i] : C.border)),
                            child: Text(labels[i], style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: rec[p.id] == Att.values[i] ? Colors.white : C.text)),
                          ),
                        ),
                      ),
                  ]),
                ]),
              ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Btn('Yadda saxla ($present/${players.length} iştirak)', icon: Icons.check, onPressed: () {
            db.saveAttendance(widget.training.id, date, rec);
            Navigator.pop(context);
            snack(context, 'Davamiyyət qeyd edildi');
          }),
        ),
      ]),
    );
  }
}
