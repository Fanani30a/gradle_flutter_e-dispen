import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:e_dispen/models/edispen_models.dart';

void main() {
  group('EDispen Flutter Models', () {
    test('parses guest bootstrap payload with null dashboard cleanly', () {
      const raw = '''
        {
          "authenticated": false,
          "csrfToken": "token_123",
          "user": null,
          "classes": [
            { "id": 1, "name": "XI PPLG 1", "grade": "XI", "major": "PPLG" },
            { "id": 4, "name": "XI PPLG 4", "grade": "XI", "major": "PPLG" }
          ],
          "notifications": [],
          "unreadCount": 0,
          "dashboard": null
        }
      ''';

      final payload = BootstrapPayload.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      expect(payload.authenticated, isFalse);
      expect(payload.csrfToken, 'token_123');
      expect(payload.classes.length, 2);
      expect(payload.classes[1].name, 'XI PPLG 4');
      expect(payload.dashboard, isNull);
    });

    test('parses siswa bootstrap, notifications and scans', () {
      const raw = '''
        {
          "authenticated": true,
          "csrfToken": "csrf_siswa",
          "user": {
            "id": 10,
            "name": "Bima Pratama",
            "email": "bima@student.smktelkom.sch.id",
            "role": "siswa",
            "roleLabel": "Siswa",
            "identityNumber": "541251004",
            "className": "XI PPLG 4"
          },
          "notifications": [
            {
              "id": 55,
              "dispensationId": 12,
              "title": "Dispensasi Disetujui",
              "body": "QR telah diterbitkan",
              "unread": true,
              "time": "Baru saja"
            }
          ],
          "unreadCount": 1,
          "dashboard": {
            "stats": { "pending": 1, "approved": 2, "rejected": 0 },
            "items": [
              {
                "id": 12,
                "studentId": 10,
                "studentName": "Bima Pratama",
                "className": "XI PPLG 4",
                "category": "lomba",
                "categoryLabel": "Lomba / Delegasi Sekolah",
                "reason": "Mengikuti lomba LKS",
                "date": "25 Nov 2026",
                "status": "approved",
                "qrToken": "DSP-2026-LK99",
                "hasAttachment": true,
                "attachmentName": "surat_lks.pdf",
                "scanCount": 1,
                "isScanned": true,
                "scans": [
                  {
                    "id": 9,
                    "teacherName": "Ibu Sari",
                    "subjectName": "Pemrograman Mobile"
                  }
                ]
              }
            ]
          }
        }
      ''';

      final payload = BootstrapPayload.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      expect(payload.authenticated, isTrue);
      expect(payload.user?.name, 'Bima Pratama');
      expect(payload.notifications.first.unread, isTrue);

      final siswa = SiswaDashboardDto.fromJson(payload.dashboard);
      expect(siswa.stats.pending, 1);
      expect(siswa.stats.approved, 2);
      expect(siswa.items.first.qrToken, 'DSP-2026-LK99');
      expect(siswa.items.first.scans.first.teacherName, 'Ibu Sari');
    });

    test('parses piket, guru mapel, wali kelas dashboards & role fallbacks', () {
      final piket = PiketDashboardDto.fromJson(const {
        'stats': {'total': 12, 'pending': 3, 'approved': 7, 'rejected': 2, 'qrActive': 5, 'qrUsed': 4},
        'items': <dynamic>[],
      });
      expect(piket.stats.pending, 3);
      expect(piket.stats.qrActive, 5);

      final guru = GuruMapelDashboardDto.fromJson(const {
        'stats': {'approved': 4, 'rejected': 1, 'myScanCount': 6},
        'myScans': [
          {
            'scanId': 40,
            'dispensationId': 12,
            'qrToken': 'DSP-2026-ABCD',
            'studentName': 'Aulia Putri',
            'scannedByViewer': true,
          }
        ],
      });
      expect(guru.stats.myScanCount, 6);
      expect(guru.myScans.first.qrToken, 'DSP-2026-ABCD');

      final wali = WaliDashboardDto.fromJson(const {
        'className': 'XI PPLG 4',
        'studentCount': 29,
        'maleCount': 20,
        'femaleCount': 9,
        'months': [
          {'value': '2026-11', 'label': 'November 2026'}
        ],
        'categoryBreakdown': [
          {'key': 'lomba', 'label': 'Lomba', 'count': 4}
        ],
        'students': [
          {'id': 1, 'name': 'Ahmad', 'nis': '541251001', 'approved': 2}
        ],
      });
      expect(wali.className, 'XI PPLG 4');
      expect(wali.studentCount, 29);
      expect(wali.students.first.name, 'Ahmad');

      expect(AppRole.fromKey('guru_piket'), AppRole.guruPiket);
      expect(AppRole.fromKey('wali_kelas'), AppRole.waliKelas);
      expect(AppRole.fromKey('unknown'), AppRole.siswa);
    });
  });
}
