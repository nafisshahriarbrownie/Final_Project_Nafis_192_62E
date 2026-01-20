import 'package:flutter/material.dart';
import 'review_page.dart';

class SectionScreen extends StatelessWidget {
  const SectionScreen({super.key, required this.course});
  final String course;
  static const Color bgColor = Color(0xFFF6F7FB);
  static const Color cardColor = Color(0xFFE9EDF5);
  static const Color textColor = Color(0xFF3A4A6A);

  @override
  Widget build(BuildContext context) {
    final sections = List.generate(9, (i) => String.fromCharCode(65 + i));

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text('Select Section'),
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 3,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.3,
          children: sections.map((s) {
            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReviewPage(course: course, section: s),
                  ),
                );
              },
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  s,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
