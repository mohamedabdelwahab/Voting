import 'package:flutter/material.dart';
import 'package:voting/models/candidate.dart';
import 'package:voting/models/district.dart';
import 'package:voting/models/government.dart';
import 'package:voting/models/candidate_collection.dart';

/// Application bundled sample data for first-run and offline usage.
///
/// In production, these could come from a remote API or a configuration file.
class AppData {
  static const String defaultGovernmentId = 'default_government';

  /// Upper Egypt (وجه قبلي) governments and their election districts (2020-like seat allocations)
  /// Icons use existing placeholder 'test.jpg' to avoid missing assets.
// ---------- Minya ----------
  static final List<District> minyaDistricts = [
    District(
      identifier: 'minya_1',
      name: 'بندر ومركز المنيا',
      seats: 2,
      color: Colors.blue,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'أبو أحمد'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'أبو محمد'),
        Candidate(id: '3', name: 'مرشح 3', nickName: 'أبو علي'),
        Candidate(id: '4', name: 'مرشح 4', nickName: 'المنياوي'),
        Candidate(id: '5', name: 'مرشح 5', nickName: 'الشهاوي'),
        Candidate(id: '6', name: 'مرشح 6', nickName: 'البدوي'),
        Candidate(id: '7', name: 'مرشح 7', nickName: 'الصعيدي'),
        Candidate(id: '8', name: 'مرشح 8', nickName: 'حمزة'),
        Candidate(id: '9', name: 'مرشح 9', nickName: 'العمدة'),
        Candidate(id: '10', name: 'مرشح 10', nickName: 'أبو يوسف'),
      ],
      governmentId: 'minya',
    ),
    District(
      identifier: 'minya_2',
      name: 'مغاغة والعدوة',
      seats: 2,
      color: Colors.indigo,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'الشريف'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'العمدة'),
        Candidate(id: '3', name: 'مرشح 3', nickName: 'مصطفي'),
        Candidate(id: '4', name: 'مرشح 4', nickName: 'البكري'),
        Candidate(id: '5', name: 'مرشح 5', nickName: 'البدري'),
        Candidate(id: '6', name: 'مرشح 6', nickName: 'السيد'),
        Candidate(id: '7', name: 'مرشح 7', nickName: 'عامر'),
        Candidate(id: '8', name: 'مرشح 8', nickName: 'عبدالمقصود'),
        Candidate(id: '9', name: 'مرشح 9', nickName: 'الشيخ'),
        Candidate(id: '10', name: 'مرشح 10', nickName: 'مغاوري'),
      ],
      governmentId: 'minya',
    ),
    District(
      identifier: 'minya_3',
      name: 'بني مزار ومطاي',
      seats: 2,
      color: Colors.teal,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'أبو مروان'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'الجعفري'),
        Candidate(id: '3', name: 'مرشح 3', nickName: 'محمد'),
        Candidate(id: '4', name: 'مرشح 4', nickName: 'بني'),
        Candidate(id: '5', name: 'مرشح 5', nickName: 'المنياوي'),
        Candidate(id: '6', name: 'مرشح 6', nickName: 'الصاوي'),
        Candidate(id: '7', name: 'مرشح 7', nickName: 'أبو ناصر'),
        Candidate(id: '8', name: 'مرشح 8', nickName: 'الشرقاوي'),
        Candidate(id: '9', name: 'مرشح 9', nickName: 'عبدربه'),
        Candidate(id: '10', name: 'مرشح 10', nickName: 'الرفاعي'),
      ],
      governmentId: 'minya',
    ),
    District(
      identifier: 'minya_4',
      name: 'سمالوط',
      seats: 2,
      color: Colors.orange,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'أبو سليم'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'أبو طه'),
        Candidate(id: '3', name: 'مرشح 3', nickName: 'السمالوطى'),
        Candidate(id: '4', name: 'مرشح 4', nickName: 'سعيد'),
        Candidate(id: '5', name: 'مرشح 5', nickName: 'البدوي'),
        Candidate(id: '6', name: 'مرشح 6', nickName: 'خطاب'),
        Candidate(id: '7', name: 'مرشح 7', nickName: 'سالم'),
        Candidate(id: '8', name: 'مرشح 8', nickName: 'منصور'),
        Candidate(id: '9', name: 'مرشح 9', nickName: 'أبو حسن'),
        Candidate(id: '10', name: 'مرشح 10', nickName: 'الهواري'),
      ],
      governmentId: 'minya',
    ),
    District(
      identifier: 'minya_5',
      name: 'أبو قرقاص',
      seats: 2,
      color: Colors.purple,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'النحاس'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'المنياوي'),
        Candidate(id: '3', name: 'مرشح 3', nickName: 'القرقاصي'),
        Candidate(id: '4', name: 'مرشح 4', nickName: 'مغاوري'),
        Candidate(id: '5', name: 'مرشح 5', nickName: 'أبو يوسف'),
        Candidate(id: '6', name: 'مرشح 6', nickName: 'السيد'),
        Candidate(id: '7', name: 'مرشح 7', nickName: 'الديب'),
        Candidate(id: '8', name: 'مرشح 8', nickName: 'العباسي'),
        Candidate(id: '9', name: 'مرشح 9', nickName: 'نجيب'),
        Candidate(id: '10', name: 'مرشح 10', nickName: 'أبو سليم'),
      ],
      governmentId: 'minya',
    ),
    District(
      identifier: 'minya_6',
      name: 'ملوي ودير مواس',
      seats: 4,
      color: Colors.red,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'أبو فارس'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'أبو أنور'),
        Candidate(id: '3', name: 'مرشح 3', nickName: 'أبو مازن'),
        Candidate(id: '4', name: 'مرشح 4', nickName: 'الديري'),
        Candidate(id: '5', name: 'مرشح 5', nickName: 'الملاوي'),
        Candidate(id: '6', name: 'مرشح 6', nickName: 'الحداد'),
        Candidate(id: '7', name: 'مرشح 7', nickName: 'أبو فارس'),
        Candidate(id: '8', name: 'مرشح 8', nickName: 'منصور'),
        Candidate(id: '9', name: 'مرشح 9', nickName: 'البدرى'),
        Candidate(id: '10', name: 'مرشح 10', nickName: 'سلامة'),
      ],
      governmentId: 'minya',
    ),
  ];


// ---------- Assiut ----------
  static final List<District> assiutDistricts = [
    District(
      identifier: 'assiut_1',
      name: 'بندر أسيوط',
      seats: 2,
      color: Colors.blueGrey,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'أبو عمر'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'البدري'),
        Candidate(id: '3', name: 'مرشح 3', nickName: 'السيوطي'),
        Candidate(id: '4', name: 'مرشح 4', nickName: 'المنسي'),
        Candidate(id: '5', name: 'مرشح 5', nickName: 'خيري'),
        Candidate(id: '6', name: 'مرشح 6', nickName: 'النقيب'),
        Candidate(id: '7', name: 'مرشح 7', nickName: 'الحمزاوي'),
        Candidate(id: '8', name: 'مرشح 8', nickName: 'العوامي'),
        Candidate(id: '9', name: 'مرشح 9', nickName: 'الخطاط'),
        Candidate(id: '10', name: 'مرشح 10', nickName: 'أبو زيد'),
      ],
      governmentId: 'assiut',
    ),
    District(
      identifier: 'assiut_2',
      name: 'ديروط',
      seats: 2,
      color: Colors.cyan,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'الدروي'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'السرنيني'),
        Candidate(id: '3', name: 'مرشح 3', nickName: 'الديروطي'),
        Candidate(id: '4', name: 'مرشح 4', nickName: 'عبدالدايم'),
        Candidate(id: '5', name: 'مرشح 5', nickName: 'صقر'),
        Candidate(id: '6', name: 'مرشح 6', nickName: 'البدوي'),
        Candidate(id: '7', name: 'مرشح 7', nickName: 'حسانين'),
        Candidate(id: '8', name: 'مرشح 8', nickName: 'أبو عيسى'),
        Candidate(id: '9', name: 'مرشح 9', nickName: 'الدالي'),
        Candidate(id: '10', name: 'مرشح 10', nickName: 'يوسف'),
      ],
      governmentId: 'assiut',
    ),
    District(
      identifier: 'assiut_3',
      name: 'القوصية',
      seats: 1,
      color: Colors.deepPurple,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'القوصي'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'النوبي'),
        Candidate(id: '3', name: 'مرشح 3', nickName: 'المليجي'),
        Candidate(id: '4', name: 'مرشح 4', nickName: 'أبو يوسف'),
        Candidate(id: '5', name: 'مرشح 5', nickName: 'الطوخي'),
        Candidate(id: '6', name: 'مرشح 6', nickName: 'عبدالمولى'),
        Candidate(id: '7', name: 'مرشح 7', nickName: 'العتماوي'),
        Candidate(id: '8', name: 'مرشح 8', nickName: 'سلام'),
        Candidate(id: '9', name: 'مرشح 9', nickName: 'المرسي'),
        Candidate(id: '10', name: 'مرشح 10', nickName: 'خطاب'),
      ],
      governmentId: 'assiut',
    ),
    District(
      identifier: 'assiut_4',
      name: 'منفلوط',
      seats: 1,
      color: Colors.green,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'المنفلوطي'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'الخطاب'),
        Candidate(id: '3', name: 'مرشح 3', nickName: 'الطاهر'),
        Candidate(id: '4', name: 'مرشح 4', nickName: 'النقراشي'),
        Candidate(id: '5', name: 'مرشح 5', nickName: 'العتماوي'),
        Candidate(id: '6', name: 'مرشح 6', nickName: 'خضير'),
        Candidate(id: '7', name: 'مرشح 7', nickName: 'حميد'),
        Candidate(id: '8', name: 'مرشح 8', nickName: 'سامي'),
        Candidate(id: '9', name: 'مرشح 9', nickName: 'فهمي'),
        Candidate(id: '10', name: 'مرشح 10', nickName: 'المنشاوي'),
      ],
      governmentId: 'assiut',
    ),
    District(
      identifier: 'assiut_5',
      name: 'أبنوب والفتح',
      seats: 2,
      color: Colors.orange,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'أبنوب'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'الفتحي'),
        Candidate(id: '3', name: 'مرشح 3', nickName: 'عبدالنور'),
        Candidate(id: '4', name: 'مرشح 4', nickName: 'حمزة'),
        Candidate(id: '5', name: 'مرشح 5', nickName: 'سراج'),
        Candidate(id: '6', name: 'مرشح 6', nickName: 'عبدالسلام'),
        Candidate(id: '7', name: 'مرشح 7', nickName: 'رمزي'),
        Candidate(id: '8', name: 'مرشح 8', nickName: 'الدسوقي'),
        Candidate(id: '9', name: 'مرشح 9', nickName: 'البدوي'),
        Candidate(id: '10', name: 'مرشح 10', nickName: 'مرزوق'),
      ],
      governmentId: 'assiut',
    ),
    District(
      identifier: 'assiut_6',
      name: 'أبوتيج وصدفا والغنايم',
      seats: 2,
      color: Colors.teal,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'أبوتيج'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'الصدفي'),
        Candidate(id: '3', name: 'مرشح 3', nickName: 'الغنايمي'),
        Candidate(id: '4', name: 'مرشح 4', nickName: 'أبو طارق'),
        Candidate(id: '5', name: 'مرشح 5', nickName: 'صابر'),
        Candidate(id: '6', name: 'مرشح 6', nickName: 'عبدالمنعم'),
        Candidate(id: '7', name: 'مرشح 7', nickName: 'أبو يوسف'),
        Candidate(id: '8', name: 'مرشح 8', nickName: 'جمال'),
        Candidate(id: '9', name: 'مرشح 9', nickName: 'هلال'),
        Candidate(id: '10', name: 'مرشح 10', nickName: 'البهنسي'),
      ],
      governmentId: 'assiut',
    ),
    District(
      identifier: 'assiut_7',
      name: 'ساحل سليم والبداري',
      seats: 1,
      color: Colors.pink,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'السلمي'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'البداري'),
        Candidate(id: '3', name: 'مرشح 3', nickName: 'عبدالحميد'),
        Candidate(id: '4', name: 'مرشح 4', nickName: 'أبو شريف'),
        Candidate(id: '5', name: 'مرشح 5', nickName: 'الطوخي'),
        Candidate(id: '6', name: 'مرشح 6', nickName: 'أمين'),
        Candidate(id: '7', name: 'مرشح 7', nickName: 'المنشاوي'),
        Candidate(id: '8', name: 'مرشح 8', nickName: 'الديب'),
        Candidate(id: '9', name: 'مرشح 9', nickName: 'القرشي'),
        Candidate(id: '10', name: 'مرشح 10', nickName: 'سلام'),
      ],
      governmentId: 'assiut',
    ),
  ];

  static final List<District> sohagDistricts = [
    District(
      identifier: 'sohag_1',
      name: 'بندر سوهاج',
      seats: 2,
      color: Colors.blue,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'السوهاجي'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'أبو زيد'),
      ],
      governmentId: 'sohag',
    ),
    District(
      identifier: 'sohag_2',
      name: 'أخميم وساقلته',
      seats: 2,
      color: Colors.indigo,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'أخميم'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'ساقلتي'),
      ],
      governmentId: 'sohag',
    ),
    District(
      identifier: 'sohag_3',
      name: 'المراغة',
      seats: 1,
      color: Colors.teal,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'المراغي'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'البليني'),
      ],
      governmentId: 'sohag',
    ),
    District(
      identifier: 'sohag_4',
      name: 'جهينة وطهطا',
      seats: 2,
      color: Colors.orange,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'الطهطاوي'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'الجهيني'),
      ],
      governmentId: 'sohag',
    ),
    District(
      identifier: 'sohag_5',
      name: 'البلينا',
      seats: 2,
      color: Colors.purple,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'البليناوي'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'جرجاوي'),
      ],
      governmentId: 'sohag',
    ),
    District(
      identifier: 'sohag_6',
      name: 'جرجا',
      seats: 2,
      color: Colors.red,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'جرجا'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'النجار'),
      ],
      governmentId: 'sohag',
    ),
    District(
      identifier: 'sohag_7',
      name: 'المنشأة ودار السلام',
      seats: 2,
      color: Colors.green,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'سلام'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'المنشاوي'),
      ],
      governmentId: 'sohag',
    ),
  ];

  static final List<District> qenaDistricts = [
    District(
      identifier: 'qena_1',
      name: 'قنا',
      seats: 3,
      color: Colors.blueGrey,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'القنائي'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'قوصي'),
      ],
      governmentId: 'qena',
    ),
    District(
      identifier: 'qena_2',
      name: 'نجع حمادي والوقف',
      seats: 2,
      color: Colors.cyan,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'نجعاوي'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'الوقفي'),
      ],
      governmentId: 'qena',
    ),
    District(
      identifier: 'qena_3',
      name: 'قوص ونقادة',
      seats: 2,
      color: Colors.deepPurple,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'قوص'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'نقادة'),
      ],
      governmentId: 'qena',
    ),
    District(
      identifier: 'qena_4',
      name: 'دشنا',
      seats: 1,
      color: Colors.teal,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'دشناوي'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'أبو عرب'),
      ],
      governmentId: 'qena',
    ),
    District(
      identifier: 'qena_5',
      name: 'أبو تشت',
      seats: 1,
      color: Colors.orange,
      icon: 'test',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'أبو تشت'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'العباسي'),
      ],
      governmentId: 'qena',
    ),
  ];

  static final List<District> luxorDistricts = [
    District(
      identifier: 'luxor_1',
      name: 'الأقصر',
      seats: 2,
      color: Colors.purple,
      icon: 'luxor',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'الأقصري'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'النجمي'),
      ],
      governmentId: 'luxor',
    ),
    District(
      identifier: 'luxor_2',
      name: 'إسنا وأرمنت',
      seats: 2,
      color: Colors.red,
      icon: 'luxor',
      candidates: [
        Candidate(id: '1', name: 'مرشح 1', nickName: 'إسناوي'),
        Candidate(id: '2', name: 'مرشح 2', nickName: 'أرمناوي'),
      ],
      governmentId: 'luxor',
    ),
  ];

  /// All sample districts combined (used by DistrictSelectionScreen)
  static final List<District> sampleDistricts = [
    ...minyaDistricts,
    ...assiutDistricts,
    ...sohagDistricts,
    ...qenaDistricts,
    ...luxorDistricts,
  ];

  /// Sample governments, default groups all sample districts together.
  static final List<Government> sampleGovernments = [
    Government(id: 'minya', name: 'المنيا', districts: minyaDistricts),
    Government(id: 'assiut', name: 'أسيوط', districts: assiutDistricts),
    Government(id: 'sohag', name: 'سوهاج', districts: sohagDistricts),
    Government(id: 'qena', name: 'قنا', districts: qenaDistricts),
    Government(id: 'luxor', name: 'الأقصر', districts: luxorDistricts),
  ];

  /// Global sample collections (app-wide, not tied to a specific district/government)
  static final List<CandidateCollection> sampleCollections = [
    CandidateCollection(
      id: 'col_1',
      name: 'قائمة التنمية',
      candidates: [
        Candidate(id: '1', name: 'مجدي السيد عبدالله البري', nickName: 'مجدي البري'),
        Candidate(id: '3', name: 'احمد ssss الجعبري', nickName: 'wer'),
        Candidate(id: '5', name: 'احمد eelre ek الجعبري', nickName: 'ee'),
      ],
    ),
    CandidateCollection(
      id: 'col_2',
      name: 'قائمة الإصلاح',
      candidates: [
        Candidate(id: '2', name: 'احمد مصطفي محمد الجعبري', nickName: 'ewe'),
        Candidate(id: '4', name: 'احمد مصطفي sfff الجعبري', nickName: 'erer'),
        Candidate(id: '6', name: 'احمد eelre ek الجعبري', nickName: 'ee'),
      ],
    ),
  ];
}
