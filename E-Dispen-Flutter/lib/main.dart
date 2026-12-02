import 'dart:async';
import 'dart:io' show Platform, Process;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'models/edispen_models.dart';
import 'screens/guru_mapel_screen.dart';
import 'screens/guru_piket_screen.dart';
import 'screens/login_screen.dart';
import 'screens/siswa_screen.dart';
import 'screens/wali_kelas_screen.dart';
import 'services/edispen_api_client.dart';
import 'state/edispen_controller.dart';
import 'theme/edispen_theme.dart';
import 'widgets/common_widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EDispenApp());
}

class EDispenApp extends StatefulWidget {
  const EDispenApp({super.key});

  @override
  State<EDispenApp> createState() => _EDispenAppState();
}

class _EDispenAppState extends State<EDispenApp> {
  final EDispenController _controller = EDispenController();
  final GlobalKey<ScaffoldMessengerState> _messengerKey = GlobalKey<ScaffoldMessengerState>();
  bool _splashMinElapsed = false;
  Timer? _splashTimer;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerChanged);
    _splashTimer = Timer(const Duration(milliseconds: 1450), () {
      if (mounted) {
        setState(() => _splashMinElapsed = true);
      }
    });
  }

  void _onControllerChanged() {
    final toast = _controller.pendingToast;
    if (toast != null) {
      _controller.consumeToast();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _messengerKey.currentState
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(toast.message),
              backgroundColor:
                  toast.isError ? EDispenColors.rejectedText : EDispenColors.textDark,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          );
      });
    }
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'E-DISPEN',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messengerKey,
      theme: buildEDispenTheme(),
      home: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final bootstrap = _controller.bootstrap;
          final user = bootstrap?.user;
          final showSplash = !_splashMinElapsed || _controller.isInitialLoading;

          Widget activeScreen;
          if (showSplash) {
            activeScreen = const _SplashScreen(key: ValueKey('splash'));
          } else if (_controller.initialLoadError != null && bootstrap == null) {
            activeScreen = _ConnectionErrorScreen(
              key: const ValueKey('error'),
              message: _controller.initialLoadError ?? 'Koneksi bermasalah.',
              controller: _controller,
            );
          } else if (bootstrap == null || !bootstrap.authenticated || user == null) {
            activeScreen = _AppShellWithStatusBar(
              key: const ValueKey('auth'),
              child: Scaffold(
                body: LoginScreen(
                  controller: _controller,
                  classes: bootstrap?.classes ?? const [],
                ),
              ),
            );
          } else {
            final role = AppRole.fromKey(user.role);
            final dashboardScreen = switch (role) {
              AppRole.siswa => SiswaScreen(
                  user: user,
                  dashboard: SiswaDashboardDto.fromJson(bootstrap.dashboard),
                  unreadCount: bootstrap.unreadCount,
                  controller: _controller,
                ),
              AppRole.guruPiket => GuruPiketScreen(
                  user: user,
                  dashboard: PiketDashboardDto.fromJson(bootstrap.dashboard),
                  unreadCount: bootstrap.unreadCount,
                  controller: _controller,
                ),
              AppRole.guruMapel => GuruMapelScreen(
                  user: user,
                  dashboard: GuruMapelDashboardDto.fromJson(bootstrap.dashboard),
                  unreadCount: bootstrap.unreadCount,
                  controller: _controller,
                ),
              AppRole.waliKelas => WaliKelasScreen(
                  user: user,
                  dashboard: WaliDashboardDto.fromJson(bootstrap.dashboard),
                  unreadCount: bootstrap.unreadCount,
                  controller: _controller,
                ),
            };
            activeScreen = _AppShellWithStatusBar(
              key: ValueKey('dash-${user.id}-${user.role}'),
              child: dashboardScreen,
            );
          }

          return _DesktopResponsiveShell(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 360),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: activeScreen,
            ),
          );
        },
      ),
    );
  }
}

class _DesktopResponsiveShell extends StatelessWidget {
  const _DesktopResponsiveShell({required this.child});

  final Widget child;

  void _openExternalUrl(String url) {
    if (!kIsWeb && Platform.isWindows) {
      Process.start('cmd', ['/c', 'start', '', url], runInShell: false);
    } else if (!kIsWeb && Platform.isMacOS) {
      Process.start('open', [url]);
    } else if (!kIsWeb && Platform.isLinux) {
      Process.start('xdg-open', [url]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 620) {
          return child;
        }

        final showSidebar = constraints.maxWidth >= 900;
        final serverUrl = EDispenApiClient.baseUrl;
        final adminUrl = '$serverUrl/admin';
        final maxFrameHeight = (constraints.maxHeight - 36).clamp(540.0, 860.0);

        return Material(
          color: Colors.transparent,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFF1F5F9), Color(0xFFFFF5F5)],
              ),
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (showSidebar) ...[
                      SizedBox(
                        width: 310,
                        child: Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: EDispenColors.surface,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: EDispenColors.borderSubtle),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0F172A).withValues(alpha: 0.06),
                                blurRadius: 28,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const EDispenLogoEmblem(width: 48, height: 28),
                                  const SizedBox(width: 10),
                                  const Text.rich(
                                    TextSpan(
                                      text: 'E-',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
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
                                ],
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: EDispenColors.roseTint,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Text(
                                  'DESKTOP MODE · TERHUBUNG LIVE',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: EDispenColors.crimson,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Aplikasi dispensasi siswa SMK Telkom untuk versi Desktop & Mobile, tersinkron langsung dengan Website Admin Dashboard.',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  height: 1.5,
                                  color: EDispenColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: EDispenColors.borderSubtle),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Server Aktif',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: EDispenColors.textMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      serverUrl,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: EDispenColors.textDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                height: 42,
                                child: FilledButton.icon(
                                  onPressed: () => _openExternalUrl(adminUrl),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: EDispenColors.crimson,
                                    shape: const StadiumBorder(),
                                  ),
                                  icon: const Icon(Icons.admin_panel_settings_outlined, size: 18),
                                  label: const Text(
                                    'Buka Admin Dashboard',
                                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                height: 40,
                                child: OutlinedButton.icon(
                                  onPressed: () => _openExternalUrl(serverUrl),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: EDispenColors.crimson,
                                    side: const BorderSide(color: EDispenColors.roseBorder),
                                    shape: const StadiumBorder(),
                                  ),
                                  icon: const Icon(Icons.public_rounded, size: 17),
                                  label: const Text(
                                    'Buka Portal Web',
                                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 24),
                    ],
                    Container(
                      width: 430,
                      height: maxFrameHeight,
                      decoration: BoxDecoration(
                        color: EDispenColors.background,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: EDispenColors.borderSubtle, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF0F172A).withValues(alpha: 0.14),
                            blurRadius: 36,
                            offset: const Offset(0, 16),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: child,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AppShellWithStatusBar extends StatelessWidget {
  const _AppShellWithStatusBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Column(
        children: [
          const TelkomRedStatusBar(),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashScreen extends StatefulWidget {
  const _SplashScreen({super.key});

  @override
  State<_SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<_SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _dotsCtrl;

  @override
  void initState() {
    super.initState();
    _dotsCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
  }

  @override
  void dispose() {
    _dotsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFFF5F5),
                Colors.white,
                Color(0xFFFFF5F5),
              ],
              stops: [0.0, 0.5, 1.0],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
              child: Column(
                children: [
                  const Spacer(),
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [EDispenColors.crimson, EDispenColors.crimsonDark],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFF94A3B8), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: EDispenColors.crimson.withValues(alpha: 0.16),
                          blurRadius: 28,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const EDispenLogoEmblem(
                      width: 64,
                      height: 36,
                      primaryColor: Colors.white,
                      secondaryColor: Color(0xFFE5E7EB),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'E-DISPEN',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: EDispenColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Sistem Dispensasi Siswa Digital',
                    style: TextStyle(fontSize: 13, color: EDispenColors.textMuted),
                  ),
                  const Spacer(),
                  _SplashDotsPulse(animation: _dotsCtrl),
                  const SizedBox(height: 18),
                  const Text(
                    'MOBILE & DESKTOP APP',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2.2,
                      color: EDispenColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'v 3.0',
                    style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SplashDotsPulse extends StatelessWidget {
  const _SplashDotsPulse({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (index) {
            final phase = (animation.value - (index * 0.16)) % 1.0;
            final distance = (phase - 0.4).abs();
            final strength = (1.0 - (distance / 0.4)).clamp(0.0, 1.0);
            final scale = 0.82 + (0.28 * strength);
            final opacity = 0.35 + (0.65 * strength);

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.5),
              child: Transform.scale(
                scale: scale,
                child: Opacity(
                  opacity: opacity,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: Color(0xFFDC2626),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

class _ConnectionErrorScreen extends StatelessWidget {
  const _ConnectionErrorScreen({
    super.key,
    required this.message,
    required this.controller,
  });

  final String message;
  final EDispenController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: EDispenColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: EDispenColors.borderSubtle),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Koneksi Terputus',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: EDispenColors.textDark,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: EDispenColors.textMuted),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: controller.initialize,
                    style: FilledButton.styleFrom(backgroundColor: EDispenColors.crimson),
                    child: const Text(
                      'Coba Hubungkan Lagi',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => showServerConfigDialog(context, controller: controller),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: EDispenColors.crimson,
                      side: const BorderSide(color: EDispenColors.roseBorder),
                    ),
                    icon: const Icon(Icons.dns_outlined, size: 17),
                    label: const Text(
                      'Ganti Alamat Server (Wi-Fi / Vercel)',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
