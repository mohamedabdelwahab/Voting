import 'package:flutter/material.dart';
import 'package:voting/models/candidate.dart';

class District {
  final String identifier;
  final String name;
  final int seats;
  final Color color;
  final IconData icon;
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
        name: "الإسكندرية",
        seats: 3,
        color: Colors.blue,
        icon: Icons.location_city,
        candidates: [
          Candidate(id: '1', name: 'محمد محروس'),
          Candidate(id: '2', name: 'إلهام عبد البدع'),
          Candidate(id: '3', name: 'أحمد فؤاد'),
        ],
      ),
      District(
        identifier: "2",
        name: "أسوان",
        seats: 3,
        color: Colors.indigo,
        icon: Icons.star,
        candidates: [
          Candidate(id: '4', name: 'مريم علي'),
          Candidate(id: '5', name: 'سيف الدين'),
          Candidate(id: '6', name: 'نور الهدى'),
        ],
      ),
      District(
        identifier: "3",
        name: "سوهاج",
        seats: 3,
        color: Colors.red,
        icon: Icons.flag,
        candidates: [
          Candidate(id: '7', name: 'شادي محمود'),
          Candidate(id: '8', name: 'إسراء حسن'),
          Candidate(id: '9', name: 'عمر يوسف'),
        ],
      ),
      District(
        identifier: "4",
        name: "قنا",
        seats: 3,
        color: Colors.orange,
        icon: Icons.account_balance,
        candidates: [
          Candidate(id: '10', name: 'طارق علي'),
          Candidate(id: '11', name: 'منى خالد'),
          Candidate(id: '12', name: 'يوسف إبراهيم'),
        ],
      ),
      District(
        identifier: "5",
        name: "الفيوم",
        seats: 3,
        color: Colors.green,
        icon: Icons.landscape,
        candidates: [
          Candidate(id: '13', name: 'ليلى محمود'),
          Candidate(id: '14', name: 'عبدالله حسين'),
          Candidate(id: '15', name: 'سارة أحمد'),
        ],
      ),
    ];
  }
}
