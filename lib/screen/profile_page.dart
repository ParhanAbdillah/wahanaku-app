import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart'; // TAMBAHKAN INI

import '../account/account_settings_page.dart'; 
import '../account/privacy_security_page.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Inisialisasi locale agar DateFormat id_ID tidak error
  @override
  void initState() {
    super.initState();
    initializeDateFormatting('id_ID', null); // PERBAIKAN: Inisialisasi locale Indonesia
  }

  void _handleLogout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  Future<Map<String, dynamic>?> _getUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists) {
        return doc.data();
      }
    }
    return null;
  }

  Future<Map<String, dynamic>> _getUserStats() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return {'totalTickets': 0, 'rating': 0.0};

    try {
      final bookingsQuery = await FirebaseFirestore.instance
          .collection('bookings')
          .where('userId', isEqualTo: user.uid)
          .get();

      int totalTickets = bookingsQuery.docs.length;
      double rating = 0.0;
      
      if (totalTickets > 0) {
        double totalRating = 0.0;
        int ratedBookings = 0;
        for (var doc in bookingsQuery.docs) {
          final data = doc.data();
          if (data.containsKey('rating') && data['rating'] != null) {
            totalRating += (data['rating'] as num).toDouble();
            ratedBookings++;
          }
        }
        if (ratedBookings > 0) {
          rating = totalRating / ratedBookings;
        }
      }
      return {'totalTickets': totalTickets, 'rating': rating};
    } catch (e) {
      return {'totalTickets': 0, 'rating': 0.0};
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return FutureBuilder<List<dynamic>>(
      future: Future.wait([_getUserData(), _getUserStats()]),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Penanganan error jika snapshot gagal
        if (snapshot.hasError) {
          return Scaffold(body: Center(child: Text("Terjadi kesalahan: ${snapshot.error}")));
        }

        final userData = snapshot.data?[0] as Map<String, dynamic>?;
        final userStats = snapshot.data?[1] as Map<String, dynamic>?;

        final namaLengkap = userData?['nama'] ?? user?.displayName ?? "User WahanaKu";
        final email = userData?['email'] ?? user?.email ?? "-";
        final nomorHp = userData?['nomor_hp'] ?? "-";
        final totalTickets = userStats?['totalTickets'] ?? 0;
        final rating = userStats?['rating'] ?? 0.0;

        // PERBAIKAN: Logika penentuan tanggal member agar tidak error jika field null
        String memberSejak = "Januari 2025"; 
        if (userData != null && userData['createdAt'] != null) {
          try {
            DateTime createdAt;
            if (userData['createdAt'] is Timestamp) {
              createdAt = (userData['createdAt'] as Timestamp).toDate();
            } else {
              createdAt = DateTime.now();
            }
            memberSejak = DateFormat('MMMM yyyy', 'id_ID').format(createdAt);
          } catch (e) {
            memberSejak = DateFormat('MMMM yyyy', 'id_ID').format(DateTime.now());
          }
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF9FAFB),
          body: SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(context, namaLengkap, memberSejak, totalTickets, rating),
                _buildPersonalInfoSection(namaLengkap, email, nomorHp, memberSejak),
                _buildSettingsSection(context),
                _buildLogoutButton(context),
                const SizedBox(height: 100),
              ],
            ),
          ),
        );
      },
    );
  }

  // REFAKTOR: Memisahkan widget agar kode lebih rapi dan mudah dibaca
  Widget _buildHeader(BuildContext context, String nama, String sejak, int tiket, double rate) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 20,
        bottom: 40, left: 24, right: 24,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0A7EA4), Color(0xFF40E0D0)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Profil Saya", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 30),
          Row(
            children: [
              CircleAvatar(
                radius: 35, backgroundColor: Colors.white,
                child: Text(nama.isNotEmpty ? nama[0].toUpperCase() : "U",
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF0A7EA4))),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(nama, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  Text("Member sejak $sejak", style: const TextStyle(color: Colors.white70, fontSize: 13)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 30),
          Row(
            children: [
              _buildStatCard(tiket.toString(), "Total Tiket"),
              const SizedBox(width: 12),
              _buildStatCard(rate > 0 ? "⭐ ${rate.toStringAsFixed(1)}" : "⭐ 0.0", "Rating"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoSection(String nama, String email, String hp, String sejak) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Informasi Pribadi", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 20),
          _buildInfoTile(Icons.person_outline, "Nama Lengkap", nama),
          _buildInfoTile(Icons.email_outlined, "Email", email),
          _buildInfoTile(Icons.phone_android, "Nomor HP", hp),
          _buildInfoTile(Icons.calendar_today_outlined, "Member Sejak", sejak),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5)],
      ),
      child: Column(
        children: [
          _buildMenuTile(context, Icons.settings_outlined, "Pengaturan Akun", () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const AccountSettingsPage()));
          }),
          _buildMenuTile(context, Icons.help_outline, "Bantuan & FAQ", () {}),
          _buildMenuTile(context, Icons.security_outlined, "Privasi & Keamanan", () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const PrivacySecurityPage()));
          }),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        width: double.infinity, height: 55,
        child: ElevatedButton.icon(
          onPressed: () => _handleLogout(context),
          icon: const Icon(Icons.logout, color: Colors.white),
          label: const Text("Keluar dari Akun", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(15)),
        child: Column(
          children: [
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: const Color(0xFF0A7EA4).withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: const Color(0xFF0A7EA4), size: 20),
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildMenuTile(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.blue.withOpacity(0.05), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: Colors.blueAccent, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
      onTap: onTap,
    );
  }
}