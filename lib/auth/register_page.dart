import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController batchController = TextEditingController();
  final TextEditingController deptController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _loading = false;

  final RegExp nameRegex = RegExp(r'^[A-Za-z .]+$');
  final RegExp emailRegex = RegExp(r'^cse_0182320012101[0-9]{3}@lus\.ac\.bd$');
  final RegExp batchRegex = RegExp(r'^62$');
  final RegExp deptRegex = RegExp(r'^CSE|cse$');
  final RegExp passwordRegex = RegExp(
    r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d]{6,}$',
  );

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    batchController.dispose();
    deptController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final email = emailController.text.trim();
      final password = passwordController.text;

      final res = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
        data: {
          'name': nameController.text.trim(),
          'batch': batchController.text.trim(),
          'dept': deptController.text.trim(),
        },
      );

      if (res.user == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Signup failed: user not created"),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Registered! Now login with your email & password."),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: Colors.red),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 156, 158, 167),
      appBar: AppBar(
        title: const Text("Registration"),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 113, 136, 109),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Card(
            elevation: 6,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const Text(
                      "Create Account",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color.fromARGB(255, 113, 136, 109),
                      ),
                    ),
                    const SizedBox(height: 25),

                    _buildField(
                      controller: nameController,
                      label: "Name",
                      icon: Icons.person,
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return "This field cannot be empty";
                        if (!nameRegex.hasMatch(value)) return "Invalid format";
                        return null;
                      },
                    ),

                    const SizedBox(height: 15),

                    _buildField(
                      controller: emailController,
                      label: "Email",
                      icon: Icons.email,
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return "This field cannot be empty";
                        if (!emailRegex.hasMatch(value))
                          return "Invalid format";
                        return null;
                      },
                    ),

                    const SizedBox(height: 15),

                    _buildField(
                      controller: batchController,
                      label: "Batch",
                      icon: Icons.confirmation_number,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return "This field cannot be empty";
                        if (!batchRegex.hasMatch(value))
                          return "Invalid format";
                        return null;
                      },
                    ),

                    const SizedBox(height: 15),

                    _buildField(
                      controller: deptController,
                      label: "Department",
                      icon: Icons.school,
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return "This field cannot be empty";
                        if (!deptRegex.hasMatch(value)) return "Invalid format";
                        return null;
                      },
                    ),

                    const SizedBox(height: 15),

                    TextFormField(
                      controller: passwordController,
                      obscureText: _obscurePassword,
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return "This field cannot be empty";
                        if (!passwordRegex.hasMatch(value))
                          return "Invalid format";
                        return null;
                      },
                      decoration: InputDecoration(
                        labelText: "Password",
                        prefixIcon: const Icon(Icons.lock),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),



                    //  Confirm Password Field
                    TextFormField(
                      controller:
                          TextEditingController(), 
                      obscureText: _obscurePassword,
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return "This field cannot be empty";
                        if (value != passwordController.text)
                          return "Passwords do not match";
                        return null;
                      },
                      decoration: InputDecoration(
                        labelText: "Confirm Password",
                        prefixIcon: const Icon(Icons.lock),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),


                    const SizedBox(height: 30),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(
                            255,
                            113,
                            136,
                            109,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _loading ? null : _register,
                        child: _loading
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                "Register",
                                style: TextStyle(fontSize: 18),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
