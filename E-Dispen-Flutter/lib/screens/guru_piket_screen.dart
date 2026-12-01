import 'package:material_ui/material_ui.dart';

import '../models/edispen_models.dart';
import '../state/edispen_controller.dart';
import '../theme/edispen_theme.dart';
import '../widgets/common_widgets.dart';

class GuruPiketScreen extends StatefulWidget {
  const GuruPiketScreen({
    super.key,
    required this.user,
    required this.dashboard,
    required this.unreadCount,
    required this.controller,
  });

  final UserDto user;
  final PiketDashboardDto dashboard;
  final int unreadCount;
  final EDispenController controller;

  @override
  State<GuruPiketScreen> createState() => _GuruPiketScreenState();
}

class _GuruPiketScreenState extends State<GuruPiketScreen> {
  int _selectedTab = 0;
  String _searchQuery = '';
  String _pengajuanFilter = 'pending';
  String _historyFilter = 'all';
  final Set<String> _collapsedHistoryKeys = {};

  bool _matchesSearch(DispensationDto item) {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return true;
    return item.studentName.toLowerCase().contains(q) ||
        (item.className?.toLowerCase().contains(q) ?? false) ||
        item.reason.toLowerCase().contains(q) ||
        (item.qrToken?.toLowerCase().contains(q) ?? false);
  }

  Future<void> _showApproveDialog(DispensationDto item) async {
    final timeCtrl = TextEditingController(text: item.timeRange ?? '');
    final noteCtrl = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Setujui & Terbitkan QR'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${item.studentName} (${item.className ?? '-'})',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: timeCtrl,
              decoration: const InputDecoration(labelText: 'Jam Berlaku (Opsional)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: noteCtrl,
              minLines: 2,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Catatan Piket (Opsional)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: EDispenColors.approvedText),
            child: const Text('Setujui'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final approved = await widget.controller.approveDispensation(
        id: item.id,
        timeRange: timeCtrl.text,
        decisionNote: noteCtrl.text,
      );
      if (approved != null && mounted) {
        showQrCodeDialog(
          context,
          item: approved,
          onDownloadReceipt: () => widget.controller.downloadAndShare(
            approved.receiptUrl,
            'bukti_${approved.qrToken ?? approved.id}.txt',
          ),
        );
      }
    }
    timeCtrl.dispose();
    noteCtrl.dispose();
  }

  Future<void> _showRejectDialog(DispensationDto item) async {
    final reasonCtrl = TextEditingController();
    const templates = ['Bukti kurang jelas', 'Jadwal bentrok', 'Data tidak sesuai'];

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final valid = reasonCtrl.text.trim().length >= 5;
          return AlertDialog(
            title: const Text('Tolak Pengajuan'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item.studentName} — ${item.reason}',
                  style: const TextStyle(fontSize: 12, color: EDispenColors.textMuted),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: reasonCtrl,
                  minLines: 2,
                  maxLines: 3,
                  onChanged: (_) => setModalState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Alasan Penolakan (min. 5 karakter)',
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: templates
                      .map(
                        (t) => ActionChip(
                          label: Text(t, style: const TextStyle(fontSize: 11)),
                          onPressed: () {
                            reasonCtrl.text = t;
                            setModalState(() {});
                          },
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Batal')),
              FilledButton(
                onPressed: valid ? () => Navigator.of(ctx).pop(true) : null,
                style: FilledButton.styleFrom(backgroundColor: EDispenColors.rejectedText),
                child: const Text('Tolak Pengajuan'),
              ),
            ],
          );
        },
      ),
    );

    if (confirmed == true) {
      await widget.controller.rejectDispensation(
        id: item.id,
        rejectReason: reasonCtrl.text,
      );
    }
    reasonCtrl.dispose();
  }

  void _openPiketDetailSheet(DispensationDto item) {
    final ctrl = widget.controller;
    final isPending = item.status == 'pending';
    final isApproved = item.status == 'approved';

    showDispensationDetailSheet(
      context,
      item: item,
      controller: ctrl,
      onShowQr: isApproved
          ? () => showQrCodeDialog(
                context,
                item: item,
                onDownloadReceipt: () => ctrl.downloadAndShare(
                  item.receiptUrl,
                  'bukti_${item.qrToken ?? item.id}.txt',
                ),
              )
          : null,
      customActionFooter: isPending
          ? Column(
              children: [
                const WebInfoBanner(
                  title: '',
                  message: 'Jika disetujui, QR Code dibuat otomatis oleh sistem.',
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      _showApproveDialog(item);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: EDispenColors.approvedText,
                      shape: const StadiumBorder(),
                    ),
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: const Text(
                      'SETUJUI & TERBITKAN QR',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      _showRejectDialog(item);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: EDispenColors.rejectedText,
                      side: const BorderSide(color: EDispenColors.roseBorder),
                      shape: const StadiumBorder(),
                    ),
                    icon: const Icon(Icons.close_rounded, size: 17),
                    label: const Text(
                      'TOLAK PENGAJUAN',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final items = widget.dashboard.items;
    final pengajuanItems = items
        .where((i) => (_pengajuanFilter == 'all' || i.status == _pengajuanFilter) && _matchesSearch(i))
        .toList();
    final activeQrItems = items
        .where((i) => i.status == 'approved' && (i.qrToken?.isNotEmpty ?? false) && _matchesSearch(i))
        .toList();
    final decidedItems = items
        .where((i) => (i.status == 'approved' || i.status == 'rejected') && _matchesSearch(i))
        .toList();
    final historyItems = decidedItems
        .where((i) => _historyFilter == 'all' || i.status == _historyFilter)
        .toList();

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
            icon: Icons.inbox_outlined,
            label: 'Pengajuan Dispensasi',
            onTap: () => setState(() => _selectedTab = 1),
          ),
          QuickMenuAction(
            icon: Icons.qr_code_2_rounded,
            label: 'QR Dispen',
            onTap: () => setState(() => _selectedTab = 2),
          ),
        ],
        onOpenNotifications: () => showNotificationsModal(context, controller: ctrl),
        onOpenProfile: () => showProfileSheet(context, controller: ctrl),
      ),
      body: switch (_selectedTab) {
        0 => _buildBerandaTab(items),
        1 => _buildPengajuanTab(pengajuanItems),
        2 => _buildQrTab(activeQrItems),
        3 => _buildRiwayatTab(decidedItems, historyItems),
        _ => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
            child: ProfileAccountSection(user: widget.user, controller: ctrl),
          ),
      },
      bottomNavigationBar: EDispenFloatingBottomNav(
        selectedIndex: _selectedTab,
        onSelected: (idx) => setState(() => _selectedTab = idx),
        items: [
          const EDispenNavItem(
            icon: Icons.home_outlined,
            activeIcon: Icons.home_rounded,
            label: 'Beranda',
          ),
          EDispenNavItem(
            icon: Icons.inbox_outlined,
            activeIcon: Icons.inbox_rounded,
            label: 'Pengajuan',
            badgeCount: widget.dashboard.stats.pending,
          ),
          const EDispenNavItem(
            icon: Icons.qr_code_2_rounded,
            label: 'QR Dispen',
          ),
          const EDispenNavItem(
            icon: Icons.history_rounded,
            label: 'Riwayat',
          ),
          const EDispenNavItem(
            icon: Icons.person_outline_rounded,
            activeIcon: Icons.person_rounded,
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildBerandaTab(List<DispensationDto> items) {
    final stats = widget.dashboard.stats;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
      children: [
        const WebBreadcrumbRow(
          activeTitle: 'Beranda',
          roleBadge: 'Guru Piket',
        ),
        WebHeroWelcomeBanner(
          greeting: 'Selamat Datang,',
          name: widget.user.name,
          subtitle: 'Guru Piket • Pemutus & Penerbit QR',
          footerMetaTitle: 'Jadwal Piket: ${widget.user.dutySchedule ?? 'Aktif'}',
          ctaLabel: 'Lihat Pengajuan',
          onCtaTap: () => setState(() => _selectedTab = 1),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: WebTintedStatTile(
                value: '${items.length}',
                label: 'Total Pengajuan',
                backgroundColor: EDispenColors.roseSoft,
                valueColor: EDispenColors.crimson,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: WebTintedStatTile(
                value: '${stats.pending}',
                label: 'Menunggu Pemeriksaan',
                backgroundColor: EDispenColors.waitingBg,
                valueColor: EDispenColors.waitingText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: WebTintedStatTile(
                value: '${stats.approved}',
                label: 'Disetujui',
                backgroundColor: const Color(0xFFE8F8ED),
                valueColor: EDispenColors.approvedText,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: WebTintedStatTile(
                value: '${stats.rejected}',
                label: 'Ditolak',
                backgroundColor: EDispenColors.roseSoft,
                valueColor: EDispenColors.crimson,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Pengajuan Terbaru',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: EDispenColors.textDark,
              ),
            ),
            GestureDetector(
              onTap: () => setState(() => _selectedTab = 1),
              child: const Text(
                'Lihat Semua',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: EDispenColors.crimson,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (items.isEmpty)
          const EmptyStateCard(
            title: 'Belum ada pengajuan dispensasi',
            subtitle: 'Seluruh pengajuan siswa akan tampil otomatis di sini.',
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
                items.take(4).length,
                (index) {
                  final item = items[index];
                  final isLast = index == items.take(4).length - 1;
                  return Column(
                    children: [
                      InkWell(
                        onTap: () => _openPiketDetailSheet(item),
                        borderRadius: BorderRadius.vertical(
                          top: index == 0 ? const Radius.circular(20) : Radius.zero,
                          bottom: isLast ? const Radius.circular(20) : Radius.zero,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: const BoxDecoration(
                                  color: EDispenColors.roseTint,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  item.studentInitials ?? 'SW',
                                  style: const TextStyle(
                                    color: EDispenColors.crimson,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                  ),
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
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              StatusBadge(status: item.status, label: item.statusLabel),
                            ],
                          ),
                        ),
                      ),
                      if (!isLast) const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    ],
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPengajuanTab(List<DispensationDto> items) {
    final stats = widget.dashboard.stats;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
      children: [
        WebBreadcrumbRow(
          activeTitle: 'Pengajuan',
          roleBadge: 'Guru Piket',
          onGoHome: () => setState(() => _selectedTab = 0),
        ),
        const WebPageHeaderCard(
          icon: Icons.description_outlined,
          title: 'PENGAJUAN DISPENSASI',
          subtitle: 'Putuskan pengajuan siswa & terbitkan QR Code otomatis.',
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: WebTintedStatTile(
                value: '${stats.pending}',
                label: 'Menunggu',
                backgroundColor: EDispenColors.waitingBg,
                valueColor: EDispenColors.waitingText,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: WebTintedStatTile(
                value: '${stats.approved}',
                label: 'Disetujui',
                backgroundColor: const Color(0xFFE8F8ED),
                valueColor: EDispenColors.approvedText,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: WebTintedStatTile(
                value: '${stats.rejected}',
                label: 'Ditolak',
                backgroundColor: EDispenColors.roseSoft,
                valueColor: EDispenColors.crimson,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          onChanged: (v) => setState(() => _searchQuery = v),
          decoration: const InputDecoration(
            hintText: 'Cari nama siswa atau kelas...',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 10),
        FilterChipRow(
          options: [
            const MapEntry('all', 'Semua'),
            MapEntry('pending', 'Menunggu (${stats.pending})'),
            MapEntry('approved', 'Disetujui (${stats.approved})'),
            MapEntry('rejected', 'Ditolak (${stats.rejected})'),
          ],
          selectedKey: _pengajuanFilter,
          onSelect: (f) => setState(() => _pengajuanFilter = f),
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          const EmptyStateCard(
            title: 'Tidak ditemukan pengajuan dispensasi',
            subtitle: 'Ubah filter atau kata kunci pencarian.',
          )
        else
          ...items.map((item) => _buildPpCard(item)),
      ],
    );
  }

  Widget _buildPpCard(DispensationDto item) {
    final isPending = item.status == 'pending';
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
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    color: EDispenColors.roseTint,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person_rounded, color: EDispenColors.crimson, size: 21),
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
                        style: const TextStyle(fontSize: 12, color: EDispenColors.textMuted),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 12,
                            color: Color(0xFF94A3B8),
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              '${item.date ?? '-'}${item.timeRange != null && item.timeRange!.isNotEmpty ? ' • ${item.timeRange}' : ''}',
                              style: const TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                StatusBadge(status: item.status, label: item.statusLabel),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'NIS ${item.studentIdentity ?? '-'}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: EDispenColors.textMuted,
                  ),
                ),
                FilledButton(
                  onPressed: () => _openPiketDetailSheet(item),
                  style: FilledButton.styleFrom(
                    backgroundColor: isPending ? EDispenColors.crimson : EDispenColors.roseSoft,
                    foregroundColor: isPending ? Colors.white : EDispenColors.crimsonDark,
                    elevation: 0,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    minimumSize: Size.zero,
                  ),
                  child: Text(
                    isPending ? 'Lihat Detail & Putuskan →' : 'Lihat Detail →',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQrTab(List<DispensationDto> activeQrItems) {
    final stats = widget.dashboard.stats;
    final ctrl = widget.controller;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
      children: [
        WebBreadcrumbRow(
          activeTitle: 'QR Dispen',
          roleBadge: 'Guru Piket',
          onGoHome: () => setState(() => _selectedTab = 0),
        ),
        const WebPageHeaderCard(
          icon: Icons.qr_code_2_rounded,
          title: 'QR Dispen',
          subtitle: 'Daftar QR Code dispensasi resmi yang telah diterbitkan.',
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: WebTintedStatTile(
                value: '${stats.qrActive}',
                label: 'QR Aktif',
                backgroundColor: const Color(0xFFE8F8ED),
                valueColor: EDispenColors.approvedText,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: WebTintedStatTile(
                value: '${stats.qrUsed}',
                label: 'Sudah Dipindai',
                backgroundColor: const Color(0xFFF1F5F9),
                valueColor: EDispenColors.textDark,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: WebTintedStatTile(
                value: '${activeQrItems.length}',
                label: 'Total Terbit',
                backgroundColor: EDispenColors.roseSoft,
                valueColor: EDispenColors.crimson,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const WebInfoBanner(
          title: '',
          message: 'QR Code diterbitkan otomatis oleh Guru Piket dan dapat langsung dipindai Guru Mapel.',
        ),
        const SizedBox(height: 12),
        if (activeQrItems.isEmpty)
          const EmptyStateCard(
            title: 'Belum ada QR aktif',
            subtitle: 'Setujui pengajuan siswa untuk menerbitkan QR Code resmi.',
            icon: Icons.qr_code_2_rounded,
          )
        else
          ...activeQrItems.map(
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
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(
                            color: EDispenColors.roseTint,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            item.studentInitials ?? 'SW',
                            style: const TextStyle(
                              color: EDispenColors.crimson,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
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
                              Text(
                                '${item.className ?? '-'} • ${item.reason}',
                                style: const TextStyle(fontSize: 12, color: EDispenColors.textMuted),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: item.isScanned ? const Color(0xFFEEF2FF) : const Color(0xFFE8F8ED),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            item.isScanned ? 'Terpakai' : 'QR Aktif',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: item.isScanned
                                  ? const Color(0xFF4338CA)
                                  : EDispenColors.approvedText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: EDispenColors.inputBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Kode QR',
                                  style: TextStyle(fontSize: 11, color: EDispenColors.textMuted),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.qrToken ?? '-',
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: EDispenColors.textDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text(
                                  'Berlaku',
                                  style: TextStyle(fontSize: 11, color: EDispenColors.textMuted),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${item.date ?? '-'}${item.timeRange != null && item.timeRange!.isNotEmpty ? ' • ${item.timeRange}' : ''}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: EDispenColors.textDark,
                                  ),
                                  textAlign: TextAlign.right,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: FilledButton.icon(
                        onPressed: () => showQrCodeDialog(
                          context,
                          item: item,
                          onDownloadReceipt: () => ctrl.downloadAndShare(
                            item.receiptUrl,
                            'bukti_${item.qrToken ?? item.id}.txt',
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: EDispenColors.crimson,
                          shape: const StadiumBorder(),
                        ),
                        icon: const Icon(Icons.qr_code_2_rounded, size: 17),
                        label: const Text(
                          'LIHAT QR',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildRiwayatTab(List<DispensationDto> decidedItems, List<DispensationDto> historyItems) {
    final approvedCount = decidedItems.where((i) => i.status == 'approved').length;
    final rejectedCount = decidedItems.where((i) => i.status == 'rejected').length;
    final ctrl = widget.controller;

    final grouped = <String, List<DispensationDto>>{};
    for (final item in historyItems) {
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
          roleBadge: 'Guru Piket',
          onGoHome: () => setState(() => _selectedTab = 0),
        ),
        const WebPageHeaderCard(
          icon: Icons.history_rounded,
          title: 'RIWAYAT DISPENSASI',
          subtitle: 'Seluruh keputusan pengajuan dispensasi dari Guru Piket.',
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
        const SizedBox(height: 14),
        if (historyItems.isEmpty)
          const EmptyStateCard(
            title: 'Belum ada riwayat keputusan',
            subtitle: 'Keputusan pengajuan dispensasi akan tercatat otomatis di sini.',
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
                final cardKey = 'piket-${item.id}';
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
                                if (!isApproved &&
                                    item.rejectReason != null &&
                                    item.rejectReason!.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: EDispenColors.roseSoft,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      'Alasan: ${item.rejectReason}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: EDispenColors.crimsonDark,
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    OutlinedButton(
                                      onPressed: () => _openPiketDetailSheet(item),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: EDispenColors.crimsonDark,
                                        side: const BorderSide(color: EDispenColors.roseBorder),
                                        shape: const StadiumBorder(),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 8,
                                        ),
                                        minimumSize: Size.zero,
                                      ),
                                      child: const Text(
                                        'Lihat Detail →',
                                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                    if (isApproved && (item.qrToken?.isNotEmpty ?? false))
                                      FilledButton.icon(
                                        onPressed: () => showQrCodeDialog(
                                          context,
                                          item: item,
                                          onDownloadReceipt: () => ctrl.downloadAndShare(
                                            item.receiptUrl,
                                            'bukti_${item.qrToken ?? item.id}.txt',
                                          ),
                                        ),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: EDispenColors.crimson,
                                          shape: const StadiumBorder(),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 8,
                                          ),
                                          minimumSize: Size.zero,
                                        ),
                                        icon: const Icon(Icons.qr_code_2_rounded, size: 15),
                                        label: const Text(
                                          'Lihat QR Code',
                                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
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
                  ),
                );
              }),
            ],
          ),
      ],
    );
  }
}
