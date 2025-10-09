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

  /// Sample districts used in demos and previews.
  static final List<District> sampleDistricts = [
    District(
      identifier: '1',
      name: 'الغربية',
      seats: 3,
      color: Colors.blue,
      icon: 'grabia',
      candidates: [
        Candidate(id: '1', name: 'مجدي السيد عبدالله البري', nickName: 'مجدي البري'),
        Candidate(id: '2', name: 'احمد مصطفي محمد الجعبري', nickName: 'ewe'),
        Candidate(id: '3', name: 'احمد ssss الجعبري', nickName: 'wer'),
        Candidate(id: '4', name: 'احمد مصطفي sfff الجعبري', nickName: 'erer'),
        Candidate(id: '5', name: 'احمد eelre ek الجعبري', nickName: 'ee'),
        Candidate(id: '6', name: 'احمد eelre ek الجعبري', nickName: 'ee'),
        Candidate(id: '7', name: 'sadsij  ek الجعبري', nickName: 'sj'),
      ],
      governmentId: defaultGovernmentId,
      candidateCollections: [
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
      ],
    ),
    District(
      identifier: '2',
      name: 'بنى سويف',
      seats: 1,
      color: Colors.indigo,
      icon: 'benisweif',
      candidates: [
        Candidate(id: '1', name: 'هشام محمد مجدي محمد عبدالمجيد', nickName: 'دكتور هشام مجدي'),
        Candidate(id: '2', name: 'علي فايز بدوي علي', nickName: 'علي فايز الفرجاني'),
      ],
      governmentId: defaultGovernmentId,
    ),
    District(
      identifier: '3',
      name: 'الوادى الجديد',
      seats: 1,
      color: Colors.red,
      icon: 'new_vallyey',
      candidates: [
        Candidate(id: '1', name: 'عبدالحكم احمد جبالي عيسي', nickName: 'عبدالحكم جبالي'),
        Candidate(id: '2', name: 'خيري محمد خضر علي', nickName: 'خيري طليب'),
      ],
      governmentId: defaultGovernmentId,
    ),
    District(
      identifier: '4',
      name: 'الأقصر',
      seats: 1,
      color: Colors.orange,
      icon: 'luxor',
      candidates: [
        Candidate(id: '1', name: 'محمد عبدالعليم حسين محمد', nickName: 'الشيخ الضبعاوي'),
        Candidate(id: '2', name: 'محمد محمود يسن ابو السعود', nickName: 'العمدة محمد يسين'),
      ],
      governmentId: defaultGovernmentId,
    ),
    District(
      identifier: '5',
      name: 'الإسماعيلية',
      seats: 1,
      color: Colors.green,
      icon: 'ismailia',
      candidates: [
        Candidate(id: '1', name: 'مجدي سعد علي زايد', nickName: 'مجدي زايد'),
        Candidate(id: '2', name: 'محمد غنام احمد عمر', nickName: 'محمد غنام'),
      ],
      governmentId: defaultGovernmentId,
    ),
  ];

  /// Sample governments, default groups all sample districts together.
  static final List<Government> sampleGovernments = [
    Government(
      id: defaultGovernmentId,
      name: 'الحكومة الافتراضية',
      districts: sampleDistricts,
    )
  ];
}
