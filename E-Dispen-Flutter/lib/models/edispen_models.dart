enum AppRole {
  siswa('siswa', 'Siswa', 'Masuk akun siswa', '541251004'),
  guruMapel(
    'guru_mapel',
    'Guru Mapel',
    'Masuk guru mapel',
    'guru@sekolah.sch.id',
  ),
  guruPiket(
    'guru_piket',
    'Guru Piket',
    'Masuk guru piket',
    'piket@sekolah.sch.id',
  ),
  waliKelas(
    'wali_kelas',
    'Wali Kelas',
    'Masuk wali kelas',
    'walikelas@sekolah.sch.id',
  );

  const AppRole(this.key, this.title, this.subtitle, this.demoIdentifier);

  final String key;
  final String title;
  final String subtitle;
  final String demoIdentifier;

  String get demoPassword => 'password123';

  static AppRole fromKey(String? key) {
    for (final role in values) {
      if (role.key == key) return role;
    }
    return AppRole.siswa;
  }
}

class DispensationCategories {
  DispensationCategories._();

  static const List<MapEntry<String, String>> entries = [
    MapEntry('lomba', 'Lomba / Delegasi Sekolah'),
    MapEntry('organisasi', 'Kegiatan OSIS / Ekstrakurikuler'),
    MapEntry('sakit', 'Izin Sakit / Kontrol Medis'),
    MapEntry('keluarga', 'Keperluan Keluarga Mendesak'),
    MapEntry('lainnya', 'Keperluan Lainnya'),
  ];
}

int _asInt(dynamic v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v) ?? fallback;
  return fallback;
}

bool _asBool(dynamic v, [bool fallback = false]) {
  if (v is bool) return v;
  if (v is num) return v != 0;
  if (v is String) {
    final s = v.toLowerCase();
    if (s == 'true' || s == '1') return true;
    if (s == 'false' || s == '0') return false;
  }
  return fallback;
}

String? _asNullableString(dynamic v) => v?.toString();

String _asString(dynamic v, [String fallback = '']) =>
    v?.toString() ?? fallback;

Map<String, dynamic> _asMap(dynamic v) {
  if (v is Map<String, dynamic>) return v;
  if (v is Map) return Map<String, dynamic>.from(v);
  return const {};
}

List<T> _asList<T>(dynamic v, T Function(Map<String, dynamic>) mapper) {
  if (v is! List) return const [];
  return v
      .whereType<Map>()
      .map((e) => mapper(Map<String, dynamic>.from(e)))
      .toList();
}

class SchoolClassDto {
  const SchoolClassDto({
    required this.id,
    required this.name,
    this.grade,
    this.major,
  });

  final int id;
  final String name;
  final String? grade;
  final String? major;

  factory SchoolClassDto.fromJson(Map<String, dynamic> json) => SchoolClassDto(
    id: _asInt(json['id']),
    name: _asString(json['name']),
    grade: _asNullableString(json['grade']),
    major: _asNullableString(json['major']),
  );
}

class UserDto {
  const UserDto({
    required this.id,
    required this.name,
    required this.email,
    this.username,
    this.role = 'siswa',
    this.roleLabel,
    this.identityNumber,
    this.gender,
    this.genderLabel,
    this.className,
    this.major,
    this.schoolClassId,
    this.subjectName,
    this.dutySchedule,
    this.avatarUrl,
    this.initials,
    this.firstLoginAt,
    this.lastLoginAt,
  });

  final int id;
  final String name;
  final String email;
  final String? username;
  final String role;
  final String? roleLabel;
  final String? identityNumber;
  final String? gender;
  final String? genderLabel;
  final String? className;
  final String? major;
  final int? schoolClassId;
  final String? subjectName;
  final String? dutySchedule;
  final String? avatarUrl;
  final String? initials;
  final String? firstLoginAt;
  final String? lastLoginAt;

  factory UserDto.fromJson(Map<String, dynamic> json) => UserDto(
    id: _asInt(json['id']),
    name: _asString(json['name']),
    email: _asString(json['email']),
    username: _asNullableString(json['username']),
    role: _asString(json['role'], 'siswa'),
    roleLabel: _asNullableString(json['roleLabel']),
    identityNumber: _asNullableString(json['identityNumber']),
    gender: _asNullableString(json['gender']),
    genderLabel: _asNullableString(json['genderLabel']),
    className: _asNullableString(json['className']),
    major: _asNullableString(json['major']),
    schoolClassId: json['schoolClassId'] != null
        ? _asInt(json['schoolClassId'])
        : null,
    subjectName: _asNullableString(json['subjectName']),
    dutySchedule: _asNullableString(json['dutySchedule']),
    avatarUrl: _asNullableString(json['avatarUrl']),
    initials: _asNullableString(json['initials']),
    firstLoginAt: _asNullableString(json['firstLoginAt']),
    lastLoginAt: _asNullableString(json['lastLoginAt']),
  );
}

class AppNotificationDto {
  const AppNotificationDto({
    required this.id,
    this.dispensationId,
    required this.title,
    required this.body,
    this.type,
    this.unread = true,
    this.time,
  });

  final int id;
  final int? dispensationId;
  final String title;
  final String body;
  final String? type;
  final bool unread;
  final String? time;

  factory AppNotificationDto.fromJson(Map<String, dynamic> json) =>
      AppNotificationDto(
        id: _asInt(json['id']),
        dispensationId: json['dispensationId'] != null
            ? _asInt(json['dispensationId'])
            : null,
        title: _asString(json['title']),
        body: _asString(json['body']),
        type: _asNullableString(json['type']),
        unread: _asBool(json['unread'], true),
        time: _asNullableString(json['time']),
      );
}

class DispensationScanDto {
  const DispensationScanDto({
    required this.id,
    required this.teacherName,
    this.subjectName,
    this.notes,
    this.scannedAt,
  });

  final int id;
  final String teacherName;
  final String? subjectName;
  final String? notes;
  final String? scannedAt;

  factory DispensationScanDto.fromJson(Map<String, dynamic> json) =>
      DispensationScanDto(
        id: _asInt(json['id']),
        teacherName: _asString(json['teacherName']),
        subjectName: _asNullableString(json['subjectName']),
        notes: _asNullableString(json['notes']),
        scannedAt: _asNullableString(json['scannedAt']),
      );
}

class DispensationDto {
  const DispensationDto({
    required this.id,
    required this.studentId,
    required this.studentName,
    this.studentInitials,
    this.studentIdentity,
    this.className,
    this.schoolClassId,
    this.category = 'lainnya',
    this.categoryLabel,
    this.title = '',
    this.reason = '',
    this.date,
    this.dateIso,
    this.monthKey,
    this.monthLabel,
    this.timeRange,
    this.submittedAt,
    this.status = 'pending',
    this.statusLabel,
    this.qrToken,
    this.qrIssuedAt,
    this.deciderName,
    this.deciderLabel,
    this.decidedAt,
    this.rejectReason,
    this.decisionNote,
    this.hasAttachment = false,
    this.attachmentName,
    this.attachmentSizeText,
    this.attachmentUrl,
    this.receiptUrl,
    this.scanCount = 0,
    this.isScanned = false,
    this.scannedByViewer = false,
    this.latestScanAt,
    this.latestScanTeacher,
    this.scans = const [],
  });

  final int id;
  final int studentId;
  final String studentName;
  final String? studentInitials;
  final String? studentIdentity;
  final String? className;
  final int? schoolClassId;
  final String category;
  final String? categoryLabel;
  final String title;
  final String reason;
  final String? date;
  final String? dateIso;
  final String? monthKey;
  final String? monthLabel;
  final String? timeRange;
  final String? submittedAt;
  final String status;
  final String? statusLabel;
  final String? qrToken;
  final String? qrIssuedAt;
  final String? deciderName;
  final String? deciderLabel;
  final String? decidedAt;
  final String? rejectReason;
  final String? decisionNote;
  final bool hasAttachment;
  final String? attachmentName;
  final String? attachmentSizeText;
  final String? attachmentUrl;
  final String? receiptUrl;
  final int scanCount;
  final bool isScanned;
  final bool scannedByViewer;
  final String? latestScanAt;
  final String? latestScanTeacher;
  final List<DispensationScanDto> scans;

  factory DispensationDto.fromJson(Map<String, dynamic> json) =>
      DispensationDto(
        id: _asInt(json['id']),
        studentId: _asInt(json['studentId']),
        studentName: _asString(json['studentName']),
        studentInitials: _asNullableString(json['studentInitials']),
        studentIdentity: _asNullableString(json['studentIdentity']),
        className: _asNullableString(json['className']),
        schoolClassId: json['schoolClassId'] != null
            ? _asInt(json['schoolClassId'])
            : null,
        category: _asString(json['category'], 'lainnya'),
        categoryLabel: _asNullableString(json['categoryLabel']),
        title: _asString(json['title']),
        reason: _asString(json['reason']),
        date: _asNullableString(json['date']),
        dateIso: _asNullableString(json['dateIso']),
        monthKey: _asNullableString(json['monthKey']),
        monthLabel: _asNullableString(json['monthLabel']),
        timeRange: _asNullableString(json['timeRange']),
        submittedAt: _asNullableString(json['submittedAt']),
        status: _asString(json['status'], 'pending'),
        statusLabel: _asNullableString(json['statusLabel']),
        qrToken: _asNullableString(json['qrToken']),
        qrIssuedAt: _asNullableString(json['qrIssuedAt']),
        deciderName: _asNullableString(json['deciderName']),
        deciderLabel: _asNullableString(json['deciderLabel']),
        decidedAt: _asNullableString(json['decidedAt']),
        rejectReason: _asNullableString(json['rejectReason']),
        decisionNote: _asNullableString(json['decisionNote']),
        hasAttachment: _asBool(json['hasAttachment']),
        attachmentName: _asNullableString(json['attachmentName']),
        attachmentSizeText: _asNullableString(json['attachmentSizeText']),
        attachmentUrl: _asNullableString(json['attachmentUrl']),
        receiptUrl: _asNullableString(json['receiptUrl']),
        scanCount: _asInt(json['scanCount']),
        isScanned: _asBool(json['isScanned']),
        scannedByViewer: _asBool(json['scannedByViewer']),
        latestScanAt: _asNullableString(json['latestScanAt']),
        latestScanTeacher: _asNullableString(json['latestScanTeacher']),
        scans: _asList(json['scans'], DispensationScanDto.fromJson),
      );
}

class BootstrapPayload {
  const BootstrapPayload({
    this.authenticated = false,
    this.csrfToken,
    this.user,
    this.classes = const [],
    this.notifications = const [],
    this.unreadCount = 0,
    this.dashboard,
  });

  final bool authenticated;
  final String? csrfToken;
  final UserDto? user;
  final List<SchoolClassDto> classes;
  final List<AppNotificationDto> notifications;
  final int unreadCount;
  final Map<String, dynamic>? dashboard;

  factory BootstrapPayload.fromJson(Map<String, dynamic> json) {
    final rawDash = json['dashboard'];
    return BootstrapPayload(
      authenticated: _asBool(json['authenticated']),
      csrfToken: _asNullableString(json['csrfToken']),
      user: json['user'] is Map ? UserDto.fromJson(_asMap(json['user'])) : null,
      classes: _asList(json['classes'], SchoolClassDto.fromJson),
      notifications: _asList(
        json['notifications'],
        AppNotificationDto.fromJson,
      ),
      unreadCount: _asInt(json['unreadCount']),
      dashboard: rawDash is Map ? Map<String, dynamic>.from(rawDash) : null,
    );
  }
}

class SiswaStatsDto {
  const SiswaStatsDto({this.pending = 0, this.approved = 0, this.rejected = 0});
  final int pending;
  final int approved;
  final int rejected;

  factory SiswaStatsDto.fromJson(Map<String, dynamic> json) => SiswaStatsDto(
    pending: _asInt(json['pending']),
    approved: _asInt(json['approved']),
    rejected: _asInt(json['rejected']),
  );
}

class SiswaDashboardDto {
  const SiswaDashboardDto({
    this.stats = const SiswaStatsDto(),
    this.items = const [],
  });
  final SiswaStatsDto stats;
  final List<DispensationDto> items;

  factory SiswaDashboardDto.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const SiswaDashboardDto();
    return SiswaDashboardDto(
      stats: SiswaStatsDto.fromJson(_asMap(json['stats'])),
      items: _asList(json['items'], DispensationDto.fromJson),
    );
  }
}

class PiketStatsDto {
  const PiketStatsDto({
    this.total = 0,
    this.pending = 0,
    this.approved = 0,
    this.rejected = 0,
    this.qrActive = 0,
    this.qrUsed = 0,
  });
  final int total;
  final int pending;
  final int approved;
  final int rejected;
  final int qrActive;
  final int qrUsed;

  factory PiketStatsDto.fromJson(Map<String, dynamic> json) => PiketStatsDto(
    total: _asInt(json['total']),
    pending: _asInt(json['pending']),
    approved: _asInt(json['approved']),
    rejected: _asInt(json['rejected']),
    qrActive: _asInt(json['qrActive']),
    qrUsed: _asInt(json['qrUsed']),
  );
}

class PiketDashboardDto {
  const PiketDashboardDto({
    this.stats = const PiketStatsDto(),
    this.items = const [],
  });
  final PiketStatsDto stats;
  final List<DispensationDto> items;

  factory PiketDashboardDto.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const PiketDashboardDto();
    return PiketDashboardDto(
      stats: PiketStatsDto.fromJson(_asMap(json['stats'])),
      items: _asList(json['items'], DispensationDto.fromJson),
    );
  }
}

class GuruStatsDto {
  const GuruStatsDto({
    this.approved = 0,
    this.rejected = 0,
    this.myScanCount = 0,
  });
  final int approved;
  final int rejected;
  final int myScanCount;

  factory GuruStatsDto.fromJson(Map<String, dynamic> json) => GuruStatsDto(
    approved: _asInt(json['approved']),
    rejected: _asInt(json['rejected']),
    myScanCount: _asInt(json['myScanCount']),
  );
}

class GuruScanItemDto {
  const GuruScanItemDto({
    this.scanId = 0,
    this.dispensationId = 0,
    this.qrToken,
    this.studentName = '',
    this.studentIdentity,
    this.className,
    this.reason,
    this.date,
    this.timeRange,
    this.subjectName,
    this.notes,
    this.scannedAt,
    this.deciderLabel,
    this.status,
    this.statusLabel,
    this.scannedByViewer = true,
  });

  final int scanId;
  final int dispensationId;
  final String? qrToken;
  final String studentName;
  final String? studentIdentity;
  final String? className;
  final String? reason;
  final String? date;
  final String? timeRange;
  final String? subjectName;
  final String? notes;
  final String? scannedAt;
  final String? deciderLabel;
  final String? status;
  final String? statusLabel;
  final bool scannedByViewer;

  factory GuruScanItemDto.fromJson(Map<String, dynamic> json) =>
      GuruScanItemDto(
        scanId: _asInt(json['scanId']),
        dispensationId: _asInt(json['dispensationId']),
        qrToken: _asNullableString(json['qrToken']),
        studentName: _asString(json['studentName']),
        studentIdentity: _asNullableString(json['studentIdentity']),
        className: _asNullableString(json['className']),
        reason: _asNullableString(json['reason']),
        date: _asNullableString(json['date']),
        timeRange: _asNullableString(json['timeRange']),
        subjectName: _asNullableString(json['subjectName']),
        notes: _asNullableString(json['notes']),
        scannedAt: _asNullableString(json['scannedAt']),
        deciderLabel: _asNullableString(json['deciderLabel']),
        status: _asNullableString(json['status']),
        statusLabel: _asNullableString(json['statusLabel']),
        scannedByViewer: _asBool(json['scannedByViewer'], true),
      );
}

class GuruMapelDashboardDto {
  const GuruMapelDashboardDto({
    this.stats = const GuruStatsDto(),
    this.approvedItems = const [],
    this.historyItems = const [],
    this.myScans = const [],
  });

  final GuruStatsDto stats;
  final List<DispensationDto> approvedItems;
  final List<DispensationDto> historyItems;
  final List<GuruScanItemDto> myScans;

  factory GuruMapelDashboardDto.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const GuruMapelDashboardDto();
    return GuruMapelDashboardDto(
      stats: GuruStatsDto.fromJson(_asMap(json['stats'])),
      approvedItems: _asList(json['approvedItems'], DispensationDto.fromJson),
      historyItems: _asList(json['historyItems'], DispensationDto.fromJson),
      myScans: _asList(json['myScans'], GuruScanItemDto.fromJson),
    );
  }
}

class WaliStatsDto {
  const WaliStatsDto({
    this.total = 0,
    this.pending = 0,
    this.approved = 0,
    this.rejected = 0,
  });
  final int total;
  final int pending;
  final int approved;
  final int rejected;

  factory WaliStatsDto.fromJson(Map<String, dynamic> json) => WaliStatsDto(
    total: _asInt(json['total']),
    pending: _asInt(json['pending']),
    approved: _asInt(json['approved']),
    rejected: _asInt(json['rejected']),
  );
}

class MonthOptionDto {
  const MonthOptionDto({this.value = '', this.label = '', this.heading});
  final String value;
  final String label;
  final String? heading;

  factory MonthOptionDto.fromJson(Map<String, dynamic> json) => MonthOptionDto(
    value: _asString(json['value']),
    label: _asString(json['label']),
    heading: _asNullableString(json['heading']),
  );
}

class CategoryBreakdownDto {
  const CategoryBreakdownDto({this.key = '', this.label = '', this.count = 0});
  final String key;
  final String label;
  final int count;

  factory CategoryBreakdownDto.fromJson(Map<String, dynamic> json) =>
      CategoryBreakdownDto(
        key: _asString(json['key']),
        label: _asString(json['label']),
        count: _asInt(json['count']),
      );
}

class WaliStudentDto {
  const WaliStudentDto({
    this.id = 0,
    this.name = '',
    this.initials,
    this.nis,
    this.gender,
    this.genderLabel,
    this.email,
    this.className,
    this.total = 0,
    this.pending = 0,
    this.approved = 0,
    this.rejected = 0,
  });

  final int id;
  final String name;
  final String? initials;
  final String? nis;
  final String? gender;
  final String? genderLabel;
  final String? email;
  final String? className;
  final int total;
  final int pending;
  final int approved;
  final int rejected;

  factory WaliStudentDto.fromJson(Map<String, dynamic> json) => WaliStudentDto(
    id: _asInt(json['id']),
    name: _asString(json['name']),
    initials: _asNullableString(json['initials']),
    nis: _asNullableString(json['nis']),
    gender: _asNullableString(json['gender']),
    genderLabel: _asNullableString(json['genderLabel']),
    email: _asNullableString(json['email']),
    className: _asNullableString(json['className']),
    total: _asInt(json['total']),
    pending: _asInt(json['pending']),
    approved: _asInt(json['approved']),
    rejected: _asInt(json['rejected']),
  );
}

class WaliDashboardDto {
  const WaliDashboardDto({
    this.className = '-',
    this.studentCount = 0,
    this.maleCount = 0,
    this.femaleCount = 0,
    this.stats = const WaliStatsDto(),
    this.months = const [],
    this.categoryBreakdown = const [],
    this.items = const [],
    this.students = const [],
  });

  final String className;
  final int studentCount;
  final int maleCount;
  final int femaleCount;
  final WaliStatsDto stats;
  final List<MonthOptionDto> months;
  final List<CategoryBreakdownDto> categoryBreakdown;
  final List<DispensationDto> items;
  final List<WaliStudentDto> students;

  factory WaliDashboardDto.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const WaliDashboardDto();
    return WaliDashboardDto(
      className: _asString(json['className'], '-'),
      studentCount: _asInt(json['studentCount']),
      maleCount: _asInt(json['maleCount']),
      femaleCount: _asInt(json['femaleCount']),
      stats: WaliStatsDto.fromJson(_asMap(json['stats'])),
      months: _asList(json['months'], MonthOptionDto.fromJson),
      categoryBreakdown: _asList(
        json['categoryBreakdown'],
        CategoryBreakdownDto.fromJson,
      ),
      items: _asList(json['items'], DispensationDto.fromJson),
      students: _asList(json['students'], WaliStudentDto.fromJson),
    );
  }
}

class ApiActionResponse {
  const ApiActionResponse({
    this.message,
    this.bootstrap,
    this.dispensation,
    this.email,
    this.role,
  });

  final String? message;
  final BootstrapPayload? bootstrap;
  final DispensationDto? dispensation;
  final String? email;
  final String? role;

  factory ApiActionResponse.fromJson(Map<String, dynamic> json) =>
      ApiActionResponse(
        message: _asNullableString(json['message']),
        bootstrap: json['bootstrap'] is Map
            ? BootstrapPayload.fromJson(_asMap(json['bootstrap']))
            : null,
        dispensation: json['dispensation'] is Map
            ? DispensationDto.fromJson(_asMap(json['dispensation']))
            : null,
        email: _asNullableString(json['email']),
        role: _asNullableString(json['role']),
      );
}
