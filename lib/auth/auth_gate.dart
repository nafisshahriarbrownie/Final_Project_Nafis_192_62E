import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_page.dart';
import '../screens/home_page.dart';
import '../screens/admin_reviews_page.dart';

//Fixed admin email
const String kAdminEmail = 'admin@lus.ac.bd';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final user = Supabase.instance.client.auth.currentUser;

        //User not logged in
        if (user == null) {
          return const LoginPage();
        }

        final email = user.email?.toLowerCase();

        //Admin user
        if (email == kAdminEmail) {
          return const AdminReviewsPage();
        }

        //Normal student
        return const HomePage();
      },
    );
  }
}
