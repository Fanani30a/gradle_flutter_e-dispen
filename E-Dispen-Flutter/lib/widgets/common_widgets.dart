import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models/edispen_models.dart';
import '../services/edispen_api_client.dart';
import '../state/edispen_controller.dart';
import '../theme/edispen_theme.dart';

/// Strip header merah paling atas yang menampilkan status aplikasi seperti versi Web/PWA.
class TelkomRedStatusBar extends StatelessWidget {
  const TelkomRedStatusBar({
    super.key,
    this.versionLabel = 'v3.0 Flutter',
  });

  final String versionLabel;

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.paddingOf(context).top;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, topPad > 0 ? topPad + 6 : 10, 16, 10),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [EDispenColors.crimson, EDispenColors.crimsonBarEnd],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: EDispenColors.greenDot,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: EDispenColors.greenDot.withValues(alpha: 0.35),
                  blurRadius: 0,
                  spreadRadius: 3,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Telkom Schools E-Dispen Mobile',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                decoration: TextDecoration.none,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            versionLabel,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.92),
              fontSize: 12,
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }
}

/// Emblem logo vektor miring "ED" sesuai identitas E-DISPEN.
class EDispenLogoEmblem extends StatelessWidget {
  const EDispenLogoEmblem({
    super.key,
    this.width = 88,
    this.height = 48,
    this.primaryColor = EDispenColors.crimson,
    this.secondaryColor = const Color(0xFF9CA3AF),
  });

  final double width;
  final double height;
  final Color primaryColor;
  final Color secondaryColor;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: _EDispenLogoPainter(
        primaryColor: primaryColor,
        secondaryColor: secondaryColor,
      ),
    );
  }
}

class _EDispenLogoPainter extends CustomPainter {
  const _EDispenLogoPainter({
    required this.primaryColor,
    required this.secondaryColor,
  });

  final Color primaryColor;
  final Color secondaryColor;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 185.0;
    final sy = size.height / 100.0;

    final pathE = Path()
      ..moveTo(52 * sx, 10 * sy)
      ..lineTo(116 * sx, 10 * sy)
      ..lineTo(106 * sx, 28 * sy)
      ..lineTo(69 * sx, 28 * sy)
      ..lineTo(61 * sx, 42 * sy)
      ..lineTo(98 * sx, 42 * sy)
      ..lineTo(88 * sx, 60 * sy)
      ..lineTo(51 * sx, 60 * sy)
      ..lineTo(42 * sx, 76 * sy)
      ..lineTo(80 * sx, 76 * sy)
      ..lineTo(70 * sx, 94 * sy)
      ..lineTo(6 * sx, 94 * sy)
      ..lineTo(46 * sx, 21 * sy)
      ..cubicTo(49 * sx, 14 * sy, 54 * sx, 10 * sy, 62 * sx, 10 * sy)
      ..close();

    final pathD = Path()
      ..fillType = PathFillType.evenOdd
      ..moveTo(124 * sx, 10 * sy)
      ..lineTo(150 * sx, 10 * sy)
      ..cubicTo(173 * sx, 10 * sy, 183 * sx, 25 * sy, 177 * sx, 52 * sy)
      ..cubicTo(171 * sx, 79 * sy, 152 * sx, 94 * sy, 123 * sx, 94 * sy)
      ..lineTo(78 * sx, 94 * sy)
      ..close()
      ..moveTo(138 * sx, 29 * sy)
      ..lineTo(113 * sx, 75 * sy)
      ..lineTo(127 * sx, 75 * sy)
      ..cubicTo(142 * sx, 75 * sy, 152 * sx, 67 * sy, 156 * sx, 52 * sy)
      ..cubicTo(159 * sx, 37 * sy, 153 * sx, 29 * sy, 138 * sx, 29 * sy)
      ..close();

    canvas.drawPath(pathE, Paint()..color = primaryColor);
    canvas.drawPath(pathD, Paint()..color = secondaryColor);
  }

  @override
  bool shouldRepaint(covariant _EDispenLogoPainter oldDelegate) =>
      oldDelegate.primaryColor != primaryColor || oldDelegate.secondaryColor != secondaryColor;
}

class QuickMenuAction {
  const QuickMenuAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

class EDispenNavItem {
  const EDispenNavItem({
    required this.icon,
    this.activeIcon,
    required this.label,
    this.badgeCount = 0,
  });

  final IconData icon;
  final IconData? activeIcon;
  final String label;
  final int badgeCount;
}

class EDispenTopBar extends StatelessWidget implements PreferredSizeWidget {
  const EDispenTopBar({
    super.key,
    required this.user,
    required this.unreadCount,
    required this.isRefreshing,
    required this.controller,
    required this.onRefresh,
    required this.onOpenNotifications,
    required this.onOpenProfile,
    this.onOpenMenu,
    this.onGoHome,
    this.quickMenuActions = const [],
  });

  final UserDto user;
  final int unreadCount;
  final bool isRefreshing;
  final EDispenController controller;
  final VoidCallback onRefresh;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenProfile;
  final VoidCallback? onOpenMenu;
  final VoidCallback? onGoHome;
  final List<QuickMenuAction> quickMenuActions;

  @override
  Size get preferredSize => const Size.fromHeight(62);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: EDispenColors.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                InkWell(
                  onTap: onOpenMenu ??
                      () => showQuickMenuModal(
                            context,
                            user: user,
                            onGoHome: onGoHome,
                            extraActions: quickMenuActions,
                          ),
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: EDispenColors.crimson,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: EDispenColors.crimson.withValues(alpha: 0.24),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.menu_rounded, color: Colors.white, size: 19),
                  ),
                ),
                const SizedBox(width: 9),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: EDispenColors.crimson,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.assignment_turned_in_outlined,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 9),
                const Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: 'E-',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                        letterSpacing: -0.4,
                        color: EDispenColors.textDark,
                      ),
                      children: [
                        TextSpan(
                          text: 'DISPEN',
                          style: TextStyle(color: EDispenColors.crimson),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                InkWell(
                  onTap: onOpenNotifications,
                  customBorder: const CircleBorder(),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: EDispenColors.surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: EDispenColors.inputBorder),
                        ),
                        child: const Icon(
                          Icons.notifications_none_rounded,
                          size: 20,
                          color: EDispenColors.textDark,
                        ),
                      ),
                      if (unreadCount > 0)
                        Positioned(
                          top: -2,
                          right: -2,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                            decoration: const BoxDecoration(
                              color: EDispenColors.crimson,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              unreadCount > 9 ? '9+' : '$unreadCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 7),
                InkWell(
                  onTap: isRefreshing ? null : onRefresh,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: EDispenColors.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: EDispenColors.inputBorder),
                    ),
                    child: isRefreshing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: EDispenColors.crimson,
                            ),
                          )
                        : const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'ID',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: EDispenColors.textDark,
                                ),
                              ),
                              SizedBox(width: 2),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 16,
                                color: EDispenColors.textMuted,
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(width: 7),
                UserAvatarCircle(
                  name: user.name,
                  initials: user.initials,
                  avatarUrl: controller.resolveMediaUrl(user.avatarUrl),
                  imageHeaders: controller.imageHeaders,
                  size: 36,
                  onTap: onOpenProfile,
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEEF1F6)),
        ],
      ),
    );
  }
}

void showQuickMenuModal(
  BuildContext context, {
  required UserDto user,
  VoidCallback? onGoHome,
  List<QuickMenuAction> extraActions = const [],
}) {
  final portalLabel = switch (user.role) {
    'guru_mapel' => 'GURU MAPEL PORTAL',
    'guru_piket' => 'GURU PIKET PORTAL',
    'wali_kelas' => 'WALI KELAS PORTAL',
    _ => 'SISWA PORTAL',
  };

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: EDispenColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      bool showGuide = false;
      return StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: EDispenColors.inputBorder,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const EDispenLogoEmblem(width: 50, height: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text.rich(
                          TextSpan(
                            text: 'E-',
                            style: TextStyle(
                              fontSize: 18,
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
                        Text(
                          portalLabel,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                            color: EDispenColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (!showGuide) ...[
                _SettingsOptionTile(
                  icon: Icons.grid_view_rounded,
                  title: 'Dashboard',
                  subtitle: 'Kembali ke beranda utama',
                  onTap: () {
                    Navigator.of(ctx).pop();
                    onGoHome?.call();
                  },
                ),
                ...extraActions.map(
                  (action) => Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: _SettingsOptionTile(
                      icon: action.icon,
                      title: action.label,
                      subtitle: 'Buka menu ${action.label.toLowerCase()}',
                      onTap: () {
                        Navigator.of(ctx).pop();
                        action.onTap();
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _SettingsOptionTile(
                  icon: Icons.menu_book_outlined,
                  title: 'Panduan Penggunaan',
                  subtitle: 'Alur terhubung Siswa, Piket, Mapel & Wali Kelas',
                  onTap: () => setSheetState(() => showGuide = true),
                ),
              ] else ...[
                TextButton.icon(
                  onPressed: () => setSheetState(() => showGuide = false),
                  icon: const Icon(Icons.chevron_left_rounded, color: EDispenColors.crimson),
                  label: const Text(
                    'Kembali ke menu',
                    style: TextStyle(color: EDispenColors.crimson, fontWeight: FontWeight.w700),
                  ),
                ),
                const Text(
                  'Panduan Penggunaan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: EDispenColors.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '1. Siswa mengajukan dispensasi & melampirkan surat pendukung.\n'
                  '2. Guru Piket memutuskan (Setujui / Tolak) dan menerbitkan QR Code resmi.\n'
                  '3. Guru Mapel memindai QR Code siswa saat jam pelajaran berlangsung.\n'
                  '4. Wali Kelas memantau status siswa binaan dan mengunduh rekap laporan.',
                  style: TextStyle(fontSize: 13, height: 1.55, color: EDispenColors.textMuted),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

class EDispenFloatingBottomNav extends StatelessWidget {
  const EDispenFloatingBottomNav({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<EDispenNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    return Container(
      color: Colors.transparent,
      padding: EdgeInsets.fromLTRB(12, 4, 12, bottomPad > 0 ? bottomPad + 6 : 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: EDispenColors.surface,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: EDispenColors.borderSubtle),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.10),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: List.generate(items.length, (idx) {
            final item = items[idx];
            final active = idx == selectedIndex;
            return Expanded(
              child: GestureDetector(
                onTap: () => onSelected(idx),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
                  decoration: BoxDecoration(
                    color: active ? EDispenColors.roseTint : Colors.transparent,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Icon(
                            active ? (item.activeIcon ?? item.icon) : item.icon,
                            size: 20,
                            color: active ? EDispenColors.crimson : EDispenColors.textMuted,
                          ),
                          if (item.badgeCount > 0)
                            Positioned(
                              top: -4,
                              right: -8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                constraints: const BoxConstraints(minWidth: 15, minHeight: 15),
                                decoration: const BoxDecoration(
                                  color: EDispenColors.crimson,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  item.badgeCount > 9 ? '9+' : '${item.badgeCount}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                          color: active ? EDispenColors.crimson : EDispenColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class WebBreadcrumbRow extends StatelessWidget {
  const WebBreadcrumbRow({
    super.key,
    required this.activeTitle,
    required this.roleBadge,
    this.onGoHome,
  });

  final String activeTitle;
  final String roleBadge;
  final VoidCallback? onGoHome;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onGoHome,
                child: Text(
                  'Dashboard',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: onGoHome != null ? EDispenColors.textMuted : EDispenColors.textMuted,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  '›',
                  style: TextStyle(fontSize: 13, color: EDispenColors.textMuted),
                ),
              ),
              Text(
                activeTitle,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: EDispenColors.crimson,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: EDispenColors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: EDispenColors.borderSubtle),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              roleBadge,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: EDispenColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class WebHeroWelcomeBanner extends StatelessWidget {
  const WebHeroWelcomeBanner({
    super.key,
    required this.greeting,
    required this.name,
    required this.subtitle,
    this.ctaLabel,
    this.onCtaTap,
    this.footerMetaTitle,
    this.footerMetaSubtitle = 'SMK Telkom Purwokerto',
  });

  final String greeting;
  final String name;
  final String subtitle;
  final String? ctaLabel;
  final VoidCallback? onCtaTap;
  final String? footerMetaTitle;
  final String footerMetaSubtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [EDispenColors.crimson, EDispenColors.crimsonDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: EDispenColors.crimson.withValues(alpha: 0.24),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            greeting,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            name,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.45,
              color: Colors.white.withValues(alpha: 0.92),
            ),
          ),
          if (footerMetaTitle != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          footerMetaTitle!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 1),
                        Text(
                          footerMetaSubtitle,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.82),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (ctaLabel != null && onCtaTap != null) ...[
                    const SizedBox(width: 8),
                    _HeroWhitePillButton(label: ctaLabel!, onTap: onCtaTap!),
                  ],
                ],
              ),
            ),
          ] else if (ctaLabel != null && onCtaTap != null) ...[
            const SizedBox(height: 16),
            _HeroWhitePillButton(label: ctaLabel!, onTap: onCtaTap!),
          ],
        ],
      ),
    );
  }
}

class _HeroWhitePillButton extends StatelessWidget {
  const _HeroWhitePillButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: EDispenColors.crimson,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, size: 17, color: EDispenColors.crimson),
            ],
          ),
        ),
      ),
    );
  }
}

class WebActionMenuCard extends StatelessWidget {
  const WebActionMenuCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: EDispenColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: EDispenColors.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.045),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: EDispenColors.roseTint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: EDispenColors.crimson, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: EDispenColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(fontSize: 12, color: EDispenColors.textMuted),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: EDispenColors.crimson, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class WebPageHeaderCard extends StatelessWidget {
  const WebPageHeaderCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.solidRedIcon = false,
    this.onBack,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool solidRedIcon;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: EDispenColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: EDispenColors.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.045),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          if (onBack != null) ...[
            InkWell(
              onTap: onBack,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.chevron_left_rounded, color: EDispenColors.textDark),
              ),
            ),
            const SizedBox(width: 12),
          ] else ...[
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: solidRedIcon ? EDispenColors.crimson : EDispenColors.roseTint,
                borderRadius: solidRedIcon ? BorderRadius.circular(14) : BorderRadius.circular(999),
              ),
              child: Icon(
                icon,
                color: solidRedIcon ? Colors.white : EDispenColors.crimson,
                size: 23,
              ),
            ),
            const SizedBox(width: 14),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: EDispenColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: EDispenColors.textMuted,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class WebInfoBanner extends StatelessWidget {
  const WebInfoBanner({
    super.key,
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: EDispenColors.roseSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: EDispenColors.roseBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_rounded, color: EDispenColors.crimson, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title.isNotEmpty) ...[
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: EDispenColors.crimsonDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 12,
                    color: EDispenColors.crimsonDark,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class WebTintedStatTile extends StatelessWidget {
  const WebTintedStatTile({
    super.key,
    required this.value,
    required this.label,
    required this.backgroundColor,
    required this.valueColor,
    this.labelColor,
    this.inline = false,
  });

  final String value;
  final String label;
  final Color backgroundColor;
  final Color valueColor;
  final Color? labelColor;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: inline ? 14 : 10, vertical: inline ? 12 : 14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: inline
          ? Row(
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: valueColor,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: labelColor ?? valueColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            )
          : Column(
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: valueColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: labelColor ?? EDispenColors.textMuted,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
    );
  }
}

IconData categoryIconFor(String category) {
  return switch (category.toLowerCase()) {
    'lomba' => Icons.emoji_events_outlined,
    'organisasi' => Icons.groups_outlined,
    'sakit' => Icons.favorite_border_rounded,
    'keluarga' => Icons.home_outlined,
    _ => Icons.description_outlined,
  };
}

/// Kartu ringkasan riwayat ala web (`11 Disetujui [✓]` / `4 Ditolak [×]`).
class GrStatSummaryCard extends StatelessWidget {
  const GrStatSummaryCard({
    super.key,
    required this.count,
    required this.label,
    required this.approved,
  });

  final int count;
  final String label;
  final bool approved;

  @override
  Widget build(BuildContext context) {
    final bg = approved ? const Color(0xFFEBF9F0) : const Color(0xFFFEF2F2);
    final accent = approved ? const Color(0xFF16A34A) : EDispenColors.crimson;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Text(
            '$count',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: accent,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: accent,
              shape: BoxShape.circle,
            ),
            child: Icon(
              approved ? Icons.check_rounded : Icons.close_rounded,
              color: Colors.white,
              size: 16,
            ),
          ),
        ],
      ),
    );
  }
}

void showDispensationDetailSheet(
  BuildContext context, {
  required DispensationDto item,
  required EDispenController controller,
  VoidCallback? onShowQr,
  Widget? customActionFooter,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: EDispenColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: EDispenColors.inputBorder,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Detail Dispensasi',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: EDispenColors.textDark,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: EDispenColors.inputBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: EDispenColors.borderSubtle),
              ),
              child: Column(
                children: [
                  _DetailSheetRow('Nama Siswa', item.studentName),
                  _DetailSheetRow(
                    'Kelas & NIS',
                    '${item.className ?? '-'} • NIS ${item.studentIdentity ?? '-'}',
                  ),
                  _DetailSheetRow('Kategori', item.categoryLabel ?? item.title),
                  _DetailSheetRow('Keperluan', item.reason),
                  _DetailSheetRow(
                    'Tanggal & Waktu',
                    '${item.date ?? '-'}${item.timeRange != null && item.timeRange!.isNotEmpty ? ' • ${item.timeRange}' : ''}',
                  ),
                  _DetailSheetRow('Status', item.statusLabel ?? item.status),
                  if (item.qrToken != null && item.qrToken!.isNotEmpty)
                    _DetailSheetRow('Kode QR', item.qrToken!, isMono: true),
                  if (item.deciderName != null && item.deciderName!.isNotEmpty)
                    _DetailSheetRow(
                      'Keputusan Piket',
                      '${item.deciderName}${item.decidedAt != null ? ' (${item.decidedAt})' : ''}',
                    ),
                  if (item.rejectReason != null && item.rejectReason!.isNotEmpty)
                    _DetailSheetRow('Alasan Penolakan', item.rejectReason!)
                  else if (item.decisionNote != null && item.decisionNote!.isNotEmpty)
                    _DetailSheetRow('Catatan Piket', item.decisionNote!),
                  if (item.isScanned && item.scans.isNotEmpty)
                    _DetailSheetRow(
                      'Verifikasi Mapel',
                      'Sudah discan ${item.scans.first.teacherName} (${item.scans.first.scannedAt ?? '-'})',
                    ),
                ],
              ),
            ),
            if (item.attachmentUrl != null && item.attachmentUrl!.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => controller.downloadAndShare(
                    item.attachmentUrl,
                    item.attachmentName ?? 'lampiran_${item.id}.pdf',
                  ),
                  style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
                  icon: const Icon(Icons.attach_file_rounded, size: 17),
                  label: Text(
                    'Lihat / Unduh Lampiran (${item.attachmentName ?? 'Berkas'})',
                    style: const TextStyle(fontSize: 12.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
            if (onShowQr != null && item.status == 'approved' && (item.qrToken?.isNotEmpty ?? false)) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    onShowQr();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: EDispenColors.crimson,
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                  label: const Text('Lihat QR Code', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
            if (customActionFooter != null) ...[
              const SizedBox(height: 12),
              customActionFooter,
            ] else ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: EDispenColors.crimson,
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('Tutup', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _DetailSheetRow extends StatelessWidget {
  const _DetailSheetRow(this.label, this.value, {this.isMono = false});

  final String label;
  final String value;
  final bool isMono;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: EDispenColors.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: isMono ? 'monospace' : null,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: EDispenColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class UserAvatarCircle extends StatelessWidget {
  const UserAvatarCircle({
    super.key,
    required this.name,
    this.initials,
    this.avatarUrl,
    this.imageHeaders = const {},
    this.size = 44,
    this.onTap,
  });

  final String name;
  final String? initials;
  final String? avatarUrl;
  final Map<String, String> imageHeaders;
  final double size;
  final VoidCallback? onTap;

  String get _computedInitials {
    if (initials != null && initials!.trim().isNotEmpty) {
      return initials!.trim();
    }
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).take(2).toList();
    if (parts.isEmpty) return 'ED';
    return parts.map((e) => e[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: EDispenColors.roseTint,
        border: Border.all(color: EDispenColors.roseBorder, width: 1.5),
      ),
      alignment: Alignment.center,
      child: ClipOval(
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                _computedInitials,
                style: TextStyle(
                  color: EDispenColors.crimsonDark,
                  fontWeight: FontWeight.w700,
                  fontSize: size * 0.34,
                ),
              ),
              if (avatarUrl != null && avatarUrl!.isNotEmpty)
                Image.network(
                  avatarUrl!,
                  headers: imageHeaders,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
            ],
          ),
        ),
      ),
    );

    if (onTap == null) return badge;
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: badge,
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status, this.label});

  final String status;
  final String? label;

  @override
  Widget build(BuildContext context) {
    late final Color bg;
    late final Color fg;
    late final String fallback;

    switch (status.toLowerCase()) {
      case 'approved':
        bg = EDispenColors.approvedBg;
        fg = EDispenColors.approvedText;
        fallback = 'Disetujui';
      case 'rejected':
        bg = EDispenColors.rejectedBg;
        fg = EDispenColors.rejectedText;
        fallback = 'Ditolak';
      case 'cancelled':
        bg = EDispenColors.cancelledBg;
        fg = EDispenColors.cancelledText;
        fallback = 'Dibatalkan';
      default:
        bg = EDispenColors.waitingBg;
        fg = EDispenColors.waitingText;
        fallback = 'Menunggu';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label ?? fallback,
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }
}

class KpiStatCard extends StatelessWidget {
  const KpiStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.accentColor,
    this.containerColor = EDispenColors.surface,
  });

  final String label;
  final String value;
  final Color accentColor;
  final Color containerColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: EDispenColors.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: accentColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 11.5, color: EDispenColors.textMuted),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class FilterChipRow extends StatelessWidget {
  const FilterChipRow({
    super.key,
    required this.options,
    required this.selectedKey,
    required this.onSelect,
  });

  final List<MapEntry<String, String>> options;
  final String selectedKey;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: options.map((opt) {
          final selected = opt.key == selectedKey;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onSelect(opt.key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                decoration: BoxDecoration(
                  color: selected ? EDispenColors.crimson : EDispenColors.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: selected ? EDispenColors.crimson : EDispenColors.borderSubtle,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: selected
                          ? EDispenColors.crimson.withValues(alpha: 0.22)
                          : const Color(0xFF0F172A).withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  opt.value,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: selected ? Colors.white : EDispenColors.textDark,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.verified_user_outlined,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: EDispenColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: EDispenColors.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: EDispenColors.roseSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: EDispenColors.crimson, size: 28),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: EDispenColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: EDispenColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class DispensationItemCard extends StatelessWidget {
  const DispensationItemCard({
    super.key,
    required this.item,
    this.showStudentHeader = false,
    this.footer,
  });

  final DispensationDto item;
  final bool showStudentHeader;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final studentMeta = [
      if (item.className != null && item.className!.isNotEmpty) item.className!,
      if (item.studentIdentity != null && item.studentIdentity!.isNotEmpty)
        'NIS ${item.studentIdentity}',
    ].join(' • ');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: EDispenColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: EDispenColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (showStudentHeader) ...[
                      Text(
                        item.studentName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: EDispenColors.textDark,
                        ),
                      ),
                      if (studentMeta.isNotEmpty)
                        Text(
                          studentMeta,
                          style: const TextStyle(fontSize: 12, color: EDispenColors.textMuted),
                        ),
                      const SizedBox(height: 6),
                    ],
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: EDispenColors.roseSoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item.categoryLabel ?? item.title,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: EDispenColors.crimsonDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(status: item.status, label: item.statusLabel),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.reason,
            style: const TextStyle(fontSize: 14, color: EDispenColors.textDark, height: 1.4),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 10,
            children: [
              Text(
                item.date ?? '-',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: EDispenColors.textMuted,
                ),
              ),
              if (item.timeRange != null && item.timeRange!.isNotEmpty)
                Text(
                  '• ${item.timeRange}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: EDispenColors.textMuted,
                  ),
                ),
            ],
          ),
          if (item.hasAttachment) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.attach_file, size: 16, color: EDispenColors.crimson),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${item.attachmentName ?? 'Lampiran'}${item.attachmentSizeText != null ? ' (${item.attachmentSizeText})' : ''}',
                    style: const TextStyle(fontSize: 12, color: EDispenColors.textMuted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
          if (item.rejectReason != null && item.rejectReason!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: EDispenColors.rejectedBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Catatan Penolakan: ${item.rejectReason}',
                style: const TextStyle(fontSize: 12, color: EDispenColors.rejectedText),
              ),
            ),
          ] else if (item.decisionNote != null && item.decisionNote!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Catatan Piket: ${item.decisionNote}',
                style: const TextStyle(fontSize: 12, color: EDispenColors.textDark),
              ),
            ),
          ],
          if (item.status == 'approved') ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  item.isScanned ? Icons.check_circle_outline : Icons.qr_code_2,
                  size: 16,
                  color: item.isScanned ? EDispenColors.approvedText : EDispenColors.crimson,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    item.isScanned
                        ? 'Sudah Di-scan Guru Mapel (${item.scanCount}x)'
                        : 'QR Aktif — Belum di-scan Guru Mapel',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color:
                          item.isScanned ? EDispenColors.approvedText : EDispenColors.crimsonDark,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (footer != null) ...[
            const SizedBox(height: 10),
            const Divider(height: 1, color: EDispenColors.borderSubtle),
            const SizedBox(height: 10),
            footer!,
          ],
        ],
      ),
    );
  }
}

void showQrCodeDialog(
  BuildContext context, {
  required DispensationDto item,
  required VoidCallback onDownloadReceipt,
}) {
  final token = item.qrToken ?? '';
  showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: EDispenColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'QR Dispensasi Resmi',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: EDispenColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${item.studentName} • ${item.className ?? '-'}',
              style: const TextStyle(fontSize: 13, color: EDispenColors.textMuted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            if (token.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: EDispenColors.borderSubtle),
                ),
                child: QrImageView(
                  data: token,
                  version: QrVersions.auto,
                  size: 205,
                  backgroundColor: Colors.white,
                ),
              ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: EDispenColors.roseSoft,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: EDispenColors.roseBorder),
              ),
              child: Text(
                token,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: EDispenColors.crimsonDark,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tanggal & Jam: ${item.date ?? '-'} (${item.timeRange ?? '-'})',
                    style: const TextStyle(fontSize: 12, color: EDispenColors.textDark),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Keperluan: ${item.reason}',
                    style: const TextStyle(fontSize: 12, color: EDispenColors.textMuted),
                  ),
                  if (item.deciderLabel != null && item.deciderLabel!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      item.deciderLabel!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: EDispenColors.approvedText,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (item.receiptUrl != null && item.receiptUrl!.isNotEmpty) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onDownloadReceipt,
                      icon: const Icon(Icons.download_outlined, size: 16),
                      label: const Text('Bukti', style: TextStyle(fontSize: 13)),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: FilledButton.styleFrom(backgroundColor: EDispenColors.crimson),
                    child: const Text('Tutup', style: TextStyle(fontSize: 13)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

void showNotificationsModal(
  BuildContext context, {
  required EDispenController controller,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: EDispenColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => AnimatedBuilder(
      animation: controller,
      builder: (_, _) {
        final payload = controller.bootstrap;
        final notifications = payload?.notifications ?? const [];
        final unreadCount = payload?.unreadCount ?? 0;

        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          maxChildSize: 0.9,
          builder: (_, scrollCtrl) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: EDispenColors.borderSubtle,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Notifikasi',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                            color: EDispenColors.textDark,
                          ),
                        ),
                        Text(
                          unreadCount > 0 ? '$unreadCount belum dibaca' : 'Semua sudah dibaca',
                          style: const TextStyle(fontSize: 12, color: EDispenColors.textMuted),
                        ),
                      ],
                    ),
                    if (unreadCount > 0)
                      TextButton(
                        onPressed: () => controller.markAllNotificationsRead(),
                        child: const Text(
                          'Tandai Semua',
                          style: TextStyle(color: EDispenColors.crimson),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: notifications.isEmpty
                      ? ListView(
                          controller: scrollCtrl,
                          children: const [
                            EmptyStateCard(
                              title: 'Belum ada notifikasi',
                              subtitle: 'Pembaruan pengajuan dan scan QR akan tampil di sini.',
                              icon: Icons.notifications_outlined,
                            ),
                          ],
                        )
                      : ListView.separated(
                          controller: scrollCtrl,
                          itemCount: notifications.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (_, idx) {
                            final n = notifications[idx];
                            return InkWell(
                              onTap: n.unread ? () => controller.markNotificationRead(n.id) : null,
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: n.unread
                                      ? EDispenColors.roseSoft
                                      : const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: n.unread
                                        ? EDispenColors.roseBorder
                                        : EDispenColors.borderSubtle,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            n.title,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13,
                                              color: EDispenColors.textDark,
                                            ),
                                          ),
                                        ),
                                        if (n.time != null && n.time!.isNotEmpty)
                                          Text(
                                            n.time!,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: EDispenColors.textMuted,
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      n.body,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: EDispenColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

/// Dialog konfirmasi keluar akun bergaya web (dipakai bersama di Siswa hingga Wali Kelas).
Future<bool?> showLogoutConfirmDialog(BuildContext context) {
  return showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tutup konfirmasi keluar akun',
    barrierColor: const Color(0x730F172A),
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (ctx, _, _) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
                decoration: BoxDecoration(
                  color: EDispenColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x2E0F172A),
                      blurRadius: 40,
                      offset: Offset(0, 18),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFDE8E9),
                        shape: BoxShape.circle,
                      ),
                      child: const Text(
                        '!',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          height: 1,
                          color: EDispenColors.crimson,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Keluar dari akun?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                        color: EDispenColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Kamu tetap bisa masuk kembali kapan saja.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.45,
                        color: EDispenColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: OutlinedButton(
                              onPressed: () => Navigator.of(ctx).pop(false),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: EDispenColors.surface,
                                foregroundColor: EDispenColors.crimson,
                                side: const BorderSide(
                                  color: EDispenColors.crimson,
                                  width: 1.4,
                                ),
                                shape: const StadiumBorder(),
                                padding: EdgeInsets.zero,
                              ),
                              child: const Text(
                                'Batal',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: FilledButton(
                              onPressed: () => Navigator.of(ctx).pop(true),
                              style: FilledButton.styleFrom(
                                backgroundColor: EDispenColors.crimson,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: const StadiumBorder(),
                                padding: EdgeInsets.zero,
                              ),
                              child: const Text(
                                'Keluar',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (_, anim, _, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 2.2, sigmaY: 2.2),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
            child: child,
          ),
        ),
      );
    },
  );
}

void showProfileSheet(BuildContext context, {required EDispenController controller}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: EDispenColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => AnimatedBuilder(
      animation: controller,
      builder: (_, _) {
        final user = controller.bootstrap?.user;
        if (user == null) return const SizedBox.shrink();
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.78,
          maxChildSize: 0.94,
          builder: (_, scrollCtrl) => SingleChildScrollView(
            controller: scrollCtrl,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            child: ProfileAccountSection(
              user: user,
              controller: controller,
              onAfterLogout: () {
                if (Navigator.of(ctx).canPop()) Navigator.of(ctx).pop();
              },
            ),
          ),
        );
      },
    ),
  );
}

class ProfileAccountSection extends StatefulWidget {
  const ProfileAccountSection({
    super.key,
    required this.user,
    required this.controller,
    this.onAfterLogout,
  });

  final UserDto user;
  final EDispenController controller;
  final VoidCallback? onAfterLogout;

  @override
  State<ProfileAccountSection> createState() => _ProfileAccountSectionState();
}

class _ProfileAccountSectionState extends State<ProfileAccountSection> {
  Future<File?> _pickImageFile() async {
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
      final picked = await FilePicker.pickFile(type: FileType.image);
      return picked?.path != null ? File(picked!.path!) : null;
    }
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 92);
    return picked != null ? File(picked.path) : null;
  }

  Future<void> _pickAndCropAvatar() async {
    final file = await _pickImageFile();
    if (file == null || !mounted) return;

    await _openCropperForFile(file);
  }

  Future<void> _openCropperForFile(File sourceFile) async {
    final resultFile = await showModalBottomSheet<File>(
      context: context,
      isScrollControlled: true,
      backgroundColor: EDispenColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _AvatarCropSheet(
        sourceFile: sourceFile,
        onRepick: _pickImageFile,
      ),
    );

    if (resultFile != null && mounted) {
      await widget.controller.uploadAvatar(resultFile.path, 'avatar_cropped.png');
    }
  }

  void _openAccountSettings() {
    final user = widget.user;
    final hasAvatar = user.avatarUrl != null && user.avatarUrl!.isNotEmpty;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: EDispenColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _AccountSettingsSheet(
        hasAvatar: hasAvatar,
        isSubmitting: widget.controller.isSubmitting,
        onChangePhoto: () {
          Navigator.of(ctx).pop();
          _pickAndCropAvatar();
        },
        onDeletePhoto: () {
          Navigator.of(ctx).pop();
          widget.controller.deleteAvatar();
        },
        onSubmitPassword: (currentPass, newPass, confirmPass) =>
            widget.controller.updatePassword(
          currentPassword: currentPass,
          newPassword: newPass,
          confirmation: confirmPass,
        ),
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showLogoutConfirmDialog(context);
    if (confirmed == true) {
      await widget.controller.logout();
      widget.onAfterLogout?.call();
    }
  }

  String _roleBadgeLabel(UserDto user) {
    return switch (user.role) {
      'siswa' => 'Siswa Telkom',
      'guru_mapel' => 'Guru Mapel',
      'guru_piket' => 'Guru Piket',
      'wali_kelas' => 'Wali Kelas',
      _ => user.roleLabel ?? user.role,
    };
  }

  List<_ProfileDetailItem> _detailItemsFor(UserDto user) {
    final idVal = (user.identityNumber != null && user.identityNumber!.trim().isNotEmpty)
        ? user.identityNumber!
        : '-';
    final classVal =
        (user.className != null && user.className!.trim().isNotEmpty) ? user.className! : '-';
    final majorVal = (user.major != null && user.major!.trim().isNotEmpty)
        ? user.major!
        : 'Rekayasa Perangkat Lunak';
    final subjectVal =
        (user.subjectName != null && user.subjectName!.trim().isNotEmpty) ? user.subjectName! : '-';
    final dutyVal =
        (user.dutySchedule != null && user.dutySchedule!.trim().isNotEmpty) ? user.dutySchedule! : '-';

    return switch (user.role) {
      'siswa' => [
          _ProfileDetailItem('NIS', idVal),
          _ProfileDetailItem('Kelas', classVal),
          _ProfileDetailItem('Jurusan', majorVal),
          _ProfileDetailItem('Email', user.email),
        ],
      'guru_mapel' => [
          _ProfileDetailItem('NIP', idVal),
          _ProfileDetailItem('Mata Pelajaran', subjectVal),
          if (classVal != '-') _ProfileDetailItem('Kelas', classVal),
          _ProfileDetailItem('Email', user.email),
        ],
      'guru_piket' => [
          _ProfileDetailItem('NIP', idVal),
          _ProfileDetailItem('Tugas', subjectVal != '-' ? subjectVal : 'Guru Piket Harian'),
          _ProfileDetailItem('Jadwal Piket', dutyVal),
          _ProfileDetailItem('Email', user.email),
        ],
      'wali_kelas' => [
          _ProfileDetailItem('NIP', idVal),
          _ProfileDetailItem('Wali Kelas', classVal),
          _ProfileDetailItem('Jurusan', majorVal),
          _ProfileDetailItem('Email', user.email),
        ],
      _ => [
          _ProfileDetailItem('NIS / NIP', idVal),
          _ProfileDetailItem('Email', user.email),
        ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final ctrl = widget.controller;
    final detailItems = _detailItemsFor(user);
    final usernameVal = (user.username != null && user.username!.trim().isNotEmpty)
        ? user.username!
        : user.email.split('@').first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              children: [
                Text(
                  'Dashboard',
                  style: TextStyle(fontSize: 12.5, color: EDispenColors.textMuted),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Text('›', style: TextStyle(color: EDispenColors.textMuted)),
                ),
                Text(
                  'Profil',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: EDispenColors.textDark,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
              decoration: BoxDecoration(
                color: EDispenColors.roseTint,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                _roleBadgeLabel(user),
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: EDispenColors.crimson,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // HEADER PROFIL RAPI
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: EDispenColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: EDispenColors.borderSubtle),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.045),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: ctrl.isSubmitting ? null : _pickAndCropAvatar,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    UserAvatarCircle(
                      name: user.name,
                      initials: user.initials,
                      avatarUrl: ctrl.resolveMediaUrl(user.avatarUrl),
                      imageHeaders: ctrl.imageHeaders,
                      size: 60,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15.5,
                        height: 1.28,
                        color: EDispenColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F8ED),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(radius: 3, backgroundColor: Color(0xFF16A34A)),
                          SizedBox(width: 6),
                          Text(
                            'Akun Aktif',
                            style: TextStyle(
                              color: Color(0xFF16A34A),
                              fontWeight: FontWeight.w600,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: ctrl.isSubmitting ? null : _openAccountSettings,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: EDispenColors.inputBorder),
                  ),
                  child: const Icon(
                    Icons.settings_rounded,
                    size: 20,
                    color: Color(0xFF334155),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // KARTU DETAIL PENGGUNA (PINK LEMBUT)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF6F6),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFEE2E2)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.035),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _ProfileSectionHeader(
                icon: Icons.person_outline_rounded,
                title: 'Detail Pengguna',
                dividerColor: EDispenColors.roseBorder,
              ),
              ...detailItems.map((item) => _InfoRow(item.label, item.value)),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // KARTU AKUN
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: EDispenColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: EDispenColors.borderSubtle),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.035),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _ProfileSectionHeader(
                icon: Icons.badge_outlined,
                title: 'Akun',
                dividerColor: Color(0xFFF1F5F9),
              ),
              _InfoRow('Username', usernameVal, isMono: true),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Role',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: EDispenColors.textMuted,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 4),
                      decoration: BoxDecoration(
                        color: EDispenColors.roseTint,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        user.roleLabel ?? user.role,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: EDispenColors.crimson,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // KARTU AKTIVITAS LOGIN
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: EDispenColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: EDispenColors.borderSubtle),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.035),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _ProfileSectionHeader(
                icon: Icons.schedule_rounded,
                title: 'Aktivitas Login',
                dividerColor: Color(0xFFF1F5F9),
              ),
              const Text(
                'Akses Pertama',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: EDispenColors.textMuted,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                user.firstLoginAt ?? '-',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: EDispenColors.textDark,
                ),
              ),
              const SizedBox(height: 11),
              const Text(
                'Akses Terakhir',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: EDispenColors.textMuted,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      user.lastLoginAt ?? 'Aktif saat ini',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: EDispenColors.textDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F8ED),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Aktif',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF16A34A),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // TOMBOL KELUAR AKUN
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: ctrl.isSubmitting ? null : _confirmLogout,
            style: OutlinedButton.styleFrom(
              backgroundColor: EDispenColors.surface,
              foregroundColor: EDispenColors.crimson,
              side: const BorderSide(color: EDispenColors.roseBorder, width: 1.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text(
              'Keluar dari Akun',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton.icon(
            onPressed: () => showPrivacyInfoDialog(context),
            icon: const Icon(Icons.privacy_tip_outlined, size: 16, color: EDispenColors.textMuted),
            label: const Text(
              'Informasi Privasi & Keamanan Data',
              style: TextStyle(fontSize: 12, color: EDispenColors.textMuted),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileDetailItem {
  const _ProfileDetailItem(this.label, this.value);

  final String label;
  final String value;
}

class _ProfileSectionHeader extends StatelessWidget {
  const _ProfileSectionHeader({
    required this.icon,
    required this.title,
    required this.dividerColor,
  });

  final IconData icon;
  final String title;
  final Color dividerColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, size: 17, color: EDispenColors.crimson),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: EDispenColors.textDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Divider(height: 1, color: dividerColor),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value, {this.isMono = false});

  final String label;
  final String value;
  final bool isMono;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: EDispenColors.textMuted,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: isMono ? 'monospace' : null,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: EDispenColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountSettingsSheet extends StatefulWidget {
  const _AccountSettingsSheet({
    required this.hasAvatar,
    required this.isSubmitting,
    required this.onChangePhoto,
    required this.onDeletePhoto,
    required this.onSubmitPassword,
  });

  final bool hasAvatar;
  final bool isSubmitting;
  final VoidCallback onChangePhoto;
  final VoidCallback onDeletePhoto;
  final Future<bool> Function(String current, String next, String confirm) onSubmitPassword;

  @override
  State<_AccountSettingsSheet> createState() => _AccountSettingsSheetState();
}

class _AccountSettingsSheetState extends State<_AccountSettingsSheet> {
  bool _showPasswordForm = false;
  bool _showPasswords = false;
  bool _savingPass = false;

  final _currentPassCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();

  @override
  void dispose() {
    _currentPassCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: EDispenColors.inputBorder,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                if (_showPasswordForm)
                  IconButton(
                    onPressed: () => setState(() => _showPasswordForm = false),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                Expanded(
                  child: Text(
                    _showPasswordForm ? 'Ubah Password' : 'Pengaturan Akun',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: EDispenColors.textDark,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (!_showPasswordForm) ...[
              _SettingsOptionTile(
                icon: Icons.photo_camera_outlined,
                title: 'Ubah Foto Profil',
                subtitle: 'Pilih & sesuaikan ukuran foto (JPG, PNG, WEBP)',
                onTap: widget.onChangePhoto,
              ),
              const SizedBox(height: 10),
              _SettingsOptionTile(
                icon: Icons.lock_outline_rounded,
                title: 'Ubah Password',
                subtitle: 'Perbarui kata sandi akun sekolah Anda',
                onTap: () => setState(() => _showPasswordForm = true),
              ),
              if (widget.hasAvatar) ...[
                const SizedBox(height: 10),
                _SettingsOptionTile(
                  icon: Icons.delete_outline_rounded,
                  title: 'Hapus Foto Profil',
                  subtitle: 'Kembalikan ke avatar bawaan',
                  isDanger: true,
                  onTap: widget.onDeletePhoto,
                ),
              ],
            ] else ...[
              TextField(
                controller: _currentPassCtrl,
                obscureText: !_showPasswords,
                decoration: InputDecoration(
                  labelText: 'Password Saat Ini',
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _showPasswords = !_showPasswords),
                    icon: Icon(
                      _showPasswords ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _newPassCtrl,
                obscureText: !_showPasswords,
                decoration: const InputDecoration(
                  labelText: 'Password Baru (minimal 6 karakter)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _confirmPassCtrl,
                obscureText: !_showPasswords,
                decoration: const InputDecoration(
                  labelText: 'Konfirmasi Password Baru',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: _savingPass
                      ? null
                      : () async {
                          setState(() => _savingPass = true);
                          final ok = await widget.onSubmitPassword(
                            _currentPassCtrl.text,
                            _newPassCtrl.text,
                            _confirmPassCtrl.text,
                          );
                          if (!mounted) return;
                          setState(() => _savingPass = false);
                          if (ok && context.mounted) {
                            Navigator.of(context).pop();
                          }
                        },
                  style: FilledButton.styleFrom(
                    backgroundColor: EDispenColors.crimson,
                    shape: const StadiumBorder(),
                  ),
                  child: _savingPass
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text(
                          'Simpan Password Baru',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SettingsOptionTile extends StatelessWidget {
  const _SettingsOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isDanger = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final accent = isDanger ? EDispenColors.rejectedText : EDispenColors.crimson;
    final bg = isDanger ? EDispenColors.rejectedBg : EDispenColors.roseSoft;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: EDispenColors.inputBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: EDispenColors.borderSubtle),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accent, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: isDanger ? EDispenColors.rejectedText : EDispenColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11.5, color: EDispenColors.textMuted),
                  ),
                ],
              ),
            ),
            if (!isDanger)
              const Icon(Icons.chevron_right_rounded, color: EDispenColors.textMuted),
          ],
        ),
      ),
    );
  }
}

class _AvatarCropSheet extends StatefulWidget {
  const _AvatarCropSheet({
    required this.sourceFile,
    required this.onRepick,
  });

  final File sourceFile;
  final Future<File?> Function() onRepick;

  @override
  State<_AvatarCropSheet> createState() => _AvatarCropSheetState();
}

class _AvatarCropSheetState extends State<_AvatarCropSheet> {
  static const double _stageSize = 240.0;
  static const int _exportSize = 512;

  ui.Image? _decodedImage;
  bool _loadingImage = true;
  bool _saving = false;
  String? _loadError;

  double _zoom = 1.0;
  double _startZoom = 1.0;
  Offset _offset = Offset.zero;
  Offset _startFocal = Offset.zero;
  Offset _startOffset = Offset.zero;

  @override
  void initState() {
    super.initState();
    _loadFile(widget.sourceFile);
  }

  @override
  void dispose() {
    _decodedImage?.dispose();
    super.dispose();
  }

  Future<void> _loadFile(File file) async {
    setState(() {
      _loadingImage = true;
      _loadError = null;
    });
    try {
      final bytes = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      if (!mounted) {
        frame.image.dispose();
        return;
      }
      _decodedImage?.dispose();
      setState(() {
        _decodedImage = frame.image;
        _zoom = 1.0;
        _offset = Offset.zero;
        _loadingImage = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadingImage = false;
          _loadError = 'Gagal memuat foto. Silakan pilih file gambar lain.';
        });
      }
    }
  }

  double get _baseScale {
    final img = _decodedImage;
    if (img == null) return 1.0;
    return math.max(_stageSize / img.width, _stageSize / img.height);
  }

  Offset _clampOffset(Offset rawOffset, double zoomVal) {
    final img = _decodedImage;
    if (img == null) return Offset.zero;
    final scale = _baseScale * zoomVal;
    final drawW = img.width * scale;
    final drawH = img.height * scale;
    final maxDx = math.max(0.0, (drawW - _stageSize) / 2.0);
    final maxDy = math.max(0.0, (drawH - _stageSize) / 2.0);
    return Offset(
      rawOffset.dx.clamp(-maxDx, maxDx),
      rawOffset.dy.clamp(-maxDy, maxDy),
    );
  }

  void _setZoom(double nextZoom) {
    final clampedZoom = nextZoom.clamp(1.0, 3.0);
    setState(() {
      _zoom = clampedZoom;
      _offset = _clampOffset(_offset, clampedZoom);
    });
  }

  Future<void> _exportAndReturn() async {
    final img = _decodedImage;
    if (img == null || _saving) return;

    setState(() => _saving = true);
    try {
      final scale = _baseScale * _zoom;
      final drawW = img.width * scale;
      final drawH = img.height * scale;
      final left = (_stageSize - drawW) / 2.0 + _offset.dx;
      final top = (_stageSize - drawH) / 2.0 + _offset.dy;

      final factor = _exportSize / _stageSize;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(
        recorder,
        Rect.fromLTWH(0, 0, _exportSize.toDouble(), _exportSize.toDouble()),
      );

      canvas.drawImageRect(
        img,
        Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
        Rect.fromLTWH(left * factor, top * factor, drawW * factor, drawH * factor),
        Paint()..filterQuality = FilterQuality.high,
      );

      final picture = recorder.endRecording();
      final rendered = await picture.toImage(_exportSize, _exportSize);
      final ByteData? byteData = await rendered.toByteData(format: ui.ImageByteFormat.png);
      rendered.dispose();

      if (byteData == null) {
        throw StateError('Gagal merender foto');
      }

      final tempDir = await getTemporaryDirectory();
      final outFile = File(
        '${tempDir.path}${Platform.pathSeparator}edispen_avatar_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await outFile.writeAsBytes(byteData.buffer.asUint8List(), flush: true);

      if (mounted) {
        Navigator.of(context).pop(outFile);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _loadError = 'Gagal menyimpan hasil pemotongan foto.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: EDispenColors.inputBorder,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Sesuaikan Foto Profil',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: EDispenColors.textDark,
                  ),
                ),
              ),
              IconButton(
                onPressed: _saving ? null : () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Geser foto dan atur pembesaran agar pas di dalam lingkaran profil.',
              style: TextStyle(fontSize: 12.5, color: EDispenColors.textMuted),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: _stageSize,
            height: _stageSize,
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: EDispenColors.borderSubtle),
            ),
            clipBehavior: Clip.antiAlias,
            child: _loadingImage
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                : _loadError != null || _decodedImage == null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            _loadError ?? 'Foto tidak dapat dimuat.',
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : GestureDetector(
                        onScaleStart: (details) {
                          _startZoom = _zoom;
                          _startFocal = details.focalPoint;
                          _startOffset = _offset;
                        },
                        onScaleUpdate: (details) {
                          final nextZoom = (_startZoom * details.scale).clamp(1.0, 3.0);
                          final delta = details.focalPoint - _startFocal;
                          setState(() {
                            _zoom = nextZoom;
                            _offset = _clampOffset(_startOffset + delta, nextZoom);
                          });
                        },
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CustomPaint(
                              painter: _AvatarCropPreviewPainter(
                                image: _decodedImage!,
                                baseScale: _baseScale,
                                zoom: _zoom,
                                offset: _offset,
                              ),
                            ),
                            IgnorePointer(
                              child: CustomPaint(
                                painter: _AvatarCircleMaskPainter(),
                              ),
                            ),
                          ],
                        ),
                      ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _ZoomStepButton(
                label: '−',
                onPressed: _decodedImage == null ? null : () => _setZoom(_zoom - 0.15),
              ),
              Expanded(
                child: Slider(
                  value: _zoom,
                  min: 1.0,
                  max: 3.0,
                  activeColor: EDispenColors.crimson,
                  onChanged: _decodedImage == null ? null : _setZoom,
                ),
              ),
              _ZoomStepButton(
                label: '+',
                onPressed: _decodedImage == null ? null : () => _setZoom(_zoom + 0.15),
              ),
              const SizedBox(width: 6),
              OutlinedButton(
                onPressed: _decodedImage == null
                    ? null
                    : () => setState(() {
                          _zoom = 1.0;
                          _offset = Offset.zero;
                        }),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Reset', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _saving
                      ? null
                      : () async {
                          final next = await widget.onRepick();
                          if (next != null && mounted) {
                            await _loadFile(next);
                          }
                        },
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Pilih Ulang', style: TextStyle(fontSize: 12.5)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: _saving ? null : () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Batal', style: TextStyle(fontSize: 12.5)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: (_saving || _decodedImage == null) ? null : _exportAndReturn,
                  style: FilledButton.styleFrom(
                    backgroundColor: EDispenColors.crimson,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text(
                          'Simpan Foto',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ZoomStepButton extends StatelessWidget {
  const _ZoomStepButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      height: 34,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: EDispenColors.inputBg,
          side: const BorderSide(color: EDispenColors.borderSubtle),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: EDispenColors.textDark,
          ),
        ),
      ),
    );
  }
}

class _AvatarCropPreviewPainter extends CustomPainter {
  const _AvatarCropPreviewPainter({
    required this.image,
    required this.baseScale,
    required this.zoom,
    required this.offset,
  });

  final ui.Image image;
  final double baseScale;
  final double zoom;
  final Offset offset;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = baseScale * zoom;
    final drawW = image.width * scale;
    final drawH = image.height * scale;
    final left = (size.width - drawW) / 2.0 + offset.dx;
    final top = (size.height - drawH) / 2.0 + offset.dy;

    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Rect.fromLTWH(left, top, drawW, drawH),
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(covariant _AvatarCropPreviewPainter oldDelegate) =>
      oldDelegate.image != image ||
      oldDelegate.baseScale != baseScale ||
      oldDelegate.zoom != zoom ||
      oldDelegate.offset != offset;
}

class _AvatarCircleMaskPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final fullRect = Offset.zero & size;
    final circleRect = Rect.fromLTWH(2, 2, size.width - 4, size.height - 4);
    final overlayPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(fullRect)
      ..addOval(circleRect);

    canvas.drawPath(
      overlayPath,
      Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.56),
    );
    canvas.drawOval(
      circleRect,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.92)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

void showPrivacyInfoDialog(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Privasi & Keamanan E-DISPEN'),
      content: const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'E-DISPEN (id.sch.smktelkompwt.edispen) memproses data identitas siswa, guru, pengajuan dispensasi, foto profil, dan lampiran surat secara terenkripsi melalui HTTPS ke server sekolah.',
            style: TextStyle(fontSize: 13),
          ),
          SizedBox(height: 8),
          Text(
            'Aplikasi ini memilih foto/lampiran melalui pemilih sistem Android (Photo Picker / SAF) tanpa meminta izin akses penuh penyimpanan perangkat.',
            style: TextStyle(fontSize: 13),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Mengerti', style: TextStyle(color: EDispenColors.crimson)),
        ),
      ],
    ),
  );
}

Future<void> showServerConfigDialog(
  BuildContext context, {
  required EDispenController controller,
}) async {
  final textCtrl = TextEditingController(text: controller.currentServerUrl);
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: EDispenColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: const Text(
        'Atur Alamat Server',
        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pilih server agar aplikasi bisa berjalan tanpa kabel USB sesuai lokasi server Anda:',
              style: TextStyle(fontSize: 12.5, color: EDispenColors.textMuted),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: textCtrl,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                labelText: 'URL Server Laravel',
                hintText: EDispenApiClient.localWifiExampleUrl,
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Preset Cepat:',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: EDispenColors.textMuted),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                ActionChip(
                  label: const Text('Vercel Online', style: TextStyle(fontSize: 11.5)),
                  onPressed: () => textCtrl.text = EDispenApiClient.cloudServerUrl,
                ),
                ActionChip(
                  label: const Text('Wi-Fi Laptop (Tanpa Kabel)', style: TextStyle(fontSize: 11.5)),
                  onPressed: () => textCtrl.text = EDispenApiClient.localWifiExampleUrl,
                ),
                ActionChip(
                  label: const Text('USB / Localhost', style: TextStyle(fontSize: 11.5)),
                  onPressed: () => textCtrl.text = EDispenApiClient.localHostUrl,
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Batal', style: TextStyle(color: EDispenColors.textMuted)),
        ),
        FilledButton(
          onPressed: () {
            final url = textCtrl.text.trim();
            Navigator.of(ctx).pop();
            controller.changeServerUrl(url);
          },
          style: FilledButton.styleFrom(backgroundColor: EDispenColors.crimson),
          child: const Text('Simpan & Hubungkan'),
        ),
      ],
    ),
  );
}
