import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  
  bool _isLoading = false;
  bool _obscurePassword = true;

  Future<void> _register() async {
    // 1. Validasi Input Dasar
    if (_nameController.text.trim().isEmpty || 
        _emailController.text.trim().isEmpty || 
        _phoneController.text.trim().isEmpty || 
        _passwordController.text.trim().isEmpty) {
      _showSnackBar("Semua field harus diisi", Colors.orange);
      return;
    }

    if (_passwordController.text.length < 6) {
      _showSnackBar("Password minimal 6 karakter", Colors.orange);
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      // 2. Buat Akun di Firebase Authentication
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      String uid = userCredential.user!.uid;
      
      // 3. Simpan Data ke Firestore dengan ROLE 'buyer' secara permanen
      // Petugas tidak akan pernah bisa daftar dari sini
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'uid': uid,
        'nama': _nameController.text.trim(), // Field 'nama' digunakan di login_page
        'email': _emailController.text.trim(),
        'nomor_hp': _phoneController.text.trim(),
        'role': 'buyer', // PENGUNCI KEAMANAN: Default selalu pembeli
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        _showSnackBar("Akun berhasil dibuat! Silakan masuk.", Colors.green);
        Navigator.pop(context); // Kembali ke halaman login
      }
    } on FirebaseAuthException catch (e) {
      _showSnackBar(_handleAuthError(e), Colors.red);
    } catch (e) {
      _showSnackBar("Terjadi kesalahan sistem", Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Helper untuk pesan error
  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  // Helper untuk mapping error Firebase
  String _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use': return "Email sudah terdaftar.";
      case 'invalid-email': return "Format email salah.";
      case 'weak-password': return "Password terlalu lemah.";
      default: return "Gagal mendaftar. Coba lagi.";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0A7EA4), Color(0xFF0B95C4), Color(0xFF40E0D0)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo Icon
                Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.waves, color: Colors.white, size: 32),
                ),
                const SizedBox(height: 16),
                const Text("Daftar ke WAHANAKU", 
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white)),
                const SizedBox(height: 32),

                // Form Container
                Container(
                  padding: const EdgeInsets.all(28.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInputLabel("Nama Lengkap"),
                      _buildTextField(_nameController, "Nama Anda", Icons.person_outline),
                      
                      const SizedBox(height: 16),
                      _buildInputLabel("Email"),
                      _buildTextField(_emailController, "emailanda@example.com", Icons.mail_outline, keyboardType: TextInputType.emailAddress),
                      
                      const SizedBox(height: 16),
                      _buildInputLabel("Nomor HP"),
                      _buildTextField(_phoneController, "08123456789", Icons.phone_android_outlined, keyboardType: TextInputType.phone),
                      
                      const SizedBox(height: 16),
                      _buildInputLabel("Kata Sandi"),
                      _buildTextField(_passwordController, "Minimal 6 karakter", Icons.lock_outline, isPassword: true),
                      
                      const SizedBox(height: 32),

                      // Tombol Daftar
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xFF0A7EA4), Color(0xFF40E0D0)]),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _register,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            child: _isLoading 
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text("Daftar Akun Baru", 
                                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      Center(
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("Sudah punya akun? Masuk di sini", 
                            style: TextStyle(color: Color(0xFF0A7EA4), fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(label, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600, fontSize: 13)),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, {bool isPassword = false, TextInputType keyboardType = TextInputType.text}) {
    return TextField(
      controller: controller,
      obscureText: isPassword ? _obscurePassword : false,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 14, color: Colors.black),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400]),
        prefixIcon: Icon(icon, color: Colors.grey, size: 20),
        suffixIcon: isPassword 
          ? IconButton(
              icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            )
          : null,
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF0A7EA4), width: 2),
        ),
      ),
    );
  }
}