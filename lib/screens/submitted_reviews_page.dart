import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SubmittedReviewsPage extends StatefulWidget {
  const SubmittedReviewsPage({super.key});

  @override
  State<SubmittedReviewsPage> createState() => _SubmittedReviewsPageState();
}
class _SubmittedReviewsPageState extends State<SubmittedReviewsPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _controller = TextEditingController();
  final SupabaseClient supabase = Supabase.instance.client;

  //Stream only current user's reviews
  late final _reviewsStream = Supabase.instance.client
      .from('reviews')
      .stream(primaryKey: ['id'])
      .eq('uuid', Supabase.instance.client.auth.currentUser!.id)
      .order('created_at', ascending: false);

  // Update Review
  Future<void> _updateReview(int reviewId, String newText) async {
    await supabase.from('reviews').update({'body': newText}).eq('id', reviewId);
    _controller.clear();
  }

  // Delete Review
  Future<void> _deleteReview(int reviewId) async {
    await supabase.from('reviews').delete().eq('id', reviewId);
  }

  // SnackBar
  mySnackBar(context, content) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(content)));
    Navigator.pop(context); 
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Submitted Reviews"),
        backgroundColor: Colors.blueGrey,
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _reviewsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data ?? [];
          if (data.isEmpty) {
            return const Center(child: Text("No submitted reviews yet!!"));
          }

          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, index) {
              final review = data[index];

              final teacherName = (review['teacher_name'] ?? '').toString();
              final teacherInfo = (review['teacher_info'] ?? '').toString();
              final course = (review['course'] ?? '').toString();
              final section = (review['section'] ?? '').toString();
              final body = (review['body'] ?? '').toString();

              return Card(
                color: Colors.blueGrey,
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Left info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              teacherName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              teacherInfo,
                              style: const TextStyle(color: Colors.white70),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "$course | Section $section",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              body,
                              style: const TextStyle(color: Colors.white),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),

                      // Right buttons
                      Row(
                        children: [
                          IconButton(
                            onPressed: () {
                              _controller.text = body;

                              showDialog(
                                context: context,
                                builder: (context) {
                                  return SimpleDialog(
                                    title: const Text("Update Review"),
                                    contentPadding: const EdgeInsets.all(20),
                                    children: [
                                      Form(
                                        key: _formKey,
                                        child: TextFormField(
                                          controller: _controller,
                                          maxLines: 4,
                                          validator: (value) {
                                            if (value == null ||
                                                value.isEmpty) {
                                              return "Field can't be empty!!";
                                            }
                                            return null;
                                          },
                                          onFieldSubmitted: (value) async {
                                            if (_formKey.currentState!
                                                .validate()) {
                                              await _updateReview(
                                                review['id'],
                                                _controller.text,
                                              );
                                              mySnackBar(
                                                context,
                                                "Review updated successfully",
                                              );
                                            }
                                          },
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                      ElevatedButton(
                                        onPressed: () async {
                                          if (_formKey.currentState!
                                              .validate()) {
                                            await _updateReview(
                                              review['id'],
                                              _controller.text,
                                            );
                                            mySnackBar(
                                              context,
                                              "Review updated successfully",
                                            );
                                          }
                                        },
                                        child: const Text("Update"),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                            icon: const Icon(Icons.edit, color: Colors.white),
                          ),
                          IconButton(
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) {
                                  return SimpleDialog(
                                    title: const Text("Are you sure?"),
                                    contentPadding: const EdgeInsets.all(20),
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          ElevatedButton(
                                            onPressed: () {
                                              Navigator.pop(context);
                                            },
                                            child: const Text("Cancel"),
                                          ),
                                          const SizedBox(width: 10),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.red,
                                            ),
                                            onPressed: () async {
                                              await _deleteReview(review['id']);
                                              mySnackBar(
                                                context,
                                                "Deleted successfully",
                                              );
                                            },
                                            child: const Text("Delete"),
                                          ),
                                        ],
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                            icon: const Icon(Icons.delete, color: Colors.white),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
