import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/edispen_models.dart';
import '../state/edispen_controller.dart';
import '../theme/edispen_theme.dart';
import '../widgets/common_widgets.dart';

class SiswaScreen extends StatefulWidget {
  const SiswaScreen({
    super.key,
    required this.user,
    required this.dashboard,
    required this.unreadCount,
    required this.controller,
  });

  final UserDto user;
  final SiswaDashboardDto dashboard;
  final int unreadCount;
  final EDispenController controller;

  @override
  State<SiswaScreen> createState() => _SiswaScreenState();
}

class _SiswaScreenState extends State<SiswaScreen> {
  int _selectedTab = 0;
  String _historyFilter = 'all';

  Future<void> _confirmCancel(DispensationDto item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan Pengajuan?'),
        content: Text(
          'Pengajuan dispensasi "${item.reason}" akan dibatalkan dan tidak diproses Guru Piket.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Kembali')),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: EDispenColors.crimson),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await widget.controller.cancelDispensation(item.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final items = widget.dashboard.items;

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
        onOpenNotifications: () => showNotificationsModal(context, controller: ctrl),
        onOpenProfile: () => showProfileSheet(context, controller: ctrl),
      ),
      body: switch (_selectedTab) {
        0 => _SiswaHomeTab(
            user: widget.user,
            dashboard: widget.dashboard,
            onGoToCreate: () => setState(() => _selectedTab = 1),
            onGoToStatus: () => setState(() => _selectedTab = 2),
            onGoToHistory: () => setState(() => _selectedTab = 3),
          ),
        1 => _SiswaCreateTab(
            controller: ctrl,
            onGoHome: () => setState(() => _selectedTab = 0),
            onSubmitted: () => setState(() => _selectedTab = 2),
          ),
        2 => _SiswaStatusTab(
            items: items.where((i) => i.status == 'pending').toList(),
            onGoHome: () => setState(() => _selectedTab = 0),
            onRequestCancel: _confirmCancel,
          ),
        3 => _SiswaHistoryTab(
            items: items.where((i) => i.status != 'pending').toList(),
            selectedFilter: _historyFilter,
            onSelectFilter: (f) => setState(() => _historyFilter = f),
            onGoHome: () => setState(() => _selectedTab = 0),
            onOpenQr: (item) => showQrCodeDialog(
              context,
              item: item,
              onDownloadReceipt: () => ctrl.downloadAndShare(
                item.receiptUrl,
                'bukti_${item.qrToken ?? item.id}.txt',
              ),
            ),
            onDownloadReceipt: (item) => ctrl.downloadAndShare(
              item.receiptUrl,
              'bukti_${item.qrToken ?? item.id}.txt',
            ),
            onDownloadAttachment: (item) => ctrl.downloadAndShare(
              item.attachmentUrl,
              item.attachmentName ?? 'lampiran_${item.id}.pdf',
            ),
          ),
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
            icon: Icons.grid_view_outlined,
            activeIcon: Icons.grid_view_rounded,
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
}

class _SiswaHomeTab extends StatelessWidget {
  const _SiswaHomeTab({
    required this.user,
    required this.dashboard,
    required this.onGoToCreate,
    required this.onGoToStatus,
    required this.onGoToHistory,
  });

  final UserDto user;
  final SiswaDashboardDto dashboard;
  final VoidCallback onGoToCreate;
  final VoidCallback onGoToStatus;
  final VoidCallback onGoToHistory;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
      children: [
        const WebBreadcrumbRow(
          activeTitle: 'Beranda',
          roleBadge: 'Siswa Telkom',
        ),
        WebHeroWelcomeBanner(
          greeting: 'Selamat Datang, Siswa',
          name: user.name,
          subtitle:
              'Ajukan dispensasi dengan mudah dan pantau verifikasi Guru Piket secara langsung.',
          ctaLabel: 'Ajukan Dispensasi',
          onCtaTap: onGoToCreate,
        ),
        const SizedBox(height: 14),
        WebActionMenuCard(
          icon: Icons.description_outlined,
          title: 'Pengajuan Baru',
          subtitle: 'Buat pengajuan dispensasi',
          onTap: onGoToCreate,
        ),
        const SizedBox(height: 12),
        WebActionMenuCard(
          icon: Icons.history_rounded,
          title: 'Riwayat Pengajuan',
          subtitle: 'Lihat riwayat & QR aktif Anda',
          onTap: onGoToHistory,
        ),
        const SizedBox(height: 14),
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
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      CircleAvatar(radius: 4, backgroundColor: EDispenColors.crimson),
                      SizedBox(width: 8),
                      Text(
                        'Ringkasan Dispensasi',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: EDispenColors.textDark,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: onGoToStatus,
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
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: WebTintedStatTile(
                      value: '${dashboard.stats.pending}',
                      label: 'Menunggu',
                      backgroundColor: const Color(0xFFF1F5F9),
                      valueColor: EDispenColors.textDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: WebTintedStatTile(
                      value: '${dashboard.stats.approved}',
                      label: 'Disetujui',
                      backgroundColor: const Color(0xFFE8F8ED),
                      valueColor: EDispenColors.approvedText,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: WebTintedStatTile(
                      value: '${dashboard.stats.rejected}',
                      label: 'Ditolak',
                      backgroundColor: EDispenColors.roseSoft,
                      valueColor: EDispenColors.crimson,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SiswaCreateTab extends StatefulWidget {
  const _SiswaCreateTab({
    required this.controller,
    required this.onGoHome,
    required this.onSubmitted,
  });

  final EDispenController controller;
  final VoidCallback onGoHome;
  final VoidCallback onSubmitted;

  @override
  State<_SiswaCreateTab> createState() => _SiswaCreateTabState();
}

class _SiswaCreateTabState extends State<_SiswaCreateTab> {
  final _timeRangeCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();

  String? _category;
  DateTime _selectedDate = DateTime.now();
  String? _attachmentPath;
  Uint8List? _attachmentBytes;
  String? _attachmentName;

  @override
  void dispose() {
    _timeRangeCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickAttachment() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (file != null) {
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _attachmentPath = file.path;
        _attachmentBytes = bytes;
        _attachmentName = file.name;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateDisplay = DateFormat('dd/MM/yyyy').format(_selectedDate);
    final dateIso = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final ctrl = widget.controller;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WebBreadcrumbRow(
            activeTitle: 'Pengajuan',
            roleBadge: 'Siswa Telkom',
            onGoHome: widget.onGoHome,
          ),
          const WebPageHeaderCard(
            icon: Icons.description_outlined,
            title: 'Pengajuan Dispensasi',
            subtitle: 'Isi form berikut. Pengajuan akan diperiksa dan diputuskan oleh Guru Piket.',
            solidRedIcon: true,
          ),
          const SizedBox(height: 12),
          const WebInfoBanner(
            title: 'Informasi Penting',
            message: 'QR Code dispensasi diterbitkan otomatis setelah pengajuan disetujui Guru Piket.',
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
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
                const _RequiredLabel('Jenis Dispensasi'),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  hint: const Text(
                    'Pilih jenis dispensasi',
                    style: TextStyle(fontSize: 13.5, color: Color(0xFF94A3B8)),
                  ),
                  items: DispensationCategories.entries
                      .map((e) => DropdownMenuItem<String>(value: e.key, child: Text(e.value)))
                      .toList(),
                  onChanged: (v) => setState(() => _category = v),
                ),
                const SizedBox(height: 14),
                const _RequiredLabel('Tanggal'),
                const SizedBox(height: 6),
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(
                      color: EDispenColors.inputBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: EDispenColors.inputBorder, width: 1.5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          dateDisplay,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: EDispenColors.textDark,
                          ),
                        ),
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                          color: EDispenColors.textDark,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text.rich(
                  TextSpan(
                    text: 'Jam / Rentang Waktu ',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: EDispenColors.textDark,
                    ),
                    children: [
                      TextSpan(
                        text: '(Opsional)',
                        style: TextStyle(
                          fontWeight: FontWeight.w400,
                          color: EDispenColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _timeRangeCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Contoh: 09.00 – 11.30 WIB',
                    hintStyle: TextStyle(fontSize: 13.5, color: Color(0xFF94A3B8)),
                  ),
                ),
                const SizedBox(height: 14),
                const _RequiredLabel('Alasan'),
                const SizedBox(height: 6),
                TextField(
                  controller: _reasonCtrl,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    hintText: 'Tuliskan alasan pengajuan dispensasi...',
                    hintStyle: TextStyle(fontSize: 13.5, color: Color(0xFF94A3B8)),
                  ),
                ),
                const SizedBox(height: 14),
                const Text.rich(
                  TextSpan(
                    text: 'Lampiran Surat ',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: EDispenColors.textDark,
                    ),
                    children: [
                      TextSpan(
                        text: '(Opsional)',
                        style: TextStyle(
                          fontWeight: FontWeight.w400,
                          color: EDispenColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: EDispenColors.inputBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: EDispenColors.inputBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.attach_file_rounded, size: 18, color: EDispenColors.crimson),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _attachmentName ?? 'PDF, JPG, atau PNG (maks. 5 MB)',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: EDispenColors.textDark,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              (_attachmentBytes != null || _attachmentPath != null)
                                  ? 'Berkas siap diunggah'
                                  : 'Surat tugas / keterangan dokter',
                              style: const TextStyle(
                                fontSize: 11,
                                color: EDispenColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_attachmentBytes != null || _attachmentPath != null)
                        IconButton(
                          onPressed: () => setState(() {
                            _attachmentPath = null;
                            _attachmentBytes = null;
                            _attachmentName = null;
                          }),
                          icon: const Icon(Icons.close_rounded, size: 18),
                        )
                      else
                        OutlinedButton(
                          onPressed: _pickAttachment,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            minimumSize: Size.zero,
                            side: const BorderSide(color: EDispenColors.roseBorder),
                            foregroundColor: EDispenColors.crimson,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text('Pilih File', style: TextStyle(fontSize: 12)),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    onPressed: ctrl.isSubmitting
                        ? null
                        : () async {
                            final chosenCategory =
                                _category ?? DispensationCategories.entries.first.key;
                            final ok = await ctrl.submitDispensation(
                              category: chosenCategory,
                              dateIso: dateIso,
                              timeRange: _timeRangeCtrl.text,
                              reason: _reasonCtrl.text,
                              attachmentPath: _attachmentPath,
                              attachmentBytes: _attachmentBytes,
                              attachmentName: _attachmentName,
                            );
                            if (ok && mounted) {
                              _reasonCtrl.clear();
                              _timeRangeCtrl.clear();
                              setState(() {
                                _category = null;
                                _attachmentPath = null;
                                _attachmentBytes = null;
                                _attachmentName = null;
                              });
                              widget.onSubmitted();
                            }
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: EDispenColors.crimson,
                      shape: const StadiumBorder(),
                    ),
                    child: ctrl.isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Text(
                            'Kirim Pengajuan',
                            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                          ),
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

class _RequiredLabel extends StatelessWidget {
  const _RequiredLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: '$text ',
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: EDispenColors.textDark,
        ),
        children: const [
          TextSpan(
            text: '*',
            style: TextStyle(color: EDispenColors.crimson),
          ),
        ],
      ),
    );
  }
}

class _SiswaStatusTab extends StatelessWidget {
  const _SiswaStatusTab({
    required this.items,
    required this.onGoHome,
    required this.onRequestCancel,
  });

  final List<DispensationDto> items;
  final VoidCallback onGoHome;
  final ValueChanged<DispensationDto> onRequestCancel;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
      children: [
        WebBreadcrumbRow(
          activeTitle: 'Status',
          roleBadge: 'Siswa Telkom',
          onGoHome: onGoHome,
        ),
        WebPageHeaderCard(
          icon: Icons.schedule_rounded,
          title: 'STATUS PENGAJUAN',
          subtitle: '${items.length} pengajuan berjalan',
        ),
        const SizedBox(height: 14),
        if (items.isEmpty)
          const EmptyStateCard(
            title: 'Tidak ada pengajuan berjalan',
            subtitle: 'Pengajuan yang sedang menunggu persetujuan Guru Piket akan tampil di sini.',
            icon: Icons.schedule_rounded,
          )
        else
          ...items.map(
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
                          child: Icon(
                            categoryIconFor(item.category),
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
                                item.reason,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: EDispenColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${item.date ?? '-'}${item.timeRange != null && item.timeRange!.isNotEmpty ? ' • ${item.timeRange}' : ''}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: EDispenColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const StatusBadge(status: 'pending', label: 'Diproses Piket'),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const _StatusProgressStepper(),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: EDispenColors.roseSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Menunggu keputusan Guru Piket',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: EDispenColors.textMuted,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton(
                            onPressed: () => onRequestCancel(item),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: EDispenColors.textDark,
                              side: const BorderSide(color: EDispenColors.borderSubtle),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              minimumSize: Size.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              'Batalkan',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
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
}

class _StatusProgressStepper extends StatelessWidget {
  const _StatusProgressStepper();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: const BoxDecoration(
                  color: EDispenColors.crimson,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded, color: Colors.white, size: 15),
              ),
              Expanded(
                child: Container(height: 2.5, color: EDispenColors.crimson),
              ),
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: EDispenColors.crimson, width: 2),
                ),
                alignment: Alignment.center,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    color: EDispenColors.crimson,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Expanded(
                child: Container(height: 2.5, color: EDispenColors.inputBorder),
              ),
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: EDispenColors.inputBorder, width: 1.8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Diajukan',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: EDispenColors.textDark,
                ),
              ),
              Text(
                'Guru Piket',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: EDispenColors.textDark,
                ),
              ),
              Text(
                'QR Terbit',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: EDispenColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SiswaHistoryTab extends StatefulWidget {
  const _SiswaHistoryTab({
    required this.items,
    required this.selectedFilter,
    required this.onSelectFilter,
    required this.onGoHome,
    required this.onOpenQr,
    required this.onDownloadReceipt,
    required this.onDownloadAttachment,
  });

  final List<DispensationDto> items;
  final String selectedFilter;
  final ValueChanged<String> onSelectFilter;
  final VoidCallback onGoHome;
  final ValueChanged<DispensationDto> onOpenQr;
  final ValueChanged<DispensationDto> onDownloadReceipt;
  final ValueChanged<DispensationDto> onDownloadAttachment;

  @override
  State<_SiswaHistoryTab> createState() => _SiswaHistoryTabState();
}

class _SiswaHistoryTabState extends State<_SiswaHistoryTab> {
  final Set<int> _collapsedIds = {};

  @override
  Widget build(BuildContext context) {
    final approvedCount = widget.items.where((i) => i.status == 'approved').length;
    final rejectedCount = widget.items.where((i) => i.status == 'rejected').length;
    final filtered = widget.items
        .where((i) => widget.selectedFilter == 'all' || i.status == widget.selectedFilter)
        .toList();

    final grouped = <String, List<DispensationDto>>{};
    for (final item in filtered) {
      final heading = (item.monthLabel != null && item.monthLabel!.trim().isNotEmpty)
          ? item.monthLabel!.toUpperCase()
          : 'RIWAYAT';
      grouped.putIfAbsent(heading, () => []).add(item);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
      children: [
        WebBreadcrumbRow(
          activeTitle: 'Riwayat',
          roleBadge: 'Siswa Telkom',
          onGoHome: widget.onGoHome,
        ),
        const WebPageHeaderCard(
          icon: Icons.history_rounded,
          title: 'RIWAYAT PENGAJUAN',
          subtitle: 'Pengajuan yang sudah diputuskan Guru Piket',
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: WebTintedStatTile(
                value: '$approvedCount',
                label: 'Disetujui',
                backgroundColor: const Color(0xFFE8F8ED),
                valueColor: EDispenColors.approvedText,
                inline: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: WebTintedStatTile(
                value: '$rejectedCount',
                label: 'Ditolak',
                backgroundColor: EDispenColors.roseSoft,
                valueColor: EDispenColors.crimson,
                inline: true,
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
          selectedKey: widget.selectedFilter,
          onSelect: widget.onSelectFilter,
        ),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          const EmptyStateCard(
            title: 'Belum ada riwayat pada filter ini',
            subtitle: 'Pengajuan yang telah diputuskan Guru Piket akan tampil di sini.',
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
                final expanded = !_collapsedIds.contains(item.id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _SiswaExpandableHistoryCard(
                    item: item,
                    expanded: expanded,
                    onToggle: () => setState(() {
                      if (expanded) {
                        _collapsedIds.add(item.id);
                      } else {
                        _collapsedIds.remove(item.id);
                      }
                    }),
                    onOpenQr: () => widget.onOpenQr(item),
                    onDownloadReceipt: () => widget.onDownloadReceipt(item),
                    onDownloadAttachment: () => widget.onDownloadAttachment(item),
                  ),
                );
              }),
            ],
          ),
      ],
    );
  }
}

class _SiswaExpandableHistoryCard extends StatelessWidget {
  const _SiswaExpandableHistoryCard({
    required this.item,
    required this.expanded,
    required this.onToggle,
    required this.onOpenQr,
    required this.onDownloadReceipt,
    required this.onDownloadAttachment,
  });

  final DispensationDto item;
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onOpenQr;
  final VoidCallback onDownloadReceipt;
  final VoidCallback onDownloadAttachment;

  @override
  Widget build(BuildContext context) {
    final isApproved = item.status == 'approved';
    final noteText = item.rejectReason?.isNotEmpty == true
        ? item.rejectReason!
        : [
            if (item.decisionNote?.isNotEmpty == true) item.decisionNote!,
            if (item.isScanned && item.scans.isNotEmpty)
              'Sudah discan oleh ${item.scans.first.teacherName}.',
          ].join(' • ');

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
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: EDispenColors.roseSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      categoryIconFor(item.category),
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
                          item.reason,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: EDispenColors.textDark,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.date ?? '-'}${item.timeRange != null && item.timeRange!.isNotEmpty ? ' • ${item.timeRange}' : ''}',
                          style: const TextStyle(fontSize: 12, color: EDispenColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(status: item.status, label: item.statusLabel),
                  const SizedBox(width: 4),
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: EDispenColors.textMuted,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          if (expanded)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              decoration: const BoxDecoration(
                color: Color(0xFFFFF6F6),
                border: Border(top: BorderSide(color: Color(0xFFFEE2E2))),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'DIPUTUSKAN',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: EDispenColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${item.decidedAt ?? item.submittedAt ?? '-'} • ${item.deciderName ?? 'Guru Piket'}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: EDispenColors.textDark,
                    ),
                  ),
                  if (noteText.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    const Text(
                      'CATATAN',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: EDispenColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      noteText,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: EDispenColors.textDark,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (isApproved && (item.qrToken?.isNotEmpty ?? false))
                        FilledButton(
                          onPressed: onOpenQr,
                          style: FilledButton.styleFrom(
                            backgroundColor: EDispenColors.crimson,
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                          ),
                          child: const Text(
                            'Lihat QR Dispen',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                      if (item.receiptUrl != null && item.receiptUrl!.isNotEmpty)
                        OutlinedButton(
                          onPressed: onDownloadReceipt,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: EDispenColors.crimsonDark,
                            side: const BorderSide(color: EDispenColors.roseBorder),
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          ),
                          child: const Text(
                            'Unduh Bukti',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                      if (item.attachmentUrl != null && item.attachmentUrl!.isNotEmpty)
                        OutlinedButton(
                          onPressed: onDownloadAttachment,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: EDispenColors.textDark,
                            side: const BorderSide(color: EDispenColors.borderSubtle),
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          ),
                          child: const Text(
                            'Lampiran',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
