import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:voting/models/candidate.dart';
import 'package:voting/models/vote_models.dart';

class District {
  final String identifier;
  final String name;
  final int seats;
  final Color color;
  final String icon;
  final List<Candidate> candidates;

  bool hasVotes;

  District({
    required this.identifier,
    required this.name,
    required this.seats,
    required this.color,
    required this.icon,
    required this.candidates,
    this.hasVotes = false,
  });

  /// تحميل جميع الدوائر مع حالة التصويت
  static Future<List<District>> loadAllDistricts() async {
    final districts = [
      District(
        identifier: "1",
        name: "الغربية",
        seats: 1,
        color: Colors.blue,
        icon: "grabia",
        candidates: [
          Candidate(
            id: '1',
            name: 'مجدي السيد عبدالله البري',
            nickName: 'مجدي البري',
          ),
          Candidate(
            id: '2',
            name: 'احمد مصطفي محمد الجعبري',
            nickName: 'الجعبري',
          ),
        ],
      ),
      District(
        identifier: "2",
        name: "بنى سويف",
        seats: 1,
        color: Colors.indigo,
        icon: "benisweif",
        candidates: [
          Candidate(
            id: '1',
            name: 'هشام محمد مجدي محمد عبدالمجيد',
            nickName: 'دكتور هشام مجدي',
          ),
          Candidate(
            id: '2',
            name: 'علي فايز بدوي علي',
            nickName: 'علي فايز الفرجاني',
          ),
        ],
      ),
      District(
        identifier: "3",
        name: "الوادى الجديد",
        seats: 1,
        color: Colors.red,
        icon: "new_vallyey",
        candidates: [
          Candidate(
            id: '1',
            name: 'عبدالحكم احمد جبالي عيسي',
            nickName: 'عبدالحكم جبالي',
          ),
          Candidate(id: '2', name: 'خيري محمد خضر علي', nickName: 'خيري طليب'),
        ],
      ),
      District(
        identifier: "4",
        name: "الأقصر",
        seats: 1,
        color: Colors.orange,
        icon: "luxor",
        candidates: [
          Candidate(
            id: '1',
            name: 'محمد عبدالعليم حسين محمد',
            nickName: 'الشيخ الضبعاوي',
          ),
          Candidate(
            id: '2',
            name: 'محمد محمود يسن ابو السعود',
            nickName: 'العمدة محمد يسين',
          ),
        ],
      ),
      District(
        identifier: "5",
        name: "الإسماعيلية",
        seats: 1,
        color: Colors.green,
        icon: "ismailia",
        candidates: [
          Candidate(id: '1', name: 'مجدي سعد علي زايد', nickName: 'مجدي زايد'),
          Candidate(id: '2', name: 'محمد غنام احمد عمر', nickName: 'محمد غنام'),
        ],
      ),
    ];

    // تحميل حالة كل دائرة
    for (final d in districts) {
      final box = await Hive.openBox<Vote>('votes_${d.identifier}');
      d.hasVotes = box.isNotEmpty;
    }

    return districts;
  }
}
