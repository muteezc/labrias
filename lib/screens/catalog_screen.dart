import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_colors.dart';
import '../widgets/custom_app_bar.dart';

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $urlString');
    }
  }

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
              'KATALOG PRODUK',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                letterSpacing: 3,
                color: AppColors.primaryLight,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Rekomendasi\nShopee',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(height: 1.1),
            ),
            const SizedBox(height: 32),
            _buildCategorySection(
              context,
              'Bedak',
              [
                {'name': 'Bedak 1', 'url': 'https://id.shp.ee/RHfTazDL', 'desc': 'Bedak tabur ringan dengan hasil akhir natural, sangat cocok untuk menyerap minyak berlebih.', 'image': 'assets/images/bedak1.png'},
                {'name': 'Bedak 2', 'url': 'https://id.shp.ee/1ugZacCd', 'desc': 'Two way cake dengan tingkat coverage (penutupan) tinggi yang awet digunakan seharian penuh.', 'image': 'assets/images/bedak2.png'},
                {'name': 'Bedak 3', 'url': 'https://id.shp.ee/56BdsTeg', 'desc': 'Bedak padat anti kilap, praktis dibawa dan cocok untuk aktivitas di luar ruangan.', 'image': 'assets/images/bedak3.png'},
                {'name': 'Bedak 4', 'url': 'https://id.shp.ee/PxrDAxTC', 'desc': 'Loose powder transparan (translucent) untuk mengunci riasan dengan sempurna tanpa mengubah warna.', 'image': 'assets/images/bedak4.png'},
              ],
            ),
            const SizedBox(height: 24),
            _buildCategorySection(
              context,
              'Foundation',
              [
                {'name': 'Foundation 1', 'url': 'https://id.shp.ee/ttTZsXFR', 'desc': 'Liquid foundation dengan dewy finish untuk tampilan kulit yang terlihat sehat, lembap, dan *glowing*.', 'image': 'assets/images/foundi1.png'},
                {'name': 'Foundation 2', 'url': 'https://id.shp.ee/8qqNwU8Q', 'desc': 'Foundation bertekstur matte yang tahan lama, ampuh menyamarkan noda hitam dan kemerahan di wajah.', 'image': 'assets/images/foundi2.png'},
              ],
            ),
            const SizedBox(height: 24),
            _buildCategorySection(
              context,
              'Lipstik',
              [
                {'name': 'Lipstik 1', 'url': 'https://id.shp.ee/znYX57Qf', 'desc': 'Lip cream matte dengan warna merah intens yang transfer-proof dan tidak mudah luntur meski dipakai makan.', 'image': 'assets/images/lips1.png'},
                {'name': 'Lipstik 2', 'url': 'https://id.shp.ee/YSKvFZj9', 'desc': 'Lip tint glossy yang diperkaya dengan vitamin E, menjaga kelembapan bibir agar tidak pecah-pecah.', 'image': 'assets/images/lips2.png'},
              ],
            ),
            const SizedBox(height: 24),
            _buildCategorySection(
              context,
              'Blush On',
              [
                {'name': 'Blush On 1', 'url': 'https://id.shp.ee/J7TbEG2y', 'desc': 'Blush on powder dengan nuansa warna peach yang memberikan rona pipi segar merona secara instan.', 'image': 'assets/images/blush1.png'},
                {'name': 'Blush On 2', 'url': 'https://id.shp.ee/DRTUyyjF', 'desc': 'Cream blush yang sangat mudah dibaurkan dengan jari, menghasilkan rona wajah alami (natural flush).', 'image': 'assets/images/blush2.png'},
                {'name': 'Blush On 3', 'url': 'https://id.shp.ee/VSNqA8Ng', 'desc': 'Blush on palet multifungsi yang menyediakan berbagai variasi warna pink untuk berbagai gaya riasan.', 'image': 'assets/images/blush3.png'},
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySection(BuildContext context, String title, List<Map<String, String>> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20),
        ),
        const SizedBox(height: 12),
        ...items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.accent1),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.containsKey('image') && item['image']!.isNotEmpty)
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            item['image']!,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                          ),
                        ),
                      )
                    else
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppColors.accent2,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.shopping_bag_outlined, color: AppColors.primary, size: 32),
                      ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['name']!,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontFamily: 'DM Serif Display',
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item['desc'] ?? '',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textDark,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _launchUrl(item['url']!),
                    icon: const Icon(Icons.shopping_cart, size: 18, color: AppColors.white),
                    label: const Text('Beli di Shopee', style: TextStyle(fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        )),
      ],
    );
  }
}
