import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_colors.dart';
import '../screens/home_screen.dart';
import '../screens/catalog_screen.dart';
import '../screens/guide_screen.dart';
import '../screens/analysis_screen.dart';
import '../screens/try_on_screen.dart';
import '../screens/analysis_history_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.background,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.only(top: 60, bottom: 20, left: 24, right: 24),
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.accent2,
              border: const Border(bottom: BorderSide(color: AppColors.borderLight)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primaryLight, width: 2),
                  ),
                  child: const Icon(LucideIcons.user, color: AppColors.primary, size: 30),
                ),
                const SizedBox(height: 16),
                Text(
                  'Halo, Sobat Cantik!',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 4),
                Text(
                  'Siap tampil memukau hari ini?',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textLight),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildMenuItem(context, LucideIcons.home, 'Beranda', () {
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
                }),
                _buildMenuItem(context, LucideIcons.scanFace, 'Kamera Try-On', () {
                  Navigator.pop(context); // close drawer
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const TryOnScreen()));
                }),
                _buildMenuItem(context, LucideIcons.shoppingBag, 'Katalog Produk', () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const CatalogScreen()));
                }),
                _buildMenuItem(context, LucideIcons.bookOpen, 'Panduan Makeup', () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const GuideScreen()));
                }),
                _buildMenuItem(context, LucideIcons.sparkles, 'Analisis Rona Kulit', () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const AnalysisScreen()));
                }),
                const Divider(color: AppColors.borderLight, height: 32),
                _buildMenuItem(context, LucideIcons.heart, 'Favorit Saya', () {
                  Navigator.pop(context);
                  _showMockupMessage(context, 'Fitur Favorit sedang dikembangkan.');
                }),
                _buildMenuItem(context, LucideIcons.history, 'Riwayat Analisis', () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const AnalysisHistoryScreen()));
                }),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                const Icon(LucideIcons.settings, color: AppColors.textLight, size: 20),
                const SizedBox(width: 12),
                Text(
                  'Pengaturan',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.textLight),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          fontFamily: 'DM Serif Display',
          fontSize: 16,
        ),
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      horizontalTitleGap: 12,
    );
  }

  void _showMockupMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
