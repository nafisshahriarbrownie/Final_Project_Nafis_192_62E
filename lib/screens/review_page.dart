import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key, required this.course, required this.section});

  final String course;
  final String section;

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  static const Color bgColor = Color(0xFFF6F7FB);
  static const Color cardColor = Color(0xFFE9EDF5);
  static const Color textColor = Color(0xFF3A4A6A);

  final TextEditingController _reviewController = TextEditingController();
  bool _saving = false;

  final SupabaseClient supabase = Supabase.instance.client;

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Map<String, String> _teacherForCourse(String courseLabel) {
    final lower = courseLabel.toLowerCase();

    if (lower.contains('data communications')) {
      return {
        'name': 'Monjila Moni',
        'info': 'Lecturer, Dept of CSE, Leading University',
      };
    }
    if (lower.contains('smartphone application development')) {
      return {
        'name': 'Nargis Jahan Lisa',
        'info': 'Lecturer, Dept of CSE, Leading University',
      };
    }
    if (lower.contains('numerical methods sessional') ||
        (lower.contains('numerical methods') && lower.contains('cse-3116'))) {
      return {
        'name': 'Sadekur Rahman Roni',
        'info': 'Lecturer, Dept of CSE, Leading University',
      };
    }
    if (lower.contains('numerical methods')) {
      return {
        'name': 'Sadekur Rahman Roni',
        'info': 'Lecturer, Dept of CSE, Leading University',
      };
    }
    if (lower.contains('sustainable development')) {
      return {
        'name': 'Nujhat Madeha',
        'info': 'Lecturer, Dept of CSE, Leading University',
      };
    }
    if (lower.contains('principles of accounting')) {
      return {
        'name': 'Mahir Mushfiq',
        'info': 'Lecturer, Dept of BBA, Leading University',
      };
    }

    return {'name': 'Unknown Teacher', 'info': 'Leading University'};
  }

  Future<void> _saveReview() async {
    final text = _reviewController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write a review first.')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final user = supabase.auth.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Not logged in')));
        return;
      }

      final teacher = _teacherForCourse(widget.course); 

      await supabase.from('reviews').insert({
        'uuid': user.id,
        'course': widget.course,
        'section': widget.section,
        'teacher_name': teacher['name']!,
        'teacher_info': teacher['info']!,
        'body': text,
      });

      if (!mounted) return;
      _reviewController.clear();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Review saved ✅')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final teacher = _teacherForCourse(widget.course);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text('Write Review'),
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: bgColor,
        surfaceTintColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    teacher['name']!,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    teacher['info']!,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${widget.course}  |  Section ${widget.section}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your Review',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _reviewController,
                    maxLines: 6,
                    decoration: InputDecoration(
                      hintText: 'Write your experience with this teacher...',
                      filled: true,
                      fillColor: cardColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _saveReview,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3A4A6A),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _saving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text(
                              'Save Review',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
