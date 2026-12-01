import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_colors.dart';
import '../widgets/custom_app_bar.dart';
import 'try_on_screen.dart';
import 'product_detail_screen.dart';
import 'catalog_screen.dart';
import 'guide_screen.dart';
import 'analysis_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _HeroCard(),
            const SizedBox(height: 32),
            const _ProductSection(),
            const SizedBox(height: 24),
            const _QARow(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFCEDF0), AppColors.accent1],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              'assets/images/muka.jpeg',
              height: 220,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'PRESISI ESTETIKA',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(letterSpacing: 3),
          ),
          const SizedBox(height: 6),
          Text(
            'Tampilan Sempurna Setiap Hari',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(height: 1.2),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              ElevatedButton(
                onPressed: () {
                  final user = FirebaseAuth.instance.currentUser;
                  if (user == null) {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        title: const Row(
                          children: [
                            Icon(LucideIcons.lock, color: AppColors.primary),
                            SizedBox(width: 8),
                            Text('Fitur Terkunci'),
                          ],
                        ),
                        content: const Text('Silakan Login atau Daftar Akun terlebih dahulu untuk mengakses fitur Try-On.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Tutup', style: TextStyle(color: AppColors.textLight)),
                          ),
                        ],
                      ),
                    );
                    return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const TryOnScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                ),
                child: Text(
                  'MULAI TRY-ON',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.white,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}

class _ProductSection extends StatelessWidget {
  const _ProductSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Koleksi Terpilih',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              InkWell(
                onTap: () {
                  final user = FirebaseAuth.instance.currentUser;
                  if (user == null) {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        title: const Row(
                          children: [
                            Icon(LucideIcons.lock, color: AppColors.primary),
                            SizedBox(width: 8),
                            Text('Fitur Terkunci'),
                          ],
                        ),
                        content: const Text('Silakan Login atau Daftar Akun terlebih dahulu untuk mengakses Katalog Rekomendasi.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Tutup', style: TextStyle(color: AppColors.textLight)),
                          ),
                        ],
                      ),
                    );
                    return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const CatalogScreen()),
                  );
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryLight],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(LucideIcons.shoppingBag, color: Colors.white, size: 12),
                      const SizedBox(width: 6),
                      Text(
                        'Katalog Rekomendasi',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          letterSpacing: 0.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _ProductCard(
                category: 'FOUNDATION',
                title: 'Dasar Wajah',
                description: 'Alas bedak cair menawan yang menyamarkan noda dan meratakan warna kulit seketika. Rasakan sensasi ringan layaknya kulit kedua.',
                color: AppColors.shade3,
                imagePath: 'assets/images/foundation.png',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ProductDetailScreen(
                      category: 'FOUNDATION',
                      title: 'Dasar Wajah',
                      description: 'Alas bedak cair menawan yang menyamarkan noda dan meratakan warna kulit seketika. Rasakan sensasi ringan layaknya kulit kedua.',
                      imagePath: 'assets/images/foundation.png',
                      themeColor: AppColors.shade3,
                    )),
                  );
                },
              ),
              const SizedBox(width: 12),
              _ProductCard(
                category: 'BEDAK',
                title: 'Compact Powder',
                description: 'Butiran halus sempurna yang mengunci riasan seharian. Menahan kilap berlebih, memberikan hasil akhir matte yang flawless bak porselen.',
                color: AppColors.shade1,
                imagePath: 'assets/images/bedak.png',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ProductDetailScreen(
                      category: 'BEDAK',
                      title: 'Compact Powder',
                      description: 'Butiran halus sempurna yang mengunci riasan seharian. Menahan kilap berlebih, memberikan hasil akhir matte yang flawless bak porselen.',
                      imagePath: 'assets/images/bedak.png',
                      themeColor: AppColors.shade1,
                    )),
                  );
                },
              ),
              const SizedBox(width: 12),
              _ProductCard(
                category: 'LIPSTIK',
                title: 'Matte Intense',
                description: 'Pulasan bibir berpigmentasi tinggi dengan formula melembapkan. Hadirkan rona memukau yang berani dan tahan lama sepanjang hari.',
                color: AppColors.recColor1,
                imagePath: 'assets/images/lipstik.png',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ProductDetailScreen(
                      category: 'LIPSTIK',
                      title: 'Matte Intense',
                      description: 'Pulasan bibir berpigmentasi tinggi dengan formula melembapkan. Hadirkan rona memukau yang berani dan tahan lama sepanjang hari.',
                      imagePath: 'assets/images/lipstik.png',
                      themeColor: AppColors.recColor1,
                    )),
                  );
                },
              ),
              const SizedBox(width: 12),
              _ProductCard(
                category: 'BLUSH ON',
                title: 'Rosy Flush',
                description: 'Sentuhan rona merah muda yang menyatu lembut di pipi. Ciptakan dimensi wajah yang segar, ceria, dan merona alami setiap saat.',
                color: AppColors.recColor5,
                imagePath: 'assets/images/blushon.png',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ProductDetailScreen(
                      category: 'BLUSH ON',
                      title: 'Rosy Flush',
                      description: 'Sentuhan rona merah muda yang menyatu lembut di pipi. Ciptakan dimensi wajah yang segar, ceria, dan merona alami setiap saat.',
                      imagePath: 'assets/images/blushon.png',
                      themeColor: AppColors.recColor5,
                    )),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  final String category;
  final String title;
  final String description;
  final Color color;
  final String imagePath;
  final VoidCallback onTap;

  const _ProductCard({
    required this.category,
    required this.title,
    required this.description,
    required this.color,
    required this.imagePath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.accent1),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(19),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 120,
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.cardBgLight,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(19)),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(19)),
                  child: Hero(
                    tag: title,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0), // Padding agar gambar tidak mentok pinggir
                      child: Image.asset(
                        imagePath,
                        fit: BoxFit.contain, // Contain agar seluruh gambar terlihat
                        errorBuilder: (context, error, stackTrace) {
                          return Center(
                            child: Icon(LucideIcons.image, color: color, size: 30),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 9),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontFamily: 'DM Serif Display',
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QARow extends StatelessWidget {
  const _QARow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AnalysisScreen()),
                  );
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.accent2,
                    border: Border.all(color: AppColors.borderLight),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          'assets/images/scan.png',
                          height: 80,
                          width: double.infinity,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'ANALISIS',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 8),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Rona Kulit',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 15),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Deteksi undertone & musim warnamu',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.primaryLight),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const GuideScreen()),
                  );
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.accent2,
                    border: Border.all(color: const Color(0xFFDDD0EE)), // Prelude
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          'assets/images/panduan.png',
                          height: 80,
                          width: double.infinity,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'PANDUAN',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: const Color(0xFF8060A8), // Deluge
                          fontSize: 8,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Teknik Rias',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 15),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tutorial langkah demi langkah',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFFA090C0), // Lavender Purple
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
