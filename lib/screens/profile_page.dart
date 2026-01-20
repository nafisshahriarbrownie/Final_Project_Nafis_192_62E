import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final supabase = Supabase.instance.client;

  bool loading = true;
  bool uploading = false;

  String name = '';
  String email = '';
  String? avatarUrl;

  
  Uint8List? _imageBytes;
  String? _fileExtension;
  String? _fileName;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final data = await supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    final metaName = (user.userMetadata?['name'] ?? '').toString();

    setState(() {
      name = (data?['name'] ?? metaName).toString();
      email = (data?['email'] ?? (user.email ?? '')).toString();
      avatarUrl = data?['avatar_url'] as String?;
      loading = false;
    });

    // Ensure row exists
    await supabase.from('profiles').upsert({
      'id': user.id,
      'name': name,
      'email': email,
      'avatar_url': avatarUrl,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  //Pick image (WEB SAFE)
  Future<void> pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true, // IMPORTANT for web
    );

    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;

    setState(() {
      _imageBytes = file.bytes;
      _fileExtension = (file.extension ?? 'jpg').toLowerCase();
      _fileName = file.name;
    });

    if (_imageBytes == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to read file bytes. Try again.")),
      );
    }
  }

  //Upload image 
  Future<void> uploadImage() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    if (_imageBytes == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Pick an image first")));
      return;
    }

    setState(() => uploading = true);

    try {
      final ext = (_fileExtension ?? 'jpg').toLowerCase();

      // Store per user 
      final path = '${user.id}/avatar.$ext';

      await supabase.storage
          .from('avatars')
          .uploadBinary(
            path,
            _imageBytes!,
            fileOptions: FileOptions(upsert: true, contentType: 'image/$ext'),
          );

      final publicUrl = supabase.storage.from('avatars').getPublicUrl(path);

      // Save URL in profiles table
      await supabase.from('profiles').upsert({
        'id': user.id,
        'name': name,
        'email': email,
        'avatar_url': publicUrl,
        'updated_at': DateTime.now().toIso8601String(),
      });

      setState(() {
        avatarUrl = publicUrl;
        // clear selected file after upload (optional)
        _imageBytes = null;
        _fileName = null;
        _fileExtension = null;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Uploaded")));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 156, 158, 167),
      appBar: AppBar(
        title: const Text("Profile"),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 113, 136, 109),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 44,
                  backgroundColor: Colors.grey.shade300,
                  backgroundImage: (avatarUrl != null && avatarUrl!.isNotEmpty)
                      ? NetworkImage(avatarUrl!)
                      : null,
                  child: (avatarUrl == null || avatarUrl!.isEmpty)
                      ? Text(
                          name.isNotEmpty ? name[0].toUpperCase() : 'U',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 12),

                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(email, style: TextStyle(color: Colors.grey.shade700)),
                const SizedBox(height: 18),

                Text(
                  _fileName != null
                      ? "$_fileName Selected"
                      : "No Image Selected",
                ),
                const SizedBox(height: 14),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: pickImage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 113, 136, 109),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text("Pick Image"),
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: uploading ? null : uploadImage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 113, 136, 109),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(uploading ? "Uploading..." : "Upload Image"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
