import 'package:flutter/material.dart';
import 'package:voting/widgets/stat_box.dart';

/// VotingStatsRow
/// Displays invalid, valid, and total vote counts with styles.
class VotingStatsRow extends StatelessWidget {
  const VotingStatsRow({
    super.key,
    required this.invalid,
    required this.valid,
    required this.total,
    required this.onEditInvalid,
  });

  final int invalid;
  final int valid;
  final int total;
  final VoidCallback onEditInvalid;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: StatBox(
              title: 'الأصوات الباطلة',
              value: invalid.toString(),
              color: const Color.fromARGB(255, 153, 4, 4),
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 254, 242, 242),
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              icon: InkWell(
                onTap: onEditInvalid,
                child: Image.asset(
                  height: 40,
                  width: 40,
                  "assets/images/edit.png",
                ),
              ),
            ),
          ),
          Expanded(
            child: StatBox(
              title: 'الأصوات الصحيحة',
              value: valid.toString(),
              color: const Color.fromARGB(255, 14, 174, 0),
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 240, 253, 244),
              ),
            ),
          ),
          Expanded(
            child: StatBox(
              title: 'إجمالي الأصوات',
              value: total.toString(),
              color: Colors.black,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
