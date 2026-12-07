import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/db.dart';
import '../../data/models.dart';
import '../director/director_shell.dart';
import '../head_coach/head_coach_shell.dart';
import '../player/player_shell.dart';
import '../trainer/trainer_shell.dart';

Widget shellFor(Role r) {
  switch (r) {
    case Role.player:
      return const PlayerShell();
    case Role.trainer:
      return const TrainerShell();
    case Role.headCoach:
      return const HeadCoachShell();
    case Role.director:
      return const DirectorShell();
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 1400), () {
      if (mounted) pushReplaceAll(context, const LoginScreen());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.navy,
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: const [
          FaLogo(size: 110),
          SizedBox(height: 18),
          Text('F.A. Manager', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
          SizedBox(height: 6),
          Text('Gardabani Football Academy', style: TextStyle(color: Colors.white70)),
          SizedBox(height: 30),
          SizedBox(width: 28, height: 28, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3)),
        ]),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final key = GlobalKey<FormState>();
  final email = TextEditingController();
  final pass = TextEditingController();
  bool hide = true;
  bool loading = false;

  Role _roleOf(String e) {
    final s = e.toLowerCase();
    if (s.startsWith('director') || s.startsWith('direktor')) return Role.director;
    if (s.startsWith('head') || s.startsWith('bas')) return Role.headCoach;
    if (s.startsWith('trainer') || s.startsWith('nika') || s.startsWith('mesqci')) return Role.trainer;
    return Role.player;
  }

  Future<void> _login(Role r) async {
    setState(() => loading = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    db.login(r);
    pushReplaceAll(context, shellFor(r));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.bg,
      body: SingleChildScrollView(
        child: Column(children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(24, MediaQuery.of(context).padding.top + 40, 24, 36),
            decoration: const BoxDecoration(color: C.navy, borderRadius: BorderRadius.vertical(bottom: Radius.circular(32))),
            child: const Column(children: [
              FaLogo(size: 92),
              SizedBox(height: 12),
              Text('F.A. Manager', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
              SizedBox(height: 4),
              Text('Futbol klubu idarəetmə sistemi', style: TextStyle(color: Colors.white70)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Form(
              key: key,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Daxil ol', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: C.navy)),
                const SizedBox(height: 16),
                FaField('E-poçt', controller: email, keyboard: TextInputType.emailAddress, icon: Icons.mail_outline, validator: (v) => (v == null || !v.contains('@')) ? 'Düzgün e-poçt daxil edin' : null),
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Parol', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: pass,
                      obscureText: hide,
                      validator: (v) => (v == null || v.length < 4) ? 'Parol çox qısadır' : null,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.lock_outline, color: C.navy),
                        suffixIcon: IconButton(icon: Icon(hide ? Icons.visibility_off_outlined : Icons.visibility_outlined), onPressed: () => setState(() => hide = !hide)),
                      ),
                    ),
                  ]),
                ),
                Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => push(context, const ForgotPasswordScreen()), child: const Text('Parolu unutdum?', style: TextStyle(color: C.red, fontWeight: FontWeight.w700)))),
                const SizedBox(height: 4),
                loading
                    ? const Center(child: CircularProgressIndicator(color: C.red))
                    : Btn('Daxil ol', onPressed: () {
                        if (key.currentState!.validate()) _login(_roleOf(email.text));
                      }),
                const SizedBox(height: 10),
                Btn('Futbolçu qeydiyyatı', outlined: true, icon: Icons.person_add_alt, onPressed: () => push(context, const RegisterScreen())),
                const SizedBox(height: 24),
                const Row(children: [
                  Expanded(child: Divider()),
                  Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Text('Demo giriş', style: TextStyle(color: C.muted))),
                  Expanded(child: Divider()),
                ]),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final r in Role.values) ActionChip(label: Text(roleLabel(r)), avatar: const Icon(Icons.bolt, size: 18, color: C.red), onPressed: loading ? null : () => _login(r)),
                ]),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final key = GlobalKey<FormState>();
  final email = TextEditingController();
  bool sent = false;

  @override
  Widget build(BuildContext context) {
    return FaScaffold(
      title: 'Parolu sıfırla',
      body: Form(
        key: key,
        child: ListView(padding: const EdgeInsets.all(20), children: [
          if (!sent) ...[
            const Text('E-poçt ünvanınızı daxil edin, sıfırlama bağlantısı göndərəcəyik.', style: TextStyle(color: C.muted, fontSize: 15)),
            const SizedBox(height: 18),
            FaField('E-poçt', controller: email, keyboard: TextInputType.emailAddress, icon: Icons.mail_outline, validator: (v) => (v == null || !v.contains('@')) ? 'Düzgün e-poçt daxil edin' : null),
            Btn('Bağlantı göndər', onPressed: () {
              if (key.currentState!.validate()) setState(() => sent = true);
            }),
          ] else ...[
            const SizedBox(height: 30),
            const Icon(Icons.mark_email_read_outlined, size: 80, color: C.green),
            const SizedBox(height: 14),
            const Text('E-poçt göndərildi', textAlign: TextAlign.center, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text('${email.text} ünvanına təlimat göndərildi.', textAlign: TextAlign.center, style: const TextStyle(color: C.muted)),
            const SizedBox(height: 24),
            Btn('Kodu daxil et', onPressed: () => push(context, const ResetPasswordScreen())),
          ],
        ]),
      ),
    );
  }
}

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});
  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final key = GlobalKey<FormState>();
  final token = TextEditingController();
  final p1 = TextEditingController();
  final p2 = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return FaScaffold(
      title: 'Yeni parol',
      body: Form(
        key: key,
        child: ListView(padding: const EdgeInsets.all(20), children: [
          FaField('Təsdiq kodu', controller: token, icon: Icons.vpn_key_outlined),
          FaField('Yeni parol', controller: p1, obscure: true, icon: Icons.lock_outline, validator: (v) => (v == null || v.length < 6) ? 'Ən azı 6 simvol' : null),
          FaField('Parolu təkrarla', controller: p2, obscure: true, icon: Icons.lock_outline, validator: (v) => v != p1.text ? 'Parollar uyğun gəlmir' : null),
          Btn('Parolu yenilə', onPressed: () {
            if (!key.currentState!.validate()) return;
            pushReplaceAll(context, const LoginScreen());
          }),
        ]),
      ),
    );
  }
}

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});
  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final key = GlobalKey<FormState>();
  final cur = TextEditingController();
  final p1 = TextEditingController();
  final p2 = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return FaScaffold(
      title: 'Parolu dəyiş',
      body: Form(
        key: key,
        child: ListView(padding: const EdgeInsets.all(20), children: [
          FaField('Cari parol', controller: cur, obscure: true, icon: Icons.lock_outline),
          FaField('Yeni parol', controller: p1, obscure: true, icon: Icons.lock_outline, validator: (v) => (v == null || v.length < 6) ? 'Ən azı 6 simvol' : null),
          FaField('Yeni parolu təkrarla', controller: p2, obscure: true, icon: Icons.lock_outline, validator: (v) => v != p1.text ? 'Parollar uyğun gəlmir' : null),
          Btn('Yadda saxla', onPressed: () {
            if (!key.currentState!.validate()) return;
            Navigator.pop(context);
            snack(context, 'Parol dəyişdirildi');
          }),
        ]),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final k1 = GlobalKey<FormState>();
  final k2 = GlobalKey<FormState>();
  int step = 0;
  final idNo = TextEditingController();
  final first = TextEditingController();
  final last = TextEditingController();
  final father = TextEditingController();
  final place = TextEditingController();
  final height = TextEditingController();
  final weight = TextEditingController();
  final phone = TextEditingController();
  final phone2 = TextEditingController();
  final email = TextEditingController();
  final address = TextEditingController();
  final pass = TextEditingController();
  final pass2 = TextEditingController();
  DateTime? birthday;
  String? citizenship;
  String? region;
  String lang = 'az';
  final Map<String, String?> files = {'Şəkil': null, 'Doğum şəhadətnaməsi': null, 'Sağlamlıq kağızı': null};

  @override
  Widget build(BuildContext context) {
    return FaScaffold(
      title: 'Futbolçu qeydiyyatı',
      subtitle: step == 0 ? '1 / 2 · Şəxsi məlumatlar' : '2 / 2 · Əlaqə məlumatları',
      body: step == 0 ? _step1() : _step2(),
    );
  }

  Widget _step1() {
    final icons = [Icons.photo_camera_outlined, Icons.workspace_premium_outlined, Icons.note_add_outlined];
    final keys = files.keys.toList();
    return Form(
      key: k1,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        Row(children: [
          for (var i = 0; i < 3; i++)
            Expanded(
              child: GestureDetector(
                onTap: () async {
                  final f = await pickFileSheet(context);
                  if (f != null) setState(() => files[keys[i]] = f);
                },
                child: Container(
                  height: 100,
                  margin: EdgeInsets.only(right: i < 2 ? 8 : 0),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: files[keys[i]] != null ? C.green.withOpacity(0.1) : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: files[keys[i]] != null ? C.green : C.border)),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(files[keys[i]] != null ? Icons.check_circle : icons[i], size: 30, color: files[keys[i]] != null ? C.green : C.navy),
                    const SizedBox(height: 6),
                    Text(files[keys[i]] != null ? 'Əlavə edildi' : '${keys[i]} əlavə et', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
            ),
        ]),
        const SizedBox(height: 16),
        FaField('Şəxsi nömrə', controller: idNo, keyboard: TextInputType.number, icon: Icons.badge_outlined),
        FaField('Ad', controller: first, icon: Icons.person_outline),
        FaField('Soyad', controller: last, icon: Icons.person_outline),
        FaField('Atasının adı', controller: father, icon: Icons.person_outline),
        Row(children: [
          Expanded(child: PickBox('Doğum tarixi', birthday == null ? '' : fmtDate(birthday!), Icons.calendar_today_outlined, () async {
            final d = await pickDate(context, birthday ?? DateTime(2015, 1, 1), last: DateTime.now());
            if (d != null) setState(() => birthday = d);
          })),
          const SizedBox(width: 10),
          Expanded(child: FaDropdown<String>('Vətəndaşlıq', value: citizenship, icon: Icons.flag_outlined, items: [for (final c in const ['Gürcüstan', 'Azərbaycan', 'Digər']) DropdownMenuItem(value: c, child: Text(c))], onChanged: (v) => setState(() => citizenship = v))),
        ]),
        FaField('Doğulduğu yer', controller: place, icon: Icons.place_outlined),
        Row(children: [
          Expanded(child: FaField('Boy (sm)', controller: height, keyboard: TextInputType.number, icon: Icons.height)),
          const SizedBox(width: 10),
          Expanded(child: FaField('Çəki (kq)', controller: weight, keyboard: TextInputType.number, icon: Icons.monitor_weight_outlined)),
        ]),
        Btn('Davam et', onPressed: () {
          if (!k1.currentState!.validate()) return;
          if (birthday == null) {
            snack(context, 'Doğum tarixini seçin');
            return;
          }
          setState(() => step = 1);
        }),
      ]),
    );
  }

  Widget _step2() {
    return Form(
      key: k2,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        FaField('Əsas mobil nömrə', controller: phone, keyboard: TextInputType.phone, prefixText: '🇬🇪 +995  ', icon: Icons.phone_outlined),
        FaField('Əlavə mobil nömrə', controller: phone2, keyboard: TextInputType.phone, prefixText: '🇬🇪 +995  ', icon: Icons.phone_outlined, required: false),
        FaField('E-poçt', controller: email, keyboard: TextInputType.emailAddress, icon: Icons.mail_outline, validator: (v) => (v == null || !v.contains('@')) ? 'Düzgün e-poçt daxil edin' : null),
        FaDropdown<String>('Rayon/kənd', value: region, icon: Icons.place_outlined, hint: 'Kəndi seçin', items: [for (final c in const ['Qardabani', 'Marneuli', 'Rustavi', 'Tbilisi', 'Bolnisi']) DropdownMenuItem(value: c, child: Text(c))], onChanged: (v) => setState(() => region = v)),
        FaField('Ünvan', controller: address, maxLines: 3, icon: Icons.home_outlined),
        FaField('Parol', controller: pass, obscure: true, icon: Icons.lock_outline, validator: (v) => (v == null || v.length < 6) ? 'Ən azı 6 simvol' : null),
        FaField('Parolu təkrarla', controller: pass2, obscure: true, icon: Icons.lock_outline, validator: (v) => v != pass.text ? 'Parollar uyğun gəlmir' : null),
        const Text('Dil', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Seg(const ['Azərbaycanca', 'ქართული'], lang == 'az' ? 0 : 1, (v) => setState(() => lang = v == 0 ? 'az' : 'ka')),
        const SizedBox(height: 22),
        Btn('Qeydiyyatı tamamla', onPressed: () async {
          if (!k2.currentState!.validate()) return;
          await showDialog(
            context: context,
            barrierDismissible: false,
            builder: (c) => AlertDialog(
              icon: const Icon(Icons.check_circle, color: C.green, size: 56),
              title: const Text('Qeydiyyat tamamlandı'),
              content: const Text('Hesabınız yaradıldı. Direktor sizi komandaya təyin edəndən sonra bütün funksiyalar aktiv olacaq.'),
              actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Davam et'))],
            ),
          );
          if (mounted) pushReplaceAll(context, const LoginScreen());
        }),
        const SizedBox(height: 10),
        Btn('Geri', outlined: true, icon: Icons.arrow_back, onPressed: () => setState(() => step = 0)),
      ]),
    );
  }
}
