import 'package:flutter/material.dart';

enum Role { player, trainer, headCoach, director }

enum PayStatus { pending, paid, overdue, failed, cancelled, refunded }

enum PayMethod { card, cash, bank }

enum MatchStatus { pendingApproval, approved, rejected }

enum Att { present, absent, excused }

String roleLabel(Role r) {
  switch (r) {
    case Role.player:
      return 'Futbolçu';
    case Role.trainer:
      return 'Məşqçi';
    case Role.headCoach:
      return 'Baş məşqçi';
    case Role.director:
      return 'Direktor';
  }
}

class Team {
  int id;
  String name;
  int trainerId;
  int monthlyFee;
  Team({required this.id, required this.name, required this.trainerId, required this.monthlyFee});
}

class Staff {
  int id;
  String first;
  String last;
  String phone;
  String email;
  bool isHead;
  Staff({required this.id, required this.first, required this.last, required this.phone, required this.email, this.isHead = false});
  String get full => '$first $last';
}

class Player {
  int id;
  String first;
  String last;
  String father;
  String idNumber;
  String phone;
  String phone2;
  String email;
  String region;
  String address;
  String birthPlace;
  String citizenship;
  DateTime birthday;
  double height;
  double weight;
  int teamId;
  bool active;
  bool passivePending;
  String passiveReason;
  Player({
    required this.id,
    required this.first,
    required this.last,
    required this.father,
    required this.birthday,
    required this.teamId,
    this.idNumber = '01024012345',
    this.phone = '555 12 34 56',
    this.phone2 = '',
    this.email = '',
    this.region = 'Qardabani',
    this.address = 'Qardabani şəhəri',
    this.birthPlace = 'Qardabani',
    this.citizenship = 'Gürcüstan',
    this.height = 140,
    this.weight = 32,
    this.active = true,
    this.passivePending = false,
    this.passiveReason = '',
  });
  String get full => '$first $last';
}

class PayEvent {
  String label;
  DateTime at;
  PayEvent(this.label, this.at);
}

class Payment {
  int id;
  int playerId;
  int teamId;
  String period;
  int amount;
  DateTime due;
  PayStatus status;
  PayMethod? method;
  DateTime? paidAt;
  String cashTo;
  String note;
  bool cashConfirmed;
  List<PayEvent> events;
  Payment({
    required this.id,
    required this.playerId,
    required this.teamId,
    required this.period,
    required this.amount,
    required this.due,
    required this.status,
    this.method,
    this.paidAt,
    this.cashTo = '',
    this.note = '',
    this.cashConfirmed = false,
    List<PayEvent>? events,
  }) : events = events ?? [];
}

class MatchItem {
  int id;
  int teamId;
  DateTime startsAt;
  String venue;
  String opponent;
  String kit;
  MatchStatus status;
  String createdBy;
  String rejectedReason;
  MatchItem({
    required this.id,
    required this.teamId,
    required this.startsAt,
    required this.venue,
    required this.opponent,
    this.kit = 'Ev',
    this.status = MatchStatus.pendingApproval,
    this.createdBy = '',
    this.rejectedReason = '',
  });
}

class Training {
  int id;
  int teamId;
  int day;
  TimeOfDay start;
  TimeOfDay end;
  String venue;
  Training({required this.id, required this.teamId, required this.day, required this.start, required this.end, required this.venue});
}

class TrainingConflict {
  Training a;
  Training b;
  String reason;
  TrainingConflict(this.a, this.b, this.reason);
}

class Equip {
  int id;
  int playerId;
  String item;
  String size;
  int qty;
  DateTime issuedAt;
  String issuedBy;
  bool returned;
  String note;
  Equip({required this.id, required this.playerId, required this.item, required this.size, required this.qty, required this.issuedAt, required this.issuedBy, this.returned = false, this.note = ''});
}

class Notif {
  int id;
  String type;
  String title;
  String body;
  DateTime at;
  bool read;
  Notif({required this.id, required this.type, required this.title, required this.body, required this.at, this.read = false});
}

class Transfer {
  int id;
  int matchId;
  int playerId;
  int fromTeam;
  int toTeam;
  bool active;
  Transfer({required this.id, required this.matchId, required this.playerId, required this.fromTeam, required this.toTeam, this.active = true});
}
