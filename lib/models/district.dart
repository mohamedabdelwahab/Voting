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
          Candidate(id: '1', name: 'مجدي البري', nickName: 'lkdj'),
          Candidate(id: '2', name: 'الجعبري', nickName: 'lkdj'),
        ],
      ),
      District(
        identifier: "2",
        name: "بني سويف",
        seats: 1,
        color: Colors.indigo,
        icon: "benisweif",
        candidates: [
          Candidate(id: '4', name: 'دكتور هشام مجدي', nickName: 'lkdj'),
          Candidate(id: '5', name: 'علي فايز الفرجاني', nickName: 'lkdj'),
        ],
      ),
      District(
        identifier: "3",
        name: "الوادي الجديد",
        seats: 1,
        color: Colors.red,
        icon: "new_vallyey",
        candidates: [
          Candidate(id: '7', name: 'عبدالحكم جبالي', nickName: 'lkdj'),
          Candidate(id: '8', name: 'خيري طليب', nickName: 'lkdj'),
        ],
      ),
      District(
        identifier: "4",
        name: "الاقصر",
        seats: 1,
        color: Colors.orange,
        icon: "luxor",
        candidates: [
          Candidate(id: '10', name: 'الشيخ الضبعاوي', nickName: 'lkdj'),
          Candidate(id: '11', name: 'العمدة محمد يسين', nickName: 'lkdj'),
        ],
      ),
      District(
        identifier: "5",
        name: "الاسماعيلية",
        seats: 1,
        color: Colors.green,
        icon: "ismailia",
        candidates: [
          Candidate(id: '13', name: 'مجدي زايد', nickName: 'lkdj'),
          Candidate(id: '14', name: 'محمد غنام', nickName: 'lkdj'),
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
