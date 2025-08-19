import 'package:flutter/material.dart';
import 'package:voting/models/candidate.dart';

class District {
  final String identifier;
  final String name;
  final int seats;
  final Color color;
  final String icon;
  final List<Candidate> candidates;

  District({
    required this.identifier,
    required this.name,
    required this.seats,
    required this.color,
    required this.icon,
    required this.candidates,
  });

  static List<District> getAllDistricts() {
    return [
      District(
        identifier: "1",
        name: "الغربية",
        seats: 1,
        color: Colors.blue,
        icon: "grabia",
        candidates: [
          Candidate(id: '1', name: 'مجدي البري'),
          Candidate(id: '2', name: 'الجعبري'),
        ],
      ),
      District(
        identifier: "2",
        name: "بني سويف",
        seats: 1,
        color: Colors.indigo,
        icon: "benisweif",
        candidates: [
          Candidate(id: '4', name: 'دكتور هشام مجدي'),
          Candidate(id: '5', name: 'علي فايز الفرجاني'),
        ],
      ),
      District(
        identifier: "3",
        name: "الوادي الجديد",
        seats: 1,
        color: Colors.red,
        icon: "new_vallyey",
        candidates: [
          Candidate(id: '7', name: 'عبدالحكم جبالي'),
          Candidate(id: '8', name: 'خيري طليب'),
        ],
      ),
      District(
        identifier: "4",
        name: "الاقصر",
        seats: 1,
        color: Colors.orange,
        icon: "luxor",
        candidates: [
          Candidate(id: '10', name: 'الشيخ الضبعاوي'),
          Candidate(id: '11', name: 'العمدة محمد يسين'),
        ],
      ),
      District(
        identifier: "5",
        name: "الاسماعيلية",
        seats: 1,
        color: Colors.green,
        icon: "ismailia",
        candidates: [
          Candidate(id: '13', name: 'مجدي زايد'),
          Candidate(id: '14', name: 'محمد غنام'),
        ],
      ),
    ];
  }
}
