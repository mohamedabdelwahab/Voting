import 'package:flutter/material.dart';
import '../models/district.dart';

class DetailsScreen extends StatelessWidget {
  final District district;

  const DetailsScreen({super.key, required this.district});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(district.name),
          backgroundColor: const Color(0xFF7B2FF7),
        ),
        body: Center(
          child: Card(
            elevation: 5,
            margin: const EdgeInsets.all(20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: district.color.withOpacity(0.2),
                    child: Image.asset(
                      "assets/images/" + district.icon + ".jpg",
                      height: 40,
                      width: 40,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    district.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "عدد المقاعد: ${district.seats}",
                    style: const TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
