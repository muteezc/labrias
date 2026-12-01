import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/custom_app_bar.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'BUKU PANDUAN',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                letterSpacing: 3,
                color: AppColors.primaryLight,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Teknik\nRias Dasar',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(height: 1.1),
            ),
            const SizedBox(height: 32),
            _buildGuideCard(
              context,
              'Foundation',
              '1. Persiapan: Bersihkan wajah dan gunakan pelembab atau primer agar kulit siap.\n2. Titik Penempatan: Letakkan setitik foundation di dahi, hidung, pipi, dan dagu.\n3. Meratakan: Gunakan beauty blender yang sudah dibasahi (lembap) atau brush foundation. Tepuk-tepuk perlahan dari area tengah wajah lalu baurkan ke arah luar.\n4. Finishing: Pastikan merata hingga ke batas rambut dan area leher agar tidak terlihat belang.',
              'assets/images/foundation.png',
            ),
            const SizedBox(height: 16),
            _buildGuideCard(
              context,
              'Bedak',
              '1. Penguncian Dasar: Ambil bedak secukupnya menggunakan puff atau brush besar, lalu ketuk sedikit agar tidak terlalu tebal.\n2. Area T-Zone: Fokuskan tepukan pada area yang mudah berminyak seperti dahi, hidung, dan dagu.\n3. Teknik Menepuk: Tepuk secara perlahan (baking) dan jangan digeser agar foundation di bawahnya tidak luntur.\n4. Meratakan: Sapukan sisa bedak ke seluruh wajah untuk hasil akhir yang flawless dan tahan lama.',
              'assets/images/bedak.png',
            ),
            const SizedBox(height: 16),
            _buildGuideCard(
              context,
              'Blush On',
              '1. Temukan Titik: Tersenyumlah sedikit untuk menemukan puncak tulang pipi Anda (apple of the cheeks).\n2. Pengaplikasian: Sapukan kuas blush on secara tipis dari puncak tulang pipi.\n3. Arah Bauran: Baurkan warnanya ke arah atas menuju pelipis agar wajah terlihat lebih tirus, segar, dan terangkat.\n4. Penambahan: Tambahkan ketebalan sedikit demi sedikit agar rona merah terlihat natural dan tidak berlebihan.',
              'assets/images/blushon.png',
            ),
            const SizedBox(height: 16),
            _buildGuideCard(
              context,
              'Lipstik',
              '1. Perawatan Bibir: Oleskan lip balm terlebih dahulu agar bibir tetap lembap dan tidak pecah-pecah.\n2. Membingkai: Gunakan ujung aplikator atau lip liner untuk menggambar garis tepi bibir (bisa digambar sedikit di luar garis asli untuk efek bibir tebal).\n3. Pengisian: Pulas bagian tengah bibir secara merata hingga ke sudut luar.\n4. Trik Awet: Jepit selembar tisu di antara bibir Anda, lalu aplikasikan bedak tabur tipis di atasnya untuk efek matte super awet.',
              'assets/images/lipstik.png',
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildGuideCard(BuildContext context, String title, String description, String imagePath) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.accent1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.accent2,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Image.asset(imagePath, fit: BoxFit.contain),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textDark,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
