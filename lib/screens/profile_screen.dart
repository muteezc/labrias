import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/app_colors.dart';
import '../widgets/custom_app_bar.dart';
import '../services/auth_service.dart';
import 'analysis_history_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  Future<void> _pickImage(User user) async {
    try {
      // Kompres ukuran gambar agar muat di Database Firestore
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery, 
        imageQuality: 30,
        maxWidth: 250,
        maxHeight: 250,
      );
      
      if (pickedFile != null) {
        setState(() {
          _isUploading = true;
        });

        // Konversi gambar ke wujud teks Base64
        final bytes = await pickedFile.readAsBytes();
        final base64String = base64Encode(bytes);

        // Simpan langsung ke Firestore Database
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'profileImageBase64': base64String,
        }, SetOptions(merge: true));

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Foto profil berhasil diperbarui!')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengubah foto: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(),
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.userChanges(),
        builder: (context, authSnapshot) {
          final user = authSnapshot.data;
          final isLoggedIn = user != null;

          return SingleChildScrollView(
            child: Column(
              children: [
                // Header Profile
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppColors.accent2,
                    border: Border(bottom: BorderSide(color: AppColors.borderLight)),
                  ),
                  child: Column(
                    children: [
                      StreamBuilder<DocumentSnapshot>(
                        stream: isLoggedIn 
                            ? FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots()
                            : const Stream.empty(),
                        builder: (context, docSnapshot) {
                          String? base64Image;
                          if (docSnapshot.hasData && docSnapshot.data!.exists) {
                            final data = docSnapshot.data!.data() as Map<String, dynamic>?;
                            base64Image = data?['profileImageBase64'];
                          }

                          return GestureDetector(
                            onTap: isLoggedIn && !_isUploading ? () => _pickImage(user) : null,
                            child: Stack(
                              alignment: Alignment.bottomRight,
                              children: [
                                Container(
                                  width: 90,
                                  height: 90,
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppColors.primaryLight, width: 2),
                                    image: isLoggedIn && base64Image != null && base64Image.isNotEmpty
                                        ? DecorationImage(
                                            image: MemoryImage(base64Decode(base64Image)),
                                            fit: BoxFit.cover,
                                          )
                                        : null,
                                  ),
                                  child: _isUploading
                                      ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                                      : (isLoggedIn && base64Image != null && base64Image.isNotEmpty)
                                          ? null
                                          : const Icon(LucideIcons.user, color: AppColors.primary, size: 40),
                                ),
                                if (isLoggedIn && !_isUploading)
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: const BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(LucideIcons.camera, color: AppColors.white, size: 14),
                                  ),
                              ],
                            ),
                          );
                        }
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isLoggedIn ? (user.displayName ?? 'Sobat Cantik') : 'Tamu',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 22),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isLoggedIn ? (user.email ?? '') : 'Belum Login. Siap tampil memukau hari ini?',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textLight),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                if (isLoggedIn) ...[
                  _buildSectionTitle(context, 'Aktivitas Saya'),
                  _buildMenuItem(context, LucideIcons.history, 'Riwayat Analisis', 'Lihat kembali hasil deteksi rona kulit sebelumnya.', () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const AnalysisHistoryScreen()));
                  }),
                  const SizedBox(height: 24),
                ],

                _buildSectionTitle(context, 'Akun'),
                if (!isLoggedIn)
                  _buildMenuItem(context, LucideIcons.logIn, 'Login / Daftar Akun', 'Masuk untuk membuka fitur Try-On, Katalog, dan menyimpan riwayat analisis Anda.', () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
                  })
                else
                  _buildMenuItem(context, LucideIcons.logOut, 'Keluar', 'Akhiri sesi Anda saat ini.', () async {
                    await AuthService().signOut();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Berhasil keluar.')),
                    );
                  }),
              ],
            ),
          );
        }
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            letterSpacing: 1.5,
            color: AppColors.primaryLight,
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.cardBgLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textLight),
      ),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textLight),
      onTap: onTap,
    );
  }
}
