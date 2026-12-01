import 'package:material_ui/material_ui.dart';

import '../models/edispen_models.dart';
import '../state/edispen_controller.dart';
import '../theme/edispen_theme.dart';
import '../widgets/common_widgets.dart';

class WaliKelasScreen extends StatefulWidget {
  const WaliKelasScreen({
    super.key,
    required this.user,
    required this.dashboard,
    required this.unreadCount,
    required this.controller,
  });

  final UserDto user;
  final WaliDashboardDto dashboard;
  final int unreadCount;
  final EDispenController controller;

  @override
  State<WaliKelasScreen> createState() => _WaliKelasScreenState();
}

class _WaliKelasScreenState extends State<WaliKelasScreen> {
  // Tabs: 0=Beranda, 1=Pengajuan, 2=Status, 3=Riwayat, 4=Profil
  // Extra sub-pages from Menu Utama / QuickMenu: 'students', 'reports'
  int _selectedTab = 0;
  String? _homeSubPage;

  String _studentQuery = '';
  String _requestQuery = '';
  String _requestFilter = 'all';
  String _statusQuery = '';
  String _statusFilter = 'all';
  String _historyQuery = '';
  String _historyFilter = 'all';
  String _selectedMonthValue = 'all';

  void _selectBottomTab(int idx) {
    setState(() {
      _selectedTab = idx;
      _homeSubPage = null;
    });
  }

  void _openSubPage(String subPage) {
    setState(() {
      _selectedTab = 0;
      _homeSubPage = subPage;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;

    return Scaffold(
      backgroundColor: EDispenColors.background,
      extendBody: true,
      appBar: EDispenTopBar(
        user: widget.user,
        unreadCount: widget.unreadCount,
        isRefreshing: ctrl.isRefreshing,
        controller: ctrl,
        onRefresh: ctrl.refresh,
        onGoHome: () => _selectBottomTab(0),
        quickMenuActions: [
          QuickMenuAction(
            icon: Icons.groups_outlined,
            label: 'Daftar Siswa',
            onTap: () => _openSubPage('students'),
          ),
          QuickMenuAction(
            icon: Icons.bar_chart_rounded,
            label: 'Laporan Kelas',
            onTap: () => _openSubPage('reports'),
          ),
        ],
        onOpenNotifications: () => showNotificationsModal(context, controller: ctrl),
        onOpenProfile: () => showProfileSheet(context, controller: ctrl),
      ),
      body: switch (_selectedTab) {
        0 => _homeSubPage == 'students'
            ? _buildStudentsPage()
            : _homeSubPage == 'reports'
                ? _buildReportsPage()
                : _buildHomeTab(),
        1 => _buildPengajuanTab(),
        2 => _buildStatusTab(),
        3 => _buildHistoryTab(),
        _ => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
            child: ProfileAccountSection(user: widget.user, controller: ctrl),
          ),
      },
      bottomNavigationBar: EDispenFloatingBottomNav(
        selectedIndex: _selectedTab,
        onSelected: _selectBottomTab,
        items: const [
          EDispenNavItem(
            icon: Icons.home_outlined,
            activeIcon: Icons.home_rounded,
            label: 'Beranda',
          ),
          EDispenNavItem(
            icon: Icons.note_add_outlined,
            activeIcon: Icons.note_add_rounded,
            label: 'Pengajuan',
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

  Widget _buildHomeTab() {
    final dash = widget.dashboard;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
      children: [
        const WebBreadcrumbRow(
          activeTitle: 'Beranda',
          roleBadge: 'Wali Kelas',
        ),
        WebHeroWelcomeBanner(
          greeting: 'Selamat Datang,',
          name: widget.user.name,
          subtitle: 'Wali Kelas • Pemantau Kelas',
          footerMetaTitle: 'Kelas: ${dash.className}',
          ctaLabel: 'Pantau Status',
          onCtaTap: () => _selectBottomTab(2),
        ),
        const SizedBox(height: 16),
        const Text(
          'Menu Utama',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: EDispenColors.textDark,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _WaliMenuGridCard(
                icon: Icons.fact_check_outlined,
                title: 'Pantau Pengajuan',
                subtitle: 'Pantau pengajuan menunggu Piket',
                onTap: () => _selectBottomTab(1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _WaliMenuGridCard(
                icon: Icons.groups_outlined,
                title: 'Daftar Siswa',
                subtitle: 'Lihat daftar siswa ${dash.className}',
                onTap: () => _openSubPage('students'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _WaliMenuGridCard(
                icon: Icons.bar_chart_rounded,
                title: 'Laporan Dispensasi',
                subtitle: 'Lihat ringkasan & unduh CSV/TXT',
                onTap: () => _openSubPage('reports'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _WaliMenuGridCard(
                icon: Icons.history_rounded,
                title: 'Riwayat Kelas',
                subtitle: 'Pantau keputusan Piket & bukti',
                onTap: () => _selectBottomTab(3),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const WebInfoBanner(
          title: '',
          message:
              'Persetujuan & penerbitan QR diputuskan oleh Guru Piket; Anda dapat memantau status siswa dan mengunduh laporan kelas kapan saja.',
        ),
      ],
    );
  }

  Widget _buildPengajuanTab() {
    final dash = widget.dashboard;
    final q = _requestQuery.trim().toLowerCase();
    final filtered = dash.items.where((i) {
      final mFilter = _requestFilter == 'all' || i.status == _requestFilter;
      final mSearch = q.isEmpty ||
          i.studentName.toLowerCase().contains(q) ||
          i.reason.toLowerCase().contains(q);
      return mFilter && mSearch;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
      children: [
        WebBreadcrumbRow(
          activeTitle: 'Pengajuan',
          roleBadge: 'Wali Kelas',
          onGoHome: () => _selectBottomTab(0),
        ),
        const WebPageHeaderCard(
          icon: Icons.description_outlined,
          title: 'PANTAUAN PENGAJUAN',
          subtitle: 'Pantau pengajuan dispensasi siswa di kelas Anda yang diproses oleh Guru Piket.',
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: WebTintedStatTile(
                value: '${dash.stats.total}',
                label: 'Total Pengajuan',
                backgroundColor: const Color(0xFFF1F5F9),
                valueColor: EDispenColors.textDark,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: WebTintedStatTile(
                value: '${dash.stats.pending}',
                label: 'Menunggu Piket',
                backgroundColor: EDispenColors.waitingBg,
                valueColor: EDispenColors.waitingText,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: WebTintedStatTile(
                value: '${dash.stats.approved}',
                label: 'Disetujui',
                backgroundColor: const Color(0xFFE8F8ED),
                valueColor: EDispenColors.approvedText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          onChanged: (v) => setState(() => _requestQuery = v),
          decoration: const InputDecoration(
            hintText: 'Cari nama siswa atau keperluan...',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 10),
        FilterChipRow(
          options: const [
            MapEntry('all', 'Semua'),
            MapEntry('pending', 'Menunggu'),
            MapEntry('approved', 'Disetujui'),
            MapEntry('rejected', 'Ditolak'),
          ],
          selectedKey: _requestFilter,
          onSelect: (f) => setState(() => _requestFilter = f),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          const EmptyStateCard(
            title: 'Tidak ada pengajuan yang sesuai',
            subtitle: 'Ubah kata kunci pencarian atau filter status di atas.',
          )
        else
          ...filtered.map((item) => _buildWaliRequestCard(item)),
      ],
    );
  }

  Widget _buildStatusTab() {
    final dash = widget.dashboard;
    final q = _statusQuery.trim().toLowerCase();
    final filtered = dash.items.where((i) {
      final mFilter = _statusFilter == 'all' || i.status == _statusFilter;
      final mSearch = q.isEmpty ||
          i.studentName.toLowerCase().contains(q) ||
          i.reason.toLowerCase().contains(q);
      return mFilter && mSearch;
    }).toList();

    final total = dash.stats.total.clamp(0, 99999);
    final pendingPct = total > 0 ? dash.stats.pending / total : 0.0;
    final approvedPct = total > 0 ? dash.stats.approved / total : 0.0;
    final rejectedPct = total > 0 ? dash.stats.rejected / total : 0.0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
      children: [
        WebBreadcrumbRow(
          activeTitle: 'Status',
          roleBadge: 'Wali Kelas',
          onGoHome: () => _selectBottomTab(0),
        ),
        const WebPageHeaderCard(
          icon: Icons.schedule_rounded,
          title: 'STATUS DISPENSASI',
          subtitle: 'Pantau perkembangan status & validasi QR siswa di kelas Anda.',
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: EDispenColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: EDispenColors.borderSubtle),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: EDispenColors.roseTint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person_rounded, color: EDispenColors.crimson, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${widget.user.name} • ${dash.className}',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: EDispenColors.textDark,
                      ),
                    ),
                    const Text(
                      'Wali Kelas · SMK Telkom Purwokerto',
                      style: TextStyle(fontSize: 11.5, color: EDispenColors.textMuted),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: EDispenColors.roseSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      '${dash.studentCount}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: EDispenColors.crimson,
                      ),
                    ),
                    const Text(
                      'Siswa',
                      style: TextStyle(fontSize: 10.5, color: EDispenColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: WebTintedStatTile(
                value: '${dash.stats.total}',
                label: 'Total',
                backgroundColor: const Color(0xFFF1F5F9),
                valueColor: EDispenColors.textDark,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: WebTintedStatTile(
                value: '${dash.stats.pending}',
                label: 'Menunggu',
                backgroundColor: EDispenColors.waitingBg,
                valueColor: EDispenColors.waitingText,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: WebTintedStatTile(
                value: '${dash.stats.approved}',
                label: 'Disetujui',
                backgroundColor: const Color(0xFFE8F8ED),
                valueColor: EDispenColors.approvedText,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: WebTintedStatTile(
                value: '${dash.stats.rejected}',
                label: 'Ditolak',
                backgroundColor: EDispenColors.roseSoft,
                valueColor: EDispenColors.crimson,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: EDispenColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: EDispenColors.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'RINGKASAN PENGAJUAN',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: EDispenColors.textDark,
                    ),
                  ),
                  Text(
                    'Total ${dash.stats.total} Dispensasi',
                    style: const TextStyle(fontSize: 11.5, color: EDispenColors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: SizedBox(
                  height: 8,
                  child: Row(
                    children: [
                      if (pendingPct > 0)
                        Expanded(
                          flex: (pendingPct * 1000).round().clamp(1, 1000),
                          child: Container(color: const Color(0xFFF59E0B)),
                        ),
                      if (approvedPct > 0)
                        Expanded(
                          flex: (approvedPct * 1000).round().clamp(1, 1000),
                          child: Container(color: EDispenColors.approvedText),
                        ),
                      if (rejectedPct > 0)
                        Expanded(
                          flex: (rejectedPct * 1000).round().clamp(1, 1000),
                          child: Container(color: EDispenColors.crimson),
                        ),
                      if (total == 0)
                        Expanded(child: Container(color: const Color(0xFFE2E8F0))),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  _LegendDot(color: const Color(0xFFF59E0B), label: 'Menunggu (${dash.stats.pending})'),
                  _LegendDot(color: EDispenColors.approvedText, label: 'Disetujui (${dash.stats.approved})'),
                  _LegendDot(color: EDispenColors.crimson, label: 'Ditolak (${dash.stats.rejected})'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          onChanged: (v) => setState(() => _statusQuery = v),
          decoration: const InputDecoration(
            hintText: 'Cari nama siswa...',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 10),
        FilterChipRow(
          options: const [
            MapEntry('all', 'Semua'),
            MapEntry('pending', 'Menunggu'),
            MapEntry('approved', 'Disetujui'),
            MapEntry('rejected', 'Ditolak'),
          ],
          selectedKey: _statusFilter,
          onSelect: (f) => setState(() => _statusFilter = f),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          const EmptyStateCard(
            title: 'Tidak ada status dispensasi',
            subtitle: 'Tidak ada pengajuan yang sesuai dengan filter ini.',
          )
        else
          ...filtered.map((item) => _buildWaliStatusCard(item)),
      ],
    );
  }

  Widget _buildWaliRequestCard(DispensationDto item) {
    return Padding(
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
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: EDispenColors.roseTint,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person_rounded, color: EDispenColors.crimson, size: 20),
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
                      Text(
                        'NIS: ${item.studentIdentity ?? '-'} • ${item.className ?? '-'}',
                        style: const TextStyle(fontSize: 11.5, color: EDispenColors.textMuted),
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: item.status, label: item.statusLabel),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.description_outlined, size: 15, color: EDispenColors.crimson),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    item.reason,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: EDispenColors.textDark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.schedule_rounded, size: 14, color: EDispenColors.textMuted),
                const SizedBox(width: 6),
                Text(
                  '${item.date ?? '-'}${item.timeRange != null && item.timeRange!.isNotEmpty ? ' • ${item.timeRange}' : ''}',
                  style: const TextStyle(fontSize: 12, color: EDispenColors.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    item.deciderName != null
                        ? 'Piket: ${item.deciderName}'
                        : 'Menunggu Guru Piket',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontStyle: FontStyle.italic,
                      color: EDispenColors.textMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => showDispensationDetailSheet(
                    context,
                    item: item,
                    controller: widget.controller,
                    onShowQr: item.status == 'approved'
                        ? () => showQrCodeDialog(
                              context,
                              item: item,
                              onDownloadReceipt: () => widget.controller.downloadAndShare(
                                item.receiptUrl,
                                'bukti_${item.qrToken ?? item.id}.txt',
                              ),
                            )
                        : null,
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: EDispenColors.crimsonDark,
                    side: const BorderSide(color: EDispenColors.roseBorder),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    minimumSize: Size.zero,
                  ),
                  child: const Text(
                    'Lihat Detail →',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWaliStatusCard(DispensationDto item) {
    var completeCount = 1;
    if (item.status == 'approved') {
      completeCount = item.isScanned ? 4 : 3;
    } else if (item.status == 'rejected') {
      completeCount = 2;
    }
    const stages = ['Diajukan', 'Guru Piket', 'QR Aktif', 'Scan Mapel'];

    return Padding(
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
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: EDispenColors.roseTint,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person_rounded, color: EDispenColors.crimson, size: 20),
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
                      Text(
                        '${item.reason} • ${item.date ?? '-'}',
                        style: const TextStyle(fontSize: 12, color: EDispenColors.textMuted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: item.status, label: item.statusLabel),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: List.generate(stages.length * 2 - 1, (i) {
                if (i.isOdd) {
                  final stepIdx = i ~/ 2;
                  final lineActive = stepIdx + 1 < completeCount;
                  return Expanded(
                    child: Container(
                      height: 2.5,
                      color: lineActive ? EDispenColors.crimson : EDispenColors.inputBorder,
                    ),
                  );
                }
                final stepIdx = i ~/ 2;
                final done = stepIdx < completeCount;
                final current = item.status == 'pending' && stepIdx == 1;
                final rejected = item.status == 'rejected' && stepIdx == 1;

                return Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: rejected
                        ? EDispenColors.crimson
                        : done
                            ? EDispenColors.crimson
                            : Colors.white,
                    shape: BoxShape.circle,
                    border: current
                        ? Border.all(color: EDispenColors.crimson, width: 2)
                        : (!done ? Border.all(color: EDispenColors.inputBorder, width: 1.6) : null),
                  ),
                  alignment: Alignment.center,
                  child: done
                      ? Icon(
                          rejected ? Icons.close_rounded : Icons.check_rounded,
                          color: Colors.white,
                          size: 13,
                        )
                      : current
                          ? Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: EDispenColors.crimson,
                                shape: BoxShape.circle,
                              ),
                            )
                          : null,
                );
              }),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(stages.length, (idx) {
                final active = idx < completeCount || (item.status == 'pending' && idx == 1);
                return Text(
                  stages[idx],
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active ? EDispenColors.textDark : EDispenColors.textMuted,
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: EDispenColors.roseSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item.status == 'pending'
                          ? 'Menunggu keputusan Guru Piket'
                          : item.status == 'approved'
                              ? (item.isScanned
                                  ? 'Sudah discan Guru Mapel'
                                  : 'QR Aktif (${item.qrToken ?? '-'})')
                              : 'Ditolak: ${item.rejectReason ?? '-'}',
                      style: const TextStyle(fontSize: 11.5, color: EDispenColors.textDark),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => showDispensationDetailSheet(
                      context,
                      item: item,
                      controller: widget.controller,
                      onShowQr: item.status == 'approved'
                          ? () => showQrCodeDialog(
                                context,
                                item: item,
                                onDownloadReceipt: () => widget.controller.downloadAndShare(
                                  item.receiptUrl,
                                  'bukti_${item.qrToken ?? item.id}.txt',
                                ),
                              )
                          : null,
                    ),
                    child: const Text(
                      'Detail →',
                      style: TextStyle(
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
    );
  }

  Widget _buildStudentsPage() {
    final dash = widget.dashboard;
    final q = _studentQuery.trim().toLowerCase();
    final filtered = q.isEmpty
        ? dash.students
        : dash.students
            .where((s) =>
                s.name.toLowerCase().contains(q) || (s.nis?.toLowerCase().contains(q) ?? false))
            .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
      children: [
        WebBreadcrumbRow(
          activeTitle: 'Daftar Siswa',
          roleBadge: 'Wali Kelas',
          onGoHome: () => _selectBottomTab(0),
        ),
        WebPageHeaderCard(
          icon: Icons.groups_rounded,
          title: 'Daftar Siswa',
          subtitle:
              'Kelas ${dash.className} • ${dash.studentCount} Siswa Aktif (${dash.maleCount} L / ${dash.femaleCount} P)',
          onBack: () => _selectBottomTab(0),
        ),
        const SizedBox(height: 12),
        TextField(
          onChanged: (v) => setState(() => _studentQuery = v),
          decoration: const InputDecoration(
            hintText: 'Cari nama atau NIS siswa...',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          const EmptyStateCard(
            title: 'Siswa tidak ditemukan',
            subtitle: 'Ubah kata kunci pencarian nama atau NIS.',
            icon: Icons.groups_outlined,
          )
        else
          ...filtered.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: EDispenColors.surface,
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
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: EDispenColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'NIS ${s.nis ?? '-'} • ${s.genderLabel ?? s.gender ?? '-'}',
                            style: const TextStyle(fontSize: 12, color: EDispenColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: EDispenColors.approvedBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${s.approved} ACC',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: EDispenColors.approvedText,
                        ),
                      ),
                    ),
                    if (s.pending > 0) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: EDispenColors.waitingBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${s.pending} Pending',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: EDispenColors.waitingText,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHistoryTab() {
    final dash = widget.dashboard;
    final months = dash.months.any((m) => m.value == 'all')
        ? dash.months
        : [const MonthOptionDto(value: 'all', label: 'Semua Bulan'), ...dash.months];

    final currentMonthVal =
        months.any((m) => m.value == _selectedMonthValue) ? _selectedMonthValue : months.first.value;
    final currentMonthObj = months.firstWhere((m) => m.value == currentMonthVal);

    final finished = dash.items.where((i) => i.status == 'approved' || i.status == 'rejected').toList();
    final monthScoped = currentMonthVal == 'all'
        ? finished
        : finished.where((i) => i.monthKey == currentMonthVal).toList();

    final approvedCount = monthScoped.where((i) => i.status == 'approved').length;
    final rejectedCount = monthScoped.where((i) => i.status == 'rejected').length;

    final hq = _historyQuery.trim().toLowerCase();
    final filtered = monthScoped.where((i) {
      final mFilter = _historyFilter == 'all' || i.status == _historyFilter;
      final mSearch = hq.isEmpty ||
          i.studentName.toLowerCase().contains(hq) ||
          i.reason.toLowerCase().contains(hq);
      return mFilter && mSearch;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
      children: [
        WebBreadcrumbRow(
          activeTitle: 'Riwayat',
          roleBadge: 'Wali Kelas',
          onGoHome: () => _selectBottomTab(0),
        ),
        const WebPageHeaderCard(
          icon: Icons.history_rounded,
          title: 'RIWAYAT DISPENSASI',
          subtitle: 'Pantau riwayat pengajuan siswa di kelas Anda yang sudah diputuskan Guru Piket.',
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: GrStatSummaryCard(
                count: approvedCount,
                label: 'Disetujui',
                approved: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GrStatSummaryCard(
                count: rejectedCount,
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
            MapEntry('approved', 'Disetujui'),
            MapEntry('rejected', 'Ditolak'),
          ],
          selectedKey: _historyFilter,
          onSelect: (f) => setState(() => _historyFilter = f),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: TextField(
                onChanged: (v) => setState(() => _historyQuery = v),
                decoration: const InputDecoration(
                  hintText: 'Cari nama siswa...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: DropdownButtonFormField<String>(
                initialValue: currentMonthVal,
                isExpanded: true,
                items: months
                    .map((m) => DropdownMenuItem<String>(value: m.value, child: Text(m.label, overflow: TextOverflow.ellipsis)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedMonthValue = v);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          (currentMonthObj.heading ?? currentMonthObj.label).toUpperCase(),
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
            color: EDispenColors.textMuted,
          ),
        ),
        const SizedBox(height: 10),
        if (filtered.isEmpty)
          const EmptyStateCard(
            title: 'Belum ada riwayat pada periode/filter ini',
            subtitle: 'Keputusan pengajuan siswa di kelas Anda akan tampil di sini.',
            icon: Icons.history_rounded,
          )
        else
          ...filtered.map((item) => _buildWaliRequestCard(item)),
      ],
    );
  }

  Widget _buildReportsPage() {
    final dash = widget.dashboard;
    final months = dash.months.any((m) => m.value == 'all')
        ? dash.months
        : [const MonthOptionDto(value: 'all', label: 'Semua Periode'), ...dash.months];

    final currentValue =
        months.any((m) => m.value == _selectedMonthValue) ? _selectedMonthValue : months.first.value;
    final currentMonth = months.firstWhere((m) => m.value == currentValue);

    final filteredItems = currentValue == 'all'
        ? dash.items
        : dash.items.where((i) => i.monthKey == currentValue).toList();

    final maxCategory = dash.categoryBreakdown.isEmpty
        ? 1
        : dash.categoryBreakdown.map((e) => e.count).reduce((a, b) => a > b ? a : b).clamp(1, 9999);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WebBreadcrumbRow(
            activeTitle: 'Laporan',
            roleBadge: 'Wali Kelas',
            onGoHome: () => _selectBottomTab(0),
          ),
          WebPageHeaderCard(
            icon: Icons.bar_chart_rounded,
            title: 'Laporan Dispensasi Kelas',
            subtitle: 'Rekapitulasi kelas ${dash.className}',
            onBack: () => _selectBottomTab(0),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: WebTintedStatTile(
                  value: '${dash.stats.total}',
                  label: 'Total',
                  backgroundColor: const Color(0xFFF1F5F9),
                  valueColor: EDispenColors.textDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: WebTintedStatTile(
                  value: '${dash.stats.pending}',
                  label: 'Menunggu',
                  backgroundColor: EDispenColors.waitingBg,
                  valueColor: EDispenColors.waitingText,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: WebTintedStatTile(
                  value: '${dash.stats.approved}',
                  label: 'Disetujui',
                  backgroundColor: const Color(0xFFE8F8ED),
                  valueColor: EDispenColors.approvedText,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: WebTintedStatTile(
                  value: '${dash.stats.rejected}',
                  label: 'Ditolak',
                  backgroundColor: EDispenColors.roseSoft,
                  valueColor: EDispenColors.crimson,
                ),
              ),
            ],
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
                  color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: currentValue,
                  decoration: const InputDecoration(labelText: 'Periode Laporan'),
                  items: months
                      .map((m) => DropdownMenuItem<String>(value: m.value, child: Text(m.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedMonthValue = v);
                  },
                ),
                const SizedBox(height: 10),
                Text(
                  'Total ${filteredItems.length} pengajuan pada periode ${currentMonth.label}',
                  style: const TextStyle(fontSize: 13, color: EDispenColors.textMuted),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: widget.controller.isSubmitting
                        ? null
                        : () => widget.controller.downloadAndShare(
                              '/wali/reports/export?format=csv&month=$currentValue',
                              'laporan_dispensasi_$currentValue.csv',
                            ),
                    style: FilledButton.styleFrom(
                      backgroundColor: EDispenColors.crimson,
                      shape: const StadiumBorder(),
                    ),
                    icon: const Icon(Icons.download_outlined, size: 17),
                    label: const Text(
                      'Unduh Rekap Laporan (CSV / Excel)',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: widget.controller.isSubmitting
                        ? null
                        : () => widget.controller.downloadAndShare(
                              '/wali/reports/export?format=txt&month=$currentValue',
                              'laporan_dispensasi_$currentValue.txt',
                            ),
                    style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
                    icon: const Icon(Icons.download_outlined, size: 16),
                    label: const Text(
                      'Unduh Ringkasan Laporan (.TXT)',
                      style: TextStyle(fontSize: 12.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (dash.categoryBreakdown.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: EDispenColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: EDispenColors.borderSubtle),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ringkasan Kategori Dispensasi',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: EDispenColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...dash.categoryBreakdown.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(entry.label, style: const TextStyle(fontSize: 12.5)),
                              Text(
                                '${entry.count}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: EDispenColors.crimsonDark,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value: entry.count / maxCategory,
                            color: EDispenColors.crimson,
                            backgroundColor: EDispenColors.roseSoft,
                            minHeight: 7,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ],
                      ),
                    ),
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

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 11.5, color: EDispenColors.textMuted),
        ),
      ],
    );
  }
}

class _WaliMenuGridCard extends StatelessWidget {
  const _WaliMenuGridCard({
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
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 14,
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
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: EDispenColors.roseTint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: EDispenColors.crimson, size: 21),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: EDispenColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 11, color: EDispenColors.textMuted),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
