import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../data/db.dart';
import '../data/models.dart';
import '../features/auth/auth_screens.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return FaScaffold(
      title: 'Profil',
      body: AnimatedBuilder(
        animation: db,
        builder: (_, __) {
          final r = db.role;
          String email;
          switch (r) {
            case Role.player:
              email = db.me.email;
              break;
            case Role.trainer:
              email = db.trainer.email;
              break;
            case Role.headCoach:
              email = db.headCoach.email;
              break;
            case Role.director:
              email = 'director@fa.ge';
              break;
          }
          return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 28), children: [
            FaCard(
              child: Column(children: [
                const SizedBox(height: 6),
                Avatar(db.userName, size: 84),
                const SizedBox(height: 10),
                Text(db.userName, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(email, style: const TextStyle(color: C.muted)),
                const SizedBox(height: 8),
                StatusChip(roleLabel(r), C.navy),
                if (r == Role.player || r == Role.trainer) ...[
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(child: Btn('Şəkil dəyiş', compact: true, outlined: true, icon: Icons.photo_camera_outlined, onPressed: () async {
                      final f = await pickFileSheet(context);
                      if (f != null && context.mounted) snack(context, 'Profil şəkli yeniləndi');
                    })),
                    const SizedBox(width: 10),
                    Expanded(child: Btn('Şəkli sil', compact: true, outlined: true, danger: true, icon: Icons.delete_outline, onPressed: () => snack(context, 'Profil şəkli silindi'))),
                  ]),
                ],
              ]),
            ),
            const SizedBox(height: 10),
            if (r != Role.director) MenuTile(Icons.edit_outlined, 'Profili redaktə et', () => push(context, r == Role.player ? const PlayerEditScreen() : const StaffEditScreen())),
            MenuTile(Icons.lock_outline, 'Parolu dəyiş', () => push(context, const ChangePasswordScreen())),
            MenuTile(Icons.language, 'Dil: ${db.language == 'az' ? 'Azərbaycanca' : 'ქართული'}', () => _lang(context)),
            MenuTile(Icons.system_update_alt, 'Tətbiq versiyası: 1.0.0', () => snack(context, 'Ən son versiyadan istifadə edirsiniz')),
            const SizedBox(height: 10),
            Btn('Çıxış', icon: Icons.logout, outlined: true, danger: true, onPressed: () async {
              if (await confirmDialog(context, 'Çıxış', 'Hesabdan çıxmaq istəyirsiniz?', ok: 'Çıx')) {
                if (context.mounted) pushReplaceAll(context, const LoginScreen());
              }
            }),
          ]);
        },
      ),
    );
  }

  void _lang(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Dil seçin', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            RadioRow('Azərbaycanca', db.language == 'az', () {
              db.language = 'az';
              db.touch();
              Navigator.pop(c);
            }),
            RadioRow('ქართული', db.language == 'ka', () {
              db.language = 'ka';
              db.touch();
              Navigator.pop(c);
            }),
          ]),
        ),
      ),
    );
  }
}

class PlayerEditScreen extends StatefulWidget {
  const PlayerEditScreen({super.key});
  @override
  State<PlayerEditScreen> createState() => _PlayerEditScreenState();
}

class _PlayerEditScreenState extends State<PlayerEditScreen> {
  final key = GlobalKey<FormState>();
  final p = db.me;
  late final first = TextEditingController(text: p.first);
  late final last = TextEditingController(text: p.last);
  late final father = TextEditingController(text: p.father);
  late final place = TextEditingController(text: p.birthPlace);
  late final height = TextEditingController(text: p.height.toStringAsFixed(0));
  late final weight = TextEditingController(text: p.weight.toStringAsFixed(0));
  late final phone = TextEditingController(text: p.phone);
  late final phone2 = TextEditingController(text: p.phone2);
  late final email = TextEditingController(text: p.email);
  late final address = TextEditingController(text: p.address);
  late DateTime birthday = p.birthday;

  @override
  Widget build(BuildContext context) {
    return FaScaffold(
      title: 'Profili redaktə et',
      body: Form(
        key: key,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          FaField('Ad', controller: first, icon: Icons.person_outline),
          FaField('Soyad', controller: last, icon: Icons.person_outline),
          FaField('Atasının adı', controller: father, icon: Icons.person_outline),
          PickBox('Doğum tarixi', fmtDate(birthday), Icons.calendar_today_outlined, () async {
            final d = await pickDate(context, birthday, last: DateTime.now());
            if (d != null) setState(() => birthday = d);
          }),
          FaField('Doğulduğu yer', controller: place, icon: Icons.place_outlined),
          Row(children: [
            Expanded(child: FaField('Boy (sm)', controller: height, keyboard: TextInputType.number, icon: Icons.height)),
            const SizedBox(width: 12),
            Expanded(child: FaField('Çəki (kq)', controller: weight, keyboard: TextInputType.number, icon: Icons.monitor_weight_outlined)),
          ]),
          FaField('Əsas mobil nömrə', controller: phone, keyboard: TextInputType.phone, prefixText: '+995  ', icon: Icons.phone_outlined),
          FaField('Əlavə mobil nömrə', controller: phone2, keyboard: TextInputType.phone, prefixText: '+995  ', icon: Icons.phone_outlined, required: false),
          FaField('E-poçt', controller: email, keyboard: TextInputType.emailAddress, icon: Icons.mail_outline),
          FaField('Ünvan', controller: address, maxLines: 2, icon: Icons.home_outlined),
          Btn('Yadda saxla', onPressed: () {
            if (!key.currentState!.validate()) return;
            p
              ..first = first.text.trim()
              ..last = last.text.trim()
              ..father = father.text.trim()
              ..birthday = birthday
              ..birthPlace = place.text.trim()
              ..height = double.tryParse(height.text) ?? p.height
              ..weight = double.tryParse(weight.text) ?? p.weight
              ..phone = phone.text.trim()
              ..phone2 = phone2.text.trim()
              ..email = email.text.trim()
              ..address = address.text.trim();
            db.touch();
            Navigator.pop(context);
            snack(context, 'Profil yeniləndi');
          }),
        ]),
      ),
    );
  }
}

class StaffEditScreen extends StatefulWidget {
  const StaffEditScreen({super.key});
  @override
  State<StaffEditScreen> createState() => _StaffEditScreenState();
}

class _StaffEditScreenState extends State<StaffEditScreen> {
  final key = GlobalKey<FormState>();
  late final Staff s = db.role == Role.headCoach ? db.headCoach : db.trainer;
  late final first = TextEditingController(text: s.first);
  late final last = TextEditingController(text: s.last);
  late final phone = TextEditingController(text: s.phone);
  late final email = TextEditingController(text: s.email);

  @override
  Widget build(BuildContext context) {
    return FaScaffold(
      title: 'Profili redaktə et',
      body: Form(
        key: key,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          FaField('Ad', controller: first, icon: Icons.person_outline),
          FaField('Soyad', controller: last, icon: Icons.person_outline),
          FaField('Mobil nömrə', controller: phone, keyboard: TextInputType.phone, prefixText: '+995  ', icon: Icons.phone_outlined),
          FaField('E-poçt', controller: email, keyboard: TextInputType.emailAddress, icon: Icons.mail_outline),
          Btn('Yadda saxla', onPressed: () {
            if (!key.currentState!.validate()) return;
            s
              ..first = first.text.trim()
              ..last = last.text.trim()
              ..phone = phone.text.trim()
              ..email = email.text.trim();
            db.touch();
            Navigator.pop(context);
            snack(context, 'Profil yeniləndi');
          }),
        ]),
      ),
    );
  }
}
