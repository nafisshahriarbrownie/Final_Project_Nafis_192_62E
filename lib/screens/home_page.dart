import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'courses_page.dart';
import 'submitted_reviews_page.dart';
import 'profile_page.dart'; 
import '../auth/login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  static const Color drawerColor = Color(0xFF3A4A6A);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final supabase = Supabase.instance.client;

  Future<Map<String, dynamic>?> _getProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) return null;

    return await supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;
    final userEmail = user?.email ?? 'Unknown email';

    // fallback name from metadata
    final meta = user?.userMetadata;
    final metaName = meta?['name']?.toString().trim();
    final fallbackName = (metaName != null && metaName.isNotEmpty)
        ? metaName
        : 'Student';

    return Scaffold(
      drawer: Drawer(
        child: Column(
          children: [
            //shows uploaded profile photo
            FutureBuilder<Map<String, dynamic>?>(
              future: _getProfile(),
              builder: (context, snap) {
                final profile = snap.data;

                final userName = (profile?['name'] ?? fallbackName)
                    .toString()
                    .trim();
                final email = (profile?['email'] ?? userEmail)
                    .toString()
                    .trim();
                final avatarUrl = (profile?['avatar_url'] ?? '')
                    .toString()
                    .trim();

                return UserAccountsDrawerHeader(
                  accountName: Text(
                    userName,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  accountEmail: Text(email),
                  decoration: const BoxDecoration(color: HomePage.drawerColor),
                  currentAccountPicture: CircleAvatar(
                    backgroundColor: Colors.white,
                    backgroundImage: avatarUrl.isNotEmpty
                        ? NetworkImage(avatarUrl)
                        : null,
                    child: avatarUrl.isEmpty
                        ? Text(
                            userName.isNotEmpty
                                ? userName[0].toUpperCase()
                                : 'S',
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 22,
                              color: HomePage.drawerColor,
                            ),
                          )
                        : null,
                  ),
                );
              },
            ),

            // Profile Page menu
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profile'),
              onTap: () async {
                Navigator.pop(context);

                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfilePage()),
                );

                // refresh drawer header after coming back
                if (mounted) setState(() {});
              },
            ),

            const Divider(height: 1),//line separator

            //  Submitted reviews
            ListTile(
              leading: const Icon(Icons.list_alt_rounded),
              title: const Text('Submitted Reviews'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SubmittedReviewsPage(),
                  ),
                );
              },
            ),

            const Divider(height: 1),

            // Logout
            ListTile(
              leading: const Icon(Icons.logout_rounded),
              title: const Text('Logout'),
              onTap: () async {
                await supabase.auth.signOut();

                if (!context.mounted) return;

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),

      appBar: AppBar(
        title: const Text("LU CSE Teacher Review"),
        centerTitle: true,
      ),

      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/lu_bg.png', fit: BoxFit.contain),
          Container(color: Colors.black.withOpacity(0.5)),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),//flexible space
                const Text(
                  '“A good teacher can inspire hope,\nignite the imagination,\nand instill a love of learning.”',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CoursesPage()),
                      );
                    },
                    child: const Text(
                      'View Courses',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
