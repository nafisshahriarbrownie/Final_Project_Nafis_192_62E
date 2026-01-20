import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../auth/login_page.dart';

class AdminReviewsPage extends StatefulWidget {
  const AdminReviewsPage({super.key});

  @override
  State<AdminReviewsPage> createState() => _AdminReviewsPageState();
}

class _AdminReviewsPageState extends State<AdminReviewsPage> {
  static const Color bgColor = Color(0xFFF6F7FB);
  static const Color cardColor = Color(0xFFE9EDF5);
  static const Color textColor = Color(0xFF3A4A6A);

  final SupabaseClient supabase = Supabase.instance.client;

  final List<String> _courses = const [
    'CSE-2231 • Data Communications',
    'CSE-3212 • Smartphone Application Development',
    'CSE-3115 • Numerical Methods',
    'CSE-3116 • Numerical Methods Sessional',
    'GED-1261 • Sustainable Development',
    'GED-1291 • Principles of Accounting',
  ];

  String _selectedCourse = 'CSE-2231 • Data Communications';

  Stream<List<Map<String, dynamic>>> _reviewsStream(String course) {
    return supabase
        .from('reviews')
        .stream(primaryKey: ['id'])
        .eq('course', course);
  }

  Future<void> _logout() async {
    await supabase.auth.signOut();

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,

      appBar: AppBar(
        title: const Text('Admin • Course Reviews'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: bgColor,
        surfaceTintColor: Colors.transparent,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Course selector
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: DropdownButtonFormField<String>(
                value: _selectedCourse,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Select Course',
                  filled: true,
                  fillColor: cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: _courses
                    .map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text(c, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    setState(() => _selectedCourse = v);
                  }
                },
              ),
            ),

            const SizedBox(height: 14),

            // Reviews list
            Expanded(
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: _reviewsStream(_selectedCourse),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final data = snapshot.data ?? [];
                  if (data.isEmpty) {
                    return const Center(child: Text('No reviews found.'));
                  }

                  return ListView.separated(
                    itemCount: data.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final r = data[index];

                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              r['teacher_name'] ?? 'Unknown Teacher',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              r['teacher_info'] ?? '',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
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
                                'Section ${r['section']}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: textColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              r['body'] ?? '',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),

     
      bottomNavigationBar: SafeArea(
        child: TextButton(onPressed: _logout, child: const Text('Logout')),
      ),
    );
  }
}
