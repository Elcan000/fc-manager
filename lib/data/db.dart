import 'package:flutter/material.dart';
import 'models.dart';

class MockDb extends ChangeNotifier {
  Role role = Role.player;
  int _id = 1000;
  int nid() => ++_id;
  int trainerTeam = 1;
  int handedOver = 150;
  int trainerSalary = 600;
  String language = 'az';

  final DateTime now = DateTime.now();

  late List<Staff> staff;
  late List<Team> teams;
  late List<Player> players;
  late List<Payment> payments;
  late List<MatchItem> matches;
  late List<Training> trainings;
  late List<Equip> equipment;
  late List<Notif> notifs;
  late List<Transfer> transfers;
  final Map<String, Map<int, Att>> attendance = {};

  MockDb() {
    _seed();
  }

  void _seed() {
    staff = [
      Staff(id: 1, first: 'Leri', last: 'Xubulava', phone: '555 10 20 30', email: 'trainer@fa.ge'),
      Staff(id: 2, first: 'Nika', last: 'Beridze', phone: '555 40 50 60', email: 'nika@fa.ge'),
      Staff(id: 3, first: 'Zaur', last: 'Hüseynov', phone: '555 70 80 90', email: 'head@fa.ge', isHead: true),
    ];
    teams = [
      Team(id: 1, name: '2014–2015 · 1-ci heyət', trainerId: 1, monthlyFee: 50),
      Team(id: 2, name: '2016–2020 · 1-ci heyət', trainerId: 1, monthlyFee: 50),
      Team(id: 3, name: '2012–2013 · 1-ci heyət', trainerId: 2, monthlyFee: 60),
    ];
    DateTime b(int y) => DateTime(y, 4, 12);
    players = [
      Player(id: 1, first: 'Murad', last: 'Əliyev', father: 'Rəşad', birthday: b(2015), teamId: 1, height: 135, weight: 30, email: 'player@fa.ge'),
      Player(id: 2, first: 'Əli', last: 'Məmmədov', father: 'Vüsal', birthday: b(2014), teamId: 1),
      Player(id: 3, first: 'Ömər', last: 'Həsənov', father: 'Elnur', birthday: b(2014), teamId: 1),
      Player(id: 4, first: 'Nihad', last: 'Əliyev', father: 'Tahir', birthday: b(2015), teamId: 1),
      Player(id: 5, first: 'Rauf', last: 'Quliyev', father: 'Samir', birthday: b(2015), teamId: 1),
      Player(id: 6, first: 'Elvin', last: 'Abbasov', father: 'Kamran', birthday: b(2014), teamId: 1),
      Player(id: 7, first: 'Tural', last: 'Vəliyev', father: 'Rövşən', birthday: b(2015), teamId: 1),
      Player(id: 8, first: 'Kənan', last: 'Hüseynov', father: 'Orxan', birthday: b(2017), teamId: 2),
      Player(id: 9, first: 'Emil', last: 'Nəsirov', father: 'Rafiq', birthday: b(2018), teamId: 2),
      Player(id: 10, first: 'Samir', last: 'Cəfərov', father: 'Ələkbər', birthday: b(2016), teamId: 2),
      Player(id: 11, first: 'Giorgi', last: 'Beridze', father: 'David', birthday: b(2012), teamId: 3),
      Player(id: 12, first: 'Luka', last: 'Kapanadze', father: 'Zurab', birthday: b(2013), teamId: 3),
      Player(id: 13, first: 'Rəşid', last: 'Məmmədli', father: 'Fuad', birthday: b(2012), teamId: 3),
    ];
    payments = [];
    for (var i = 0; i < players.length; i++) {
      final p = players[i];
      final t = team(p.teamId);
      final tr = staff.firstWhere((s) => s.id == t.trainerId);
      for (var m = 3; m >= 0; m--) {
        final d = DateTime(now.year, now.month - m, 5);
        final period = '${d.year}-${d.month.toString().padLeft(2, '0')}';
        final pay = Payment(id: nid(), playerId: p.id, teamId: t.id, period: period, amount: t.monthlyFee, due: d, status: PayStatus.paid, events: [PayEvent('Yaradıldı', d.subtract(const Duration(days: 5)))]);
        if (m > 0) {
          pay.paidAt = d.add(const Duration(days: 1));
          if (i.isEven) {
            pay.method = PayMethod.card;
            pay.events.add(PayEvent('Kartla ödənildi', pay.paidAt!));
          } else {
            pay.method = PayMethod.cash;
            pay.cashTo = tr.full;
            pay.cashConfirmed = true;
            pay.events.add(PayEvent('Nağd qeyd edildi', pay.paidAt!));
            pay.events.add(PayEvent('Nağd təsdiqləndi', pay.paidAt!));
          }
        } else {
          final k = i % 3;
          if (k == 0) {
            pay.status = PayStatus.overdue;
          } else if (k == 1) {
            pay.paidAt = now;
            pay.method = PayMethod.card;
            pay.events.add(PayEvent('Kartla ödənildi', now));
          } else {
            pay.status = PayStatus.pending;
            pay.method = PayMethod.cash;
            pay.cashTo = tr.full;
            pay.events.add(PayEvent('Nağd qeyd edildi', now));
          }
        }
        payments.add(pay);
      }
    }
    DateTime at(int days, int h, int mi) => DateTime(now.year, now.month, now.day, h, mi).add(Duration(days: days));
    matches = [
      MatchItem(id: 1, teamId: 1, startsAt: at(2, 11, 0), venue: 'Qardabani stadionu', opponent: 'Marneuli Yunayted', kit: 'Alternativ', status: MatchStatus.approved, createdBy: 'Leri Xubulava'),
      MatchItem(id: 2, teamId: 1, startsAt: at(9, 12, 0), venue: 'Rustavi arenası', opponent: 'Rustavi Akademiya', kit: 'Səfər', createdBy: 'Leri Xubulava'),
      MatchItem(id: 3, teamId: 1, startsAt: at(-5, 11, 0), venue: 'Qardabani stadionu', opponent: 'Tbilisi Dinamo U12', status: MatchStatus.approved, createdBy: 'Leri Xubulava'),
      MatchItem(id: 4, teamId: 2, startsAt: at(4, 10, 0), venue: 'Qardabani stadionu', opponent: 'Bolnisi Kids', status: MatchStatus.approved, createdBy: 'Leri Xubulava'),
      MatchItem(id: 5, teamId: 3, startsAt: at(3, 15, 0), venue: 'Tbilisi, Mikroraion', opponent: 'Saburtalo Juniors', createdBy: 'Nika Beridze'),
      MatchItem(id: 6, teamId: 3, startsAt: at(6, 14, 0), venue: 'Qardabani stadionu', opponent: 'Gardabani Stars', status: MatchStatus.rejected, createdBy: 'Nika Beridze', rejectedReason: 'Stadion həmin vaxt məşq üçün ayrılıb'),
    ];
    const venue = 'Qardabani stadionu';
    trainings = [
      Training(id: 1, teamId: 1, day: 1, start: const TimeOfDay(hour: 16, minute: 30), end: const TimeOfDay(hour: 18, minute: 0), venue: venue),
      Training(id: 2, teamId: 1, day: 3, start: const TimeOfDay(hour: 16, minute: 30), end: const TimeOfDay(hour: 18, minute: 0), venue: venue),
      Training(id: 3, teamId: 1, day: 5, start: const TimeOfDay(hour: 16, minute: 30), end: const TimeOfDay(hour: 18, minute: 0), venue: venue),
      Training(id: 4, teamId: 2, day: 2, start: const TimeOfDay(hour: 15, minute: 0), end: const TimeOfDay(hour: 16, minute: 15), venue: venue),
      Training(id: 5, teamId: 2, day: 4, start: const TimeOfDay(hour: 15, minute: 0), end: const TimeOfDay(hour: 16, minute: 15), venue: venue),
      Training(id: 6, teamId: 3, day: 1, start: const TimeOfDay(hour: 17, minute: 0), end: const TimeOfDay(hour: 18, minute: 30), venue: venue),
      Training(id: 7, teamId: 3, day: 3, start: const TimeOfDay(hour: 18, minute: 0), end: const TimeOfDay(hour: 19, minute: 30), venue: venue),
    ];
    equipment = [
      Equip(id: 1, playerId: 1, item: 'Oyun forması', size: 'M', qty: 1, issuedAt: DateTime(now.year, now.month - 2, 12), issuedBy: 'Leri Xubulava'),
      Equip(id: 2, playerId: 1, item: 'Məşq şortu', size: 'M', qty: 1, issuedAt: DateTime(now.year, now.month - 2, 12), issuedBy: 'Leri Xubulava'),
      Equip(id: 3, playerId: 1, item: 'Top', size: '4', qty: 1, issuedAt: DateTime(now.year, now.month - 3, 3), issuedBy: 'Leri Xubulava', returned: true),
      Equip(id: 4, playerId: 2, item: 'Oyun forması', size: 'L', qty: 1, issuedAt: DateTime(now.year, now.month - 2, 12), issuedBy: 'Leri Xubulava'),
      Equip(id: 5, playerId: 8, item: 'Oyun forması', size: 'S', qty: 1, issuedAt: DateTime(now.year, now.month - 1, 2), issuedBy: 'Leri Xubulava'),
      Equip(id: 6, playerId: 11, item: 'Ayaqqabı', size: '40', qty: 1, issuedAt: DateTime(now.year, now.month - 1, 8), issuedBy: 'Nika Beridze'),
    ];
    notifs = [
      Notif(id: 1, type: 'MATCH_REMINDER', title: 'Oyun xatırlatması', body: 'Marneuli Yunayted ilə oyun 2 gün sonra, saat 11:00.', at: now.subtract(const Duration(hours: 3))),
      Notif(id: 2, type: 'PAYMENT_REMINDER', title: 'Ödəniş xatırlatması', body: 'Aylıq üzvlük haqqının ödəniş vaxtı keçib.', at: now.subtract(const Duration(days: 1))),
      Notif(id: 3, type: 'MATCH_REMINDER', title: 'Maç saatı təsdiqləndi', body: 'Bolnisi Kids ilə oyun təsdiqləndi.', at: now.subtract(const Duration(days: 2)), read: true),
    ];
    transfers = [
      Transfer(id: 1, matchId: 1, playerId: 8, fromTeam: 2, toTeam: 1),
    ];
  }

  Player player(int id) => players.firstWhere((p) => p.id == id);
  Team team(int id) => teams.firstWhere((t) => t.id == id);
  Staff staffOf(int id) => staff.firstWhere((s) => s.id == id);
  MatchItem match(int id) => matches.firstWhere((m) => m.id == id);

  Player get me => player(1);
  Staff get trainer => staff.first;
  Staff get headCoach => staff.firstWhere((s) => s.isHead);
  List<Team> get trainerTeams => teams.where((t) => t.trainerId == trainer.id).toList();
  List<Staff> get trainersOnly => staff.where((s) => !s.isHead).toList();
  List<Player> teamPlayers(int teamId) => players.where((p) => p.teamId == teamId && p.active).toList();
  List<Payment> paymentsOf(int playerId) => payments.where((p) => p.playerId == playerId).toList()..sort((a, b) => b.due.compareTo(a.due));
  String get currentPeriod => '${now.year}-${now.month.toString().padLeft(2, '0')}';
  Payment? currentPayment(int playerId) {
    final l = payments.where((p) => p.playerId == playerId && p.period == currentPeriod);
    return l.isEmpty ? null : l.first;
  }

  String get userName {
    switch (role) {
      case Role.player:
        return me.full;
      case Role.trainer:
        return trainer.full;
      case Role.headCoach:
        return headCoach.full;
      case Role.director:
        return 'Direktor';
    }
  }

  void login(Role r) {
    role = r;
    notifyListeners();
  }

  // Notifications
  int get unread => notifs.where((n) => !n.read).length;
  void readNotif(Notif n) {
    n.read = true;
    notifyListeners();
  }

  void readAll() {
    for (final n in notifs) {
      n.read = true;
    }
    notifyListeners();
  }

  void addNotif(String type, String title, String body) {
    notifs.insert(0, Notif(id: nid(), type: type, title: title, body: body, at: DateTime.now()));
  }

  // Payments
  void payCard(Payment p) {
    p.status = PayStatus.paid;
    p.method = PayMethod.card;
    p.paidAt = DateTime.now();
    p.events.add(PayEvent('Kartla ödənildi', DateTime.now()));
    notifyListeners();
  }

  void reportCash(Payment p, String to, {String note = ''}) {
    p.status = PayStatus.pending;
    p.method = PayMethod.cash;
    p.cashTo = to;
    p.note = note;
    p.events.add(PayEvent('Nağd ödəniş qeyd edildi', DateTime.now()));
    notifyListeners();
  }

  void reportBank(Payment p) {
    p.status = PayStatus.pending;
    p.method = PayMethod.bank;
    p.events.add(PayEvent('Bank qəbzi göndərildi', DateTime.now()));
    notifyListeners();
  }

  void confirmCash(Payment p) {
    p.status = PayStatus.paid;
    p.cashConfirmed = true;
    p.paidAt = DateTime.now();
    p.events.add(PayEvent('Nağd ödəniş təsdiqləndi', DateTime.now()));
    notifyListeners();
  }

  void rejectCash(Payment p, String reason) {
    p.status = PayStatus.overdue;
    p.method = null;
    p.events.add(PayEvent('Uyğunsuzluq: $reason', DateTime.now()));
    notifyListeners();
  }

  List<Payment> cashPayments({required bool confirmed, Set<int>? teamIds}) {
    return payments.where((p) => p.method == PayMethod.cash && p.cashConfirmed == confirmed && (teamIds == null || teamIds.contains(p.teamId))).toList()..sort((a, b) => b.due.compareTo(a.due));
  }

  // Matches
  void saveMatch(MatchItem m, {bool isNew = false}) {
    if (isNew) matches.add(m);
    if (role == Role.trainer) {
      m.status = MatchStatus.pendingApproval;
      m.rejectedReason = '';
    }
    notifyListeners();
  }

  void approveMatch(MatchItem m) {
    m.status = MatchStatus.approved;
    m.rejectedReason = '';
    addNotif('MATCH_REMINDER', 'Maç saatı təsdiqləndi', '${m.opponent} ilə oyun təsdiqləndi.');
    notifyListeners();
  }

  void rejectMatch(MatchItem m, String reason) {
    m.status = MatchStatus.rejected;
    m.rejectedReason = reason;
    notifyListeners();
  }

  void deleteMatch(MatchItem m) {
    matches.remove(m);
    transfers.removeWhere((t) => t.matchId == m.id);
    notifyListeners();
  }

  // Temporary transfers
  List<Transfer> transfersOf(int matchId) => transfers.where((t) => t.matchId == matchId && t.active).toList();
  void addTransfer(MatchItem m, Player p) {
    transfers.add(Transfer(id: nid(), matchId: m.id, playerId: p.id, fromTeam: p.teamId, toTeam: m.teamId));
    notifyListeners();
  }

  void endTransfer(Transfer t) {
    t.active = false;
    notifyListeners();
  }

  // Trainings
  void saveTraining(Training t, {bool isNew = false}) {
    if (isNew) trainings.add(t);
    notifyListeners();
  }

  void deleteTraining(Training t) {
    trainings.remove(t);
    notifyListeners();
  }

  List<Training> trainingsOf(int teamId) => trainings.where((t) => t.teamId == teamId).toList()..sort((a, b) => a.day.compareTo(b.day));

  List<TrainingConflict> get conflicts {
    final out = <TrainingConflict>[];
    int m(TimeOfDay t) => t.hour * 60 + t.minute;
    for (var i = 0; i < trainings.length; i++) {
      for (var j = i + 1; j < trainings.length; j++) {
        final a = trainings[i];
        final b = trainings[j];
        if (a.day == b.day && a.venue == b.venue && m(a.start) < m(b.end) && m(b.start) < m(a.end)) {
          out.add(TrainingConflict(a, b, 'Eyni gün və məkanda vaxtlar üst-üstə düşür'));
        }
      }
    }
    return out;
  }

  // Attendance
  String attKey(int trainingId, DateTime d) => '$trainingId|${d.year}-${d.month}-${d.day}';
  Map<int, Att> attendanceOf(int trainingId, DateTime d) => attendance[attKey(trainingId, d)] ?? {};
  void saveAttendance(int trainingId, DateTime d, Map<int, Att> rec) {
    attendance[attKey(trainingId, d)] = Map.of(rec);
    notifyListeners();
  }

  // Equipment
  void issueEquip(Equip e) {
    equipment.insert(0, e);
    notifyListeners();
  }

  void returnEquip(Equip e) {
    e.returned = true;
    notifyListeners();
  }

  List<Equip> equipOfTeam(int teamId) {
    final ids = players.where((p) => p.teamId == teamId).map((p) => p.id).toSet();
    return equipment.where((e) => ids.contains(e.playerId)).toList();
  }

  // Teams / staff / players
  void saveTeam(Team t, {bool isNew = false}) {
    if (isNew) teams.add(t);
    notifyListeners();
  }

  void addStaff(Staff s) {
    staff.add(s);
    notifyListeners();
  }

  void setHead(Staff s) {
    for (final x in staff) {
      x.isHead = x.id == s.id;
    }
    notifyListeners();
  }

  void assignTeam(Player p, int teamId) {
    p.teamId = teamId;
    notifyListeners();
  }

  void touch() => notifyListeners();

  void requestPassive(Player p, String reason) {
    p.passivePending = true;
    p.passiveReason = reason;
    notifyListeners();
  }

  void decidePassive(Player p, bool approve) {
    if (approve) p.active = false;
    p.passivePending = false;
    notifyListeners();
  }

  void reportHandover(int amount) {
    handedOver += amount;
    notifyListeners();
  }

  int cashReceivedThisMonth() {
    final ids = trainerTeams.map((t) => t.id).toSet();
    return payments.where((p) => ids.contains(p.teamId) && p.method == PayMethod.cash && p.cashConfirmed && p.period == currentPeriod).fold(0, (a, p) => a + p.amount) + 850;
  }
}

final db = MockDb();
