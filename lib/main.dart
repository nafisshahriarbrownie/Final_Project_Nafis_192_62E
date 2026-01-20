import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth/auth_gate.dart';

//Fixed admin email
const String kAdminEmail = 'admin@lus.ac.bd';

//Supabase credentials 
const String supabaseUrl = 'https://uuazznrwupiyetzppcjy.supabase.co';
const String supabaseAnonKey = 'sb_publishable_uJ5zJAVJOoFiyPu1TUp7vw_qcMIY2iw';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LU CSE Teacher Review',
      theme: ThemeData(primarySwatch: Colors.indigo),

      //AuthGate decides login/admin/student
      home: const AuthGate(),

    );
  }
}
