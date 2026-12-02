import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../models/edispen_models.dart';
import '../state/edispen_controller.dart';
import '../theme/edispen_theme.dart';
import '../widgets/common_widgets.dart';

class GuruMapelScreen extends StatefulWidget {
  const GuruMapelScreen({
    super.key,
    required this.user,
    required this.dashboard,
    required this.unreadCount,
    required this.controller,
  });

  final UserDto user;
  final GuruMapelDashboardDto dashboard;
  final int unreadCount;
  final EDispenController controller;

  @override
  State<GuruMapelScreen> createState() => _GuruMapelScreenState();
}

class _GuruMapelScreenState extends State<GuruMapelScreen> {
  int _selectedTab = 0;
  String _riwayatFilter = 'all';
  final Set<String> _collapsedHistoryKeys = {};

  final _manualTokenCtrl = TextEditingController();
  late final TextEditingController _subjectCtrl;
  final _notesCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _subjectCtrl = TextEditingController(text: widget.user.subjectName ?? '');
  }

  @override
  void dispose() {
    _manualTokenCtrl.dispose();
    _subjectCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _openCameraScanner() async {
    final supportsCamera = kIsWeb || Platform.isAndroid || Platform.isIOS || Platform.isMacOS;
    if (!supportsCamera) {
      widget.controller.showToast(
        'Kamera QR aktif di Android/iOS. Pada Desktop, klik token QR aktif atau masukkan kode manual.',
      );
      return;
    }

    final scanned = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black,
      builder: (ctx) => SizedBox(
        height: MediaQuery.of(ctx).size.height * 0.72,
        child: Column(
          children: [
            AppBar(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              title: const Text('Arahkan Kamera ke QR Siswa', style: TextStyle(fontSize: 16)),
              leading: IconButton(
                onPressed: () => Navigator.of(ctx).pop(),
                icon: const Icon(Icons.close),
              ),
            ),
            Expanded(
              child: _QrCameraView(
                onDetected: (raw) => Navigator.of(ctx).pop(raw),
              ),
            ),
          ],
        ),
      ),
    );

    if (scanned != null && scanned.isNotEmpty) {
      _manualTokenCtrl.text = scanned;
      await widget.controller.lookupQr(scanned);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final dash = widget.dashboard;

    return Scaffold(
      backgroundColor: EDispenColors.background,
      extendBody: true,
      appBar: EDispenTopBar(
        user: widget.user,
        unreadCount: widget.unreadCount,
        isRefreshing: ctrl.isRefreshing,
        controller: ctrl,
        onRefresh: ctrl.refresh,
        onGoHome: () => setState(() => _selectedTab = 0),
        quickMenuActions: [
          QuickMenuAction(
            icon: Icons.qr_code_scanner_rounded,
            label: 'Scan QR Dispensasi',
            onTap: () => setState(() => _selectedTab = 1),
          ),
          QuickMenuAction(
            icon: Icons.schedule_rounded,
            label: 'Status Dispensasi',
            onTap: () => setState(() => _selectedTab = 2),
          ),
        ],
        onOpenNotifications: () => showNotificationsModal(context, controller: ctrl),
        onOpenProfile: () => showProfileSheet(context, controller: ctrl),
      ),
      body: switch (_selectedTab) {
        0 => _buildBerandaTab(dash, ctrl),
        1 => _buildScannerTab(),
        2 => _buildStatusTab(dash, ctrl),
        3 => _buildRiwayatTab(dash, ctrl),
        _ => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
            child: ProfileAccountSection(user: widget.user, controller: ctrl),
          ),
      },
      bottomNavigationBar: EDispenFloatingBottomNav(
        selectedIndex: _selectedTab,
        onSelected: (idx) => setState(() => _selectedTab = idx),
        items: const [
          EDispenNavItem(
            icon: Icons.home_outlined,
            activeIcon: Icons.home_rounded,
            label: 'Beranda',
          ),
          EDispenNavItem(
            icon: Icons.qr_code_2_rounded,
            label: 'Scan QR',
          ),
          EDispenNavItem(
            icon: Icons.schedule_outlined,
            activeIcon: Icons.schedule_rounded,
            label: 'Status',
          ),
          EDispenNavItem(
            icon: Icons.history_rounded,
            label: 'Riwayat',
          ),
          EDispenNavItem(
            icon: Icons.person_outline_rounded,
            activeIcon: Icons.person_rounded,
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildBerandaTab(GuruMapelDashboardDto dash, EDispenController ctrl) {
    final approvedItems = dash.approvedItems;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
      children: [
        const WebBreadcrumbRow(
          activeTitle: 'Beranda',
          roleBadge: 'Guru Mapel',
        ),
        WebHeroWelcomeBanner(
          greeting: 'Selamat Datang, Guru Mapel',
          name: widget.user.name,
          subtitle: 'Pindai QR Code dan pantau izin dispensasi siswa ACC Guru Piket.',
          ctaLabel: 'Scan QR',
          onCtaTap: () => setState(() => _selectedTab = 1),
        ),
        const SizedBox(height: 14),
        WebActionMenuCard(
          icon: Icons.qr_code_2_rounded,
          title: 'Scan QR Dispensasi',
          subtitle: 'Validasi QR Code izin resmi dari Guru Piket',
          onTap: () => setState(() => _selectedTab = 1),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: EDispenColors.roseTint,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.description_outlined,
                    size: 16,
                    color: EDispenColors.crimson,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Dispensasi ACC Terbaru',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: EDispenColors.textDark,
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: () => setState(() => _selectedTab = 2),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: EDispenColors.roseSoft,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: EDispenColors.roseBorder),
                ),
                child: const Text(
                  'Lihat Semua →',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: EDispenColors.crimson,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (approvedItems.isEmpty)
          const EmptyStateCard(
            title: 'Belum ada dispensasi ACC',
            subtitle: 'Belum ada izin dispensasi yang di-ACC Guru Piket.',
            icon: Icons.qr_code_2_rounded,
          )
        else
          Container(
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
            child: Column(
              children: List.generate(
                approvedItems.take(4).length,
                (index) {
                  final item = approvedItems[index];
                  final isLast = index == approvedItems.take(4).length - 1;
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: const BoxDecoration(
                                color: Color(0xFFE2E8F0),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.person_rounded,
                                color: Color(0xFF64748B),
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.studentName,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: EDispenColors.textDark,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${item.className ?? '-'} • ${item.reason}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: EDispenColors.textMuted,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${item.qrToken ?? '-'} • ${item.scannedByViewer ? 'Sudah Anda pindai' : 'Siap scan'}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF94A3B8),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: item.scannedByViewer
                                    ? const Color(0xFFEEF2FF)
                                    : const Color(0xFFE8F8ED),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                item.scannedByViewer ? 'Sudah Scan' : 'ACC Piket',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: item.scannedByViewer
                                      ? const Color(0xFF4338CA)
                                      : EDispenColors.approvedText,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            InkWell(
                              onTap: () => showDispensationDetailSheet(
                                context,
                                item: item,
                                controller: ctrl,
                              ),
                              customBorder: const CircleBorder(),
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: EDispenColors.roseSoft,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: EDispenColors.roseBorder),
                                ),
                                child: const Icon(
                                  Icons.visibility_outlined,
                                  size: 16,
                                  color: EDispenColors.crimson,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!isLast)
                        const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    ],
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildStatusTab(GuruMapelDashboardDto dash, EDispenController ctrl) {
    final approvedItems = dash.approvedItems;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
      children: [
        WebBreadcrumbRow(
          activeTitle: 'Status',
          roleBadge: 'Guru Mapel',
          onGoHome: () => setState(() => _selectedTab = 0),
        ),
        const WebPageHeaderCard(
          icon: Icons.schedule_rounded,
          title: 'STATUS DISPENSASI',
          subtitle: 'Daftar izin dispensasi siswa yang telah di-ACC Guru Piket',
        ),
        const SizedBox(height: 14),
        if (approvedItems.isEmpty)
          const EmptyStateCard(
            title: 'Belum ada dispensasi aktif',
            subtitle: 'Dispensasi yang disetujui Guru Piket akan tampil di sini.',
          )
        else
          ...approvedItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: EDispenColors.roseSoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.description_rounded,
                            color: EDispenColors.crimson,
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.studentName,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: EDispenColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${item.className ?? '-'} • ${item.reason}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: EDispenColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${item.date ?? '-'}${item.timeRange != null && item.timeRange!.isNotEmpty ? ' • ${item.timeRange}' : ''}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFF94A3B8),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: item.scannedByViewer
                                ? const Color(0xFFEEF2FF)
                                : const Color(0xFFE8F8ED),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            item.scannedByViewer ? 'Sudah Scan' : 'Siap Scan',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: item.scannedByViewer
                                  ? const Color(0xFF4338CA)
                                  : EDispenColors.approvedText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _GuruMapelStepper(scanned: item.scannedByViewer),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: EDispenColors.roseSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Kode QR: ${item.qrToken ?? '-'}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: EDispenColors.textMuted,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: () => showDispensationDetailSheet(
                            context,
                            item: item,
                            controller: ctrl,
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: EDispenColors.crimsonDark,
                            side: const BorderSide(color: EDispenColors.roseBorder),
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                            minimumSize: Size.zero,
                          ),
                          child: const Text(
                            'Lihat Detail →',
                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 6),
                        FilledButton(
                          onPressed: () {
                            if (item.qrToken != null) {
                              _manualTokenCtrl.text = item.qrToken!;
                              ctrl.lookupQr(item.qrToken!);
                            }
                            setState(() => _selectedTab = 1);
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: EDispenColors.crimson,
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                            minimumSize: Size.zero,
                          ),
                          child: Text(
                            item.scannedByViewer ? 'Sudah Dipindai' : 'Validasi QR',
                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildRiwayatTab(GuruMapelDashboardDto dash, EDispenController ctrl) {
    final List<DispensationDto> listToShow;
    if (_riwayatFilter == 'scanned') {
      final scannedIds = dash.myScans.map((s) => s.dispensationId).toSet();
      listToShow = dash.historyItems.where((i) => scannedIds.contains(i.id) || i.scannedByViewer).toList();
    } else if (_riwayatFilter == 'all') {
      listToShow = dash.historyItems;
    } else {
      listToShow = dash.historyItems.where((i) => i.status == _riwayatFilter).toList();
    }

    final grouped = <String, List<DispensationDto>>{};
    for (final item in listToShow) {
      final heading = (item.monthLabel != null && item.monthLabel!.trim().isNotEmpty)
          ? item.monthLabel!.toUpperCase()
          : 'PERIODE';
      grouped.putIfAbsent(heading, () => []).add(item);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
      children: [
        WebBreadcrumbRow(
          activeTitle: 'Riwayat',
          roleBadge: 'Guru Mapel',
          onGoHome: () => setState(() => _selectedTab = 0),
        ),
        const WebPageHeaderCard(
          icon: Icons.history_rounded,
          title: 'RIWAYAT PEMINDAIAN',
          subtitle: 'Riwayat hasil verifikasi QR & keputusan dispensasi siswa.',
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: GrStatSummaryCard(
                count: dash.stats.approved,
                label: 'Disetujui',
                approved: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GrStatSummaryCard(
                count: dash.stats.rejected,
                label: 'Ditolak',
                approved: false,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FilterChipRow(
          options: const [
            MapEntry('all', 'Semua'),
            MapEntry('scanned', 'Sudah Scan Saya'),
            MapEntry('approved', 'Disetujui'),
            MapEntry('rejected', 'Ditolak'),
          ],
          selectedKey: _riwayatFilter,
          onSelect: (m) => setState(() => _riwayatFilter = m),
        ),
        const SizedBox(height: 14),
        if (_riwayatFilter == 'scanned' && listToShow.isEmpty && dash.myScans.isNotEmpty)
          ...dash.myScans.map((s) => _GuruScanLogCard(scan: s))
        else if (listToShow.isEmpty)
          const EmptyStateCard(
            title: 'Belum ada riwayat pada filter ini',
            subtitle: 'Log scan dan keputusan dispensasi akan tampil di sini.',
            icon: Icons.history_rounded,
          )
        else
          ...grouped.entries.expand(
            (group) => [
              Padding(
                padding: const EdgeInsets.only(bottom: 10, top: 2),
                child: Text(
                  group.key,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: EDispenColors.textMuted,
                  ),
                ),
              ),
              ...group.value.map((item) {
                final cardKey = 'mapel-$_riwayatFilter-${item.id}';
                final expanded = !_collapsedHistoryKeys.contains(cardKey);
                final isApproved = item.status == 'approved';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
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
                    child: Column(
                      children: [
                        InkWell(
                          onTap: () => setState(() {
                            if (expanded) {
                              _collapsedHistoryKeys.add(cardKey);
                            } else {
                              _collapsedHistoryKeys.remove(cardKey);
                            }
                          }),
                          borderRadius: BorderRadius.circular(20),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: const BoxDecoration(
                                    color: EDispenColors.roseTint,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.person_rounded,
                                    color: EDispenColors.crimson,
                                    size: 21,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.studentName,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          color: EDispenColors.textDark,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${item.className ?? '-'} • ${item.reason}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: EDispenColors.textMuted,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.calendar_today_outlined,
                                            size: 12,
                                            color: Color(0xFF94A3B8),
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            item.date ?? '-',
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              color: Color(0xFF94A3B8),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: isApproved
                                        ? EDispenColors.approvedBg
                                        : EDispenColors.rejectedBg,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        item.statusLabel ?? (isApproved ? 'Disetujui' : 'Ditolak'),
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: isApproved
                                              ? EDispenColors.approvedText
                                              : EDispenColors.rejectedText,
                                        ),
                                      ),
                                      const SizedBox(width: 3),
                                      Icon(
                                        expanded
                                            ? Icons.keyboard_arrow_up_rounded
                                            : Icons.keyboard_arrow_down_rounded,
                                        size: 15,
                                        color: isApproved
                                            ? EDispenColors.approvedText
                                            : EDispenColors.rejectedText,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (expanded) ...[
                          const Divider(height: 1, color: Color(0xFFF1F5F9)),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color: isApproved
                                            ? EDispenColors.approvedText
                                            : EDispenColors.crimson,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        isApproved ? Icons.check_rounded : Icons.close_rounded,
                                        color: Colors.white,
                                        size: 14,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.deciderLabel ?? 'Guru Piket',
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                              color: EDispenColors.textDark,
                                            ),
                                          ),
                                          Text(
                                            item.decidedAt ?? item.submittedAt ?? '-',
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              color: EDispenColors.textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                OutlinedButton(
                                  onPressed: () => showDispensationDetailSheet(
                                    context,
                                    item: item,
                                    controller: ctrl,
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: EDispenColors.crimsonDark,
                                    side: const BorderSide(color: EDispenColors.roseBorder),
                                    shape: const StadiumBorder(),
                                    padding:
                                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                    minimumSize: Size.zero,
                                  ),
                                  child: const Text(
                                    'Lihat Detail →',
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
      ],
    );
  }

  Widget _buildScannerTab() {
    final ctrl = widget.controller;
    final scanned = ctrl.scannedDispensation;
    final quickTokens = widget.dashboard.approvedItems
        .where((i) => i.qrToken != null && i.qrToken!.isNotEmpty)
        .take(4)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WebBreadcrumbRow(
            activeTitle: 'Scan QR',
            roleBadge: 'Guru Mapel',
            onGoHome: () => setState(() => _selectedTab = 0),
          ),
          const WebPageHeaderCard(
            icon: Icons.qr_code_2_rounded,
            title: 'SCAN QR DISPENSASI',
            subtitle: 'Validasi QR Code resmi Guru Piket melalui kamera atau input kode token QR.',
          ),
          const SizedBox(height: 12),
          Container(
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Masukkan / Pilih Kode QR Aktif (Database Live)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: EDispenColors.textDark,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _manualTokenCtrl,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          hintText: 'DSP-2026-8790',
                          hintStyle: TextStyle(fontSize: 13.5, color: Color(0xFF94A3B8)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 48,
                      child: FilledButton(
                        onPressed: ctrl.isLookingUpQr || _manualTokenCtrl.text.trim().isEmpty
                            ? null
                            : () => ctrl.lookupQr(_manualTokenCtrl.text),
                        style: FilledButton.styleFrom(
                          backgroundColor: EDispenColors.crimson,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: ctrl.isLookingUpQr
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : const Text('Cek QR', style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ],
                ),
                if (quickTokens.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: quickTokens.map((item) {
                      final token = item.qrToken!;
                      final selected =
                          _manualTokenCtrl.text.trim().toUpperCase() == token.toUpperCase();
                      return GestureDetector(
                        onTap: () {
                          setState(() => _manualTokenCtrl.text = token);
                          ctrl.lookupQr(token);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: selected ? const Color(0xFF16A34A) : const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: selected ? const Color(0xFF16A34A) : const Color(0xFFBBF7D0),
                            ),
                          ),
                          child: Text(
                            '$token · ${item.studentName}',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: selected ? Colors.white : const Color(0xFF15803D),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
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
            child: Column(
              children: [
                GestureDetector(
                  onTap: _openCameraScanner,
                  child: Container(
                    width: double.infinity,
                    height: 230,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.sync_rounded, color: Colors.white, size: 18),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircleAvatar(radius: 3.5, backgroundColor: EDispenColors.greenDot),
                                  SizedBox(width: 6),
                                  Text(
                                    'Mode Input / Cepat QR',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 18),
                            ),
                          ],
                        ),
                        SizedBox(
                          width: 116,
                          height: 116,
                          child: CustomPaint(
                            painter: _QrFramePainter(),
                            child: Center(
                              child: Icon(
                                Icons.qr_code_2_rounded,
                                size: 78,
                                color: Colors.white.withValues(alpha: 0.25),
                              ),
                            ),
                          ),
                        ),
                        Text(
                          'Ketuk kotak QR untuk membuka kamera pemindai',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.72),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: _openCameraScanner,
                    style: FilledButton.styleFrom(
                      backgroundColor: EDispenColors.crimson,
                      shape: const StadiumBorder(),
                    ),
                    icon: const Icon(Icons.camera_alt_outlined, size: 19),
                    label: const Text(
                      'Scan Ulang / Muat Kamera',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (scanned != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: EDispenColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: EDispenColors.crimson, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: EDispenColors.crimson.withValues(alpha: 0.10),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Hasil Validasi QR',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: EDispenColors.crimsonDark,
                        ),
                      ),
                      StatusBadge(status: scanned.status, label: scanned.statusLabel),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    scanned.studentName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                      color: EDispenColors.textDark,
                    ),
                  ),
                  Text(
                    '${scanned.className ?? '-'} • NIS ${scanned.studentIdentity ?? '-'}',
                    style: const TextStyle(fontSize: 12, color: EDispenColors.textMuted),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: EDispenColors.roseSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          scanned.categoryLabel ?? scanned.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                            color: EDispenColors.crimsonDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(scanned.reason, style: const TextStyle(fontSize: 13)),
                        const SizedBox(height: 4),
                        Text(
                          'Tanggal: ${scanned.date ?? '-'} (${scanned.timeRange ?? '-'})',
                          style: const TextStyle(fontSize: 12, color: EDispenColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _subjectCtrl,
                    decoration: const InputDecoration(labelText: 'Mata Pelajaran Saat Ini'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _notesCtrl,
                    decoration: const InputDecoration(labelText: 'Catatan Guru Mapel (Opsional)'),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: ctrl.clearScannedDispensation,
                          style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
                          child: const Text('Tutup'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: FilledButton.icon(
                          onPressed: ctrl.isSubmitting
                              ? null
                              : () async {
                                  final token = scanned.qrToken ?? _manualTokenCtrl.text;
                                  final ok = await ctrl.recordQrScan(
                                    rawToken: token,
                                    subjectName: _subjectCtrl.text,
                                    notes: _notesCtrl.text,
                                  );
                                  if (ok && mounted) {
                                    _notesCtrl.clear();
                                    _manualTokenCtrl.clear();
                                  }
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: EDispenColors.approvedText,
                            shape: const StadiumBorder(),
                          ),
                          icon: const Icon(Icons.check_circle_outline, size: 16),
                          label: const Text(
                            'Konfirmasi Siswa',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GuruMapelStepper extends StatelessWidget {
  const _GuruMapelStepper({required this.scanned});

  final bool scanned;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          Row(
            children: [
              _stepCheckCircle(true),
              Expanded(child: Container(height: 2.5, color: EDispenColors.crimson)),
              _stepCheckCircle(true),
              Expanded(
                child: Container(
                  height: 2.5,
                  color: scanned ? EDispenColors.crimson : EDispenColors.inputBorder,
                ),
              ),
              _stepCheckCircle(scanned),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Diajukan',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: EDispenColors.textDark),
              ),
              const Text(
                'ACC Piket',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: EDispenColors.textDark),
              ),
              Text(
                'Scan Mapel',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: scanned ? FontWeight.w700 : FontWeight.w500,
                  color: scanned ? EDispenColors.textDark : EDispenColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stepCheckCircle(bool done) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: done ? EDispenColors.crimson : Colors.white,
        shape: BoxShape.circle,
        border: done ? null : Border.all(color: EDispenColors.inputBorder, width: 1.8),
      ),
      child: done ? const Icon(Icons.check_rounded, color: Colors.white, size: 14) : null,
    );
  }
}

class _QrFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = EDispenColors.crimson
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const c = 20.0;
    const r = 10.0;
    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(0, c)
        ..lineTo(0, r)
        ..quadraticBezierTo(0, 0, r, 0)
        ..lineTo(c, 0),
      paint,
    );
    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - c, 0)
        ..lineTo(size.width - r, 0)
        ..quadraticBezierTo(size.width, 0, size.width, r)
        ..lineTo(size.width, c),
      paint,
    );
    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height - c)
        ..lineTo(0, size.height - r)
        ..quadraticBezierTo(0, size.height, r, size.height)
        ..lineTo(c, size.height),
      paint,
    );
    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - c, size.height)
        ..lineTo(size.width - r, size.height)
        ..quadraticBezierTo(size.width, size.height, size.width, size.height - r)
        ..lineTo(size.width, size.height - c),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _QrCameraView extends StatefulWidget {
  const _QrCameraView({required this.onDetected});

  final ValueChanged<String> onDetected;

  @override
  State<_QrCameraView> createState() => _QrCameraViewState();
}

class _QrCameraViewState extends State<_QrCameraView> {
  final MobileScannerController _scannerController = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );
  bool _handled = false;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MobileScanner(
      controller: _scannerController,
      onDetect: (capture) {
        if (_handled) return;
        final raw = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
        if (raw != null && raw.trim().isNotEmpty) {
          _handled = true;
          widget.onDetected(raw.trim());
        }
      },
    );
  }
}

class _GuruScanLogCard extends StatelessWidget {
  const _GuruScanLogCard({required this.scan});

  final GuruScanItemDto scan;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: EDispenColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: EDispenColors.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    scan.studentName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                      color: EDispenColors.textDark,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: EDispenColors.roseSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    scan.qrToken ?? '-',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                      color: EDispenColors.crimsonDark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${scan.className ?? '-'} • ${scan.subjectName ?? 'Mapel'}',
              style: const TextStyle(fontSize: 12, color: EDispenColors.textMuted),
            ),
            if (scan.reason != null && scan.reason!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(scan.reason!, style: const TextStyle(fontSize: 13)),
            ],
            const SizedBox(height: 6),
            Text(
              'Waktu scan: ${scan.scannedAt ?? '-'}',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: EDispenColors.approvedText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
