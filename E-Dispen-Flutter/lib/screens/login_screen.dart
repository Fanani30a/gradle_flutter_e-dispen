import 'package:material_ui/material_ui.dart';

import '../models/edispen_models.dart';
import '../state/edispen_controller.dart';
import '../theme/edispen_theme.dart';
import '../widgets/common_widgets.dart';

enum _AuthStep { role, login, register, registerSuccess }

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.controller,
    required this.classes,
  });

  final EDispenController controller;
  final List<SchoolClassDto> classes;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _identifierCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  final _regNameCtrl = TextEditingController();
  final _regEmailCtrl = TextEditingController();
  final _regIdentityCtrl = TextEditingController();
  final _regSubjectCtrl = TextEditingController();
  final _regPasswordCtrl = TextEditingController();

  _AuthStep _step = _AuthStep.role;
  bool _showPassword = false;
  bool _showRegPassword = false;
  int? _selectedClassId;
  AppRole? _activeLoginRole;

  @override
  void initState() {
    super.initState();
    if (widget.classes.isNotEmpty) {
      _selectedClassId = widget.classes.first.id;
    }
  }

  @override
  void didUpdateWidget(covariant LoginScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final recentEmail = widget.controller.recentRegisteredEmail;
    if (recentEmail != null && recentEmail.isNotEmpty) {
      _identifierCtrl.text = recentEmail;
      _passwordCtrl.clear();
      widget.controller.consumeRegisteredEmail();
    }
    if (_selectedClassId == null && widget.classes.isNotEmpty) {
      _selectedClassId = widget.classes.first.id;
    }
  }

  @override
  void dispose() {
    _identifierCtrl.dispose();
    _passwordCtrl.dispose();
    _regNameCtrl.dispose();
    _regEmailCtrl.dispose();
    _regIdentityCtrl.dispose();
    _regSubjectCtrl.dispose();
    _regPasswordCtrl.dispose();
    super.dispose();
  }

  void _goToLoginStep(AppRole role) {
    if (_activeLoginRole != role) {
      _identifierCtrl.clear();
      _passwordCtrl.clear();
      _activeLoginRole = role;
    }
    setState(() => _step = _AuthStep.login);
  }

  void _goToRoleStep() {
    _passwordCtrl.clear();
    setState(() => _step = _AuthStep.role);
  }

  void _openRegisterStep() {
    final typed = _identifierCtrl.text.trim();
    if (typed.contains('@')) {
      _regEmailCtrl.text = typed;
      _regIdentityCtrl.clear();
    } else if (typed.isNotEmpty) {
      _regEmailCtrl.clear();
      _regIdentityCtrl.text = typed;
    }
    setState(() => _step = _AuthStep.register);
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final selectedRole = ctrl.selectedLoginRole;
    final classId = _selectedClassId ?? widget.classes.firstOrNull?.id;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFDECEC),
            Color(0xFFF8FAFC),
            EDispenColors.background,
          ],
          stops: [0.0, 0.38, 1.0],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 52,
              ),
              child: Column(
                mainAxisAlignment: _step == _AuthStep.registerSuccess
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                children: [
                  if (_step != _AuthStep.registerSuccess) ...[
                    _BrandHeader(
                      title: switch (_step) {
                        _AuthStep.role => 'Selamat Datang!',
                        _AuthStep.login => 'Login ${selectedRole.title}',
                        _AuthStep.register => 'Buat Akun',
                        _AuthStep.registerSuccess => '',
                      },
                      subtitle: switch (_step) {
                        _AuthStep.role => 'Silakan pilih jenis akun untuk melanjutkan',
                        _AuthStep.login => selectedRole == AppRole.siswa
                            ? 'Masuk memakai NIS kelas XI PPLG 4 (atau email) & kata sandi'
                            : 'Gunakan email sekolah atau NIP beserta kata sandi akun Anda',
                        _AuthStep.register => 'Lengkapi data untuk akun ${selectedRole.title}',
                        _AuthStep.registerSuccess => '',
                      },
                    ),
                    const SizedBox(height: 22),
                  ],
                  switch (_step) {
                    _AuthStep.role => _buildRoleStep(ctrl, selectedRole),
                    _AuthStep.login => _buildLoginStep(ctrl, selectedRole),
                    _AuthStep.register => _buildRegisterStep(ctrl, selectedRole, classId),
                    _AuthStep.registerSuccess => _buildRegisterSuccessStep(),
                  },
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRoleStep(EDispenController ctrl, AppRole selectedRole) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _RoleCard(
                role: AppRole.siswa,
                icon: Icons.school_rounded,
                selected: selectedRole == AppRole.siswa,
                onTap: () => ctrl.selectLoginRole(AppRole.siswa),
                onDoubleTap: () {
                  ctrl.selectLoginRole(AppRole.siswa);
                  _goToLoginStep(AppRole.siswa);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _RoleCard(
                role: AppRole.guruMapel,
                icon: Icons.menu_book_rounded,
                selected: selectedRole == AppRole.guruMapel,
                onTap: () => ctrl.selectLoginRole(AppRole.guruMapel),
                onDoubleTap: () {
                  ctrl.selectLoginRole(AppRole.guruMapel);
                  _goToLoginStep(AppRole.guruMapel);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _RoleCard(
                role: AppRole.guruPiket,
                icon: Icons.assignment_turned_in_rounded,
                selected: selectedRole == AppRole.guruPiket,
                onTap: () => ctrl.selectLoginRole(AppRole.guruPiket),
                onDoubleTap: () {
                  ctrl.selectLoginRole(AppRole.guruPiket);
                  _goToLoginStep(AppRole.guruPiket);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _RoleCard(
                role: AppRole.waliKelas,
                icon: Icons.groups_rounded,
                selected: selectedRole == AppRole.waliKelas,
                onTap: () => ctrl.selectLoginRole(AppRole.waliKelas),
                onDoubleTap: () {
                  ctrl.selectLoginRole(AppRole.waliKelas);
                  _goToLoginStep(AppRole.waliKelas);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        _PrimaryPillButton(
          label: 'Berikutnya',
          trailingIcon: Icons.chevron_right_rounded,
          onPressed: () => _goToLoginStep(selectedRole),
        ),
        const SizedBox(height: 14),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.info, size: 15, color: EDispenColors.textMuted),
            SizedBox(width: 6),
            Flexible(
              child: Text(
                'Pilih salah satu role untuk melanjutkan proses login.',
                style: TextStyle(fontSize: 11.5, color: EDispenColors.textMuted),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        TextButton.icon(
          onPressed: () => showPrivacyInfoDialog(context),
          icon: const Icon(Icons.privacy_tip_outlined, size: 15, color: EDispenColors.textMuted),
          label: const Text(
            'Privasi & Keamanan Data Sekolah',
            style: TextStyle(fontSize: 11.5, color: EDispenColors.textMuted),
          ),
        ),
        TextButton.icon(
          onPressed: () => showServerConfigDialog(context, controller: ctrl),
          icon: const Icon(Icons.dns_outlined, size: 14, color: EDispenColors.textMuted),
          label: Text(
            'Server: ${ctrl.currentServerUrl} · Ubah',
            style: const TextStyle(fontSize: 11, color: EDispenColors.textMuted),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginStep(EDispenController ctrl, AppRole selectedRole) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: EDispenColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: EDispenColors.borderSubtle),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.045),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: EDispenColors.roseSoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: EDispenColors.roseBorder),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: EDispenColors.crimson,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          text: 'Role: ',
                          style: const TextStyle(fontSize: 13, color: EDispenColors.textDark),
                          children: [
                            TextSpan(
                              text: selectedRole.title,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: _goToRoleStep,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                        child: Text(
                          'Ubah',
                          style: TextStyle(
                            color: EDispenColors.crimson,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                            decorationColor: EDispenColors.crimson,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                selectedRole == AppRole.siswa ? 'NIS / Email Sekolah' : 'Email Sekolah / NIP',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: EDispenColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _identifierCtrl,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  hintText: selectedRole == AppRole.siswa
                      ? 'Masukkan NIS (cth: 541251004) atau Email'
                      : 'Masukkan Email Sekolah atau NIP',
                  hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Kata Sandi',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: EDispenColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _passwordCtrl,
                obscureText: !_showPassword,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) {
                  if (!ctrl.isSubmitting) {
                    ctrl.login(selectedRole, _identifierCtrl.text, _passwordCtrl.text);
                  }
                },
                decoration: InputDecoration(
                  hintText: 'Masukkan kata sandi',
                  hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _showPassword = !_showPassword),
                    icon: Icon(
                      _showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: EDispenColors.textMuted,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'Belum punya akun? ',
                      style: TextStyle(fontSize: 12.5, color: EDispenColors.textMuted),
                    ),
                    GestureDetector(
                      onTap: _openRegisterStep,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        child: Text(
                          'Buat akun',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: EDispenColors.crimson,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _PrimaryPillButton(
                label: 'Masuk Sekarang',
                isLoading: ctrl.isSubmitting,
                onPressed: ctrl.isSubmitting
                    ? null
                    : () => ctrl.login(
                          selectedRole,
                          _identifierCtrl.text,
                          _passwordCtrl.text,
                        ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                decoration: BoxDecoration(
                  color: EDispenColors.inputBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Akun Demo Seeder',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: EDispenColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${selectedRole.demoIdentifier} / ${selectedRole.demoPassword}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: EDispenColors.textMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: ctrl.isSubmitting
                          ? null
                          : () {
                              _identifierCtrl.text = selectedRole.demoIdentifier;
                              _passwordCtrl.text = selectedRole.demoPassword;
                            },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: EDispenColors.roseBorder),
                        backgroundColor: EDispenColors.roseSoft,
                        foregroundColor: EDispenColors.crimsonDark,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        minimumSize: Size.zero,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text(
                        'Isi Demo',
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        TextButton.icon(
          onPressed: _goToRoleStep,
          icon: const Icon(Icons.chevron_left_rounded, size: 18, color: EDispenColors.textMuted),
          label: const Text(
            'Kembali ke Pilihan Role',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: EDispenColors.textMuted,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterStep(
    EDispenController ctrl,
    AppRole selectedRole,
    int? classId,
  ) {
    final needsClass = selectedRole == AppRole.siswa || selectedRole == AppRole.waliKelas;

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
          decoration: BoxDecoration(
            color: EDispenColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: EDispenColors.borderSubtle),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.045),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SignupField(
                label: 'Email Sekolah',
                controller: _regEmailCtrl,
                icon: Icons.email_outlined,
                hint: 'nama@sekolah.sch.id',
                keyboardType: TextInputType.emailAddress,
              ),
              _SignupField(
                label: 'NIS / NIP',
                controller: _regIdentityCtrl,
                icon: Icons.badge_outlined,
                hint: 'Masukkan NIS atau NIP',
                keyboardType: TextInputType.number,
              ),
              _SignupField(
                label: 'Nama Lengkap',
                controller: _regNameCtrl,
                icon: Icons.person_outline_rounded,
                hint: 'Masukkan nama lengkap',
              ),
              if (needsClass && widget.classes.isNotEmpty) ...[
                const Text(
                  'Kelas',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: EDispenColors.textDark,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<int>(
                  initialValue: classId,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.school_outlined, color: EDispenColors.textMuted),
                  ),
                  items: widget.classes
                      .map(
                        (c) => DropdownMenuItem<int>(
                          value: c.id,
                          child: Text('${c.name}${c.major != null ? ' (${c.major})' : ''}'),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => _selectedClassId = val),
                ),
                const SizedBox(height: 14),
              ],
              if (selectedRole == AppRole.guruMapel)
                _SignupField(
                  label: 'Mata Pelajaran',
                  controller: _regSubjectCtrl,
                  icon: Icons.menu_book_outlined,
                  hint: 'Contoh: Pemrograman Web',
                ),
              const Text(
                'Buat Kata Sandi',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: EDispenColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _regPasswordCtrl,
                obscureText: !_showRegPassword,
                decoration: InputDecoration(
                  hintText: 'Minimal 8 karakter',
                  hintStyle: const TextStyle(fontSize: 13.5, color: Color(0xFF94A3B8)),
                  prefixIcon: const Icon(Icons.lock_outline_rounded, color: EDispenColors.textMuted),
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _showRegPassword = !_showRegPassword),
                    icon: Icon(
                      _showRegPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: EDispenColors.textMuted,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              _PrimaryPillButton(
                label: 'Daftar Sekarang',
                isLoading: ctrl.isSubmitting,
                onPressed: ctrl.isSubmitting
                    ? null
                    : () async {
                        final ok = await ctrl.register(
                          role: selectedRole,
                          name: _regNameCtrl.text,
                          email: _regEmailCtrl.text,
                          identityNumber: _regIdentityCtrl.text,
                          password: _regPasswordCtrl.text,
                          schoolClassId: needsClass ? classId : null,
                          subjectName:
                              selectedRole == AppRole.guruMapel ? _regSubjectCtrl.text : null,
                        );
                        if (ok && mounted) {
                          _regNameCtrl.clear();
                          _regIdentityCtrl.clear();
                          _regSubjectCtrl.clear();
                          _regPasswordCtrl.clear();
                          setState(() => _step = _AuthStep.registerSuccess);
                        }
                      },
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () => setState(() => _step = _AuthStep.login),
          icon: const Icon(Icons.chevron_left_rounded, size: 18, color: EDispenColors.textMuted),
          label: const Text(
            'Kembali ke Login',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: EDispenColors.textMuted,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterSuccessStep() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 36, 22, 24),
      decoration: BoxDecoration(
        color: EDispenColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: EDispenColors.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.045),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: Color(0xFFDCFCE7),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Color(0xFF16A34A),
              size: 36,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Buat Akun Selesai',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: EDispenColors.textDark,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Akun Anda berhasil disimpan ke database. Silakan login untuk mulai menggunakan aplikasi.',
            style: TextStyle(
              fontSize: 13,
              height: 1.55,
              color: EDispenColors.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          _PrimaryPillButton(
            label: 'Login Sekarang',
            trailingIcon: Icons.chevron_right_rounded,
            onPressed: () => setState(() => _step = _AuthStep.login),
          ),
        ],
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const EDispenLogoEmblem(width: 88, height: 48),
        const SizedBox(height: 6),
        const Text.rich(
          TextSpan(
            text: 'E-',
            style: TextStyle(
              fontSize: 29,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              height: 1.1,
              color: EDispenColors.textDark,
            ),
            children: [
              TextSpan(
                text: 'DISPEN',
                style: TextStyle(color: EDispenColors.crimson),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w700,
            color: EDispenColors.textDark,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 13,
            color: EDispenColors.textMuted,
            height: 1.45,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.role,
    required this.icon,
    required this.selected,
    required this.onTap,
    required this.onDoubleTap,
  });

  final AppRole role;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onDoubleTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onDoubleTap: onDoubleTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        constraints: const BoxConstraints(minHeight: 162),
        padding: const EdgeInsets.fromLTRB(14, 18, 14, 15),
        decoration: BoxDecoration(
          color: selected ? EDispenColors.roseSoft : EDispenColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? EDispenColors.crimson : EDispenColors.borderSubtle,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? EDispenColors.crimson.withValues(alpha: 0.14)
                  : const Color(0xFF0F172A).withValues(alpha: 0.045),
              blurRadius: selected ? 24 : 16,
              offset: Offset(0, selected ? 8 : 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: selected ? EDispenColors.roseIconActive : EDispenColors.roseTint,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: EDispenColors.crimson,
                  size: 26,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        role.title,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: EDispenColors.textDark,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        role.subtitle,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: EDispenColors.textMuted,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                const Padding(
                  padding: EdgeInsets.only(bottom: 1),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: EDispenColors.crimson,
                    size: 18,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PrimaryPillButton extends StatelessWidget {
  const _PrimaryPillButton({
    required this.label,
    this.trailingIcon,
    this.isLoading = false,
    required this.onPressed,
  });

  final String label;
  final IconData? trailingIcon;
  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        boxShadow: onPressed == null
            ? null
            : [
                BoxShadow(
                  color: EDispenColors.crimson.withValues(alpha: 0.24),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: EDispenColors.crimson,
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (trailingIcon != null) ...[
                    const SizedBox(width: 6),
                    Icon(trailingIcon, size: 20),
                  ],
                ],
              ),
      ),
    );
  }
}

class _SignupField extends StatelessWidget {
  const _SignupField({
    required this.label,
    required this.controller,
    required this.icon,
    required this.hint,
    this.keyboardType,
  });

  final String label;
  final TextEditingController controller;
  final IconData icon;
  final String hint;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: EDispenColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(fontSize: 13.5, color: Color(0xFF94A3B8)),
              prefixIcon: Icon(icon, size: 18, color: EDispenColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}
