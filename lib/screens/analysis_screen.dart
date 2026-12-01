import 'dart:io';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/main_navigation.dart';

class AnalysisScreen extends StatelessWidget {
  final String? imagePath;
  final String? undertone;
  final int? accuracy;
  final Color? shadeColor;
  final String? shadeName;

  const AnalysisScreen({
    super.key,
    this.imagePath,
    this.undertone,
    this.accuracy,
    this.shadeColor,
    this.shadeName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'KECERDASAN VISUAL',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  letterSpacing: 3,
                  color: AppColors.primaryLight,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Analisis\nRona Kulit',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(height: 1.1),
              ),
              if (imagePath != null) ...[
                const SizedBox(height: 20),
                _ActionButtons(),
              ],
              const SizedBox(height: 24),
              _AnalysisViewport(imagePath: imagePath, accuracy: accuracy),
              const SizedBox(height: 24),
              _ResultCard(undertone: undertone, shadeName: shadeName),
              const SizedBox(height: 24),
              _ColorRecommendations(undertone: undertone),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnalysisViewport extends StatelessWidget {
  final String? imagePath;
  final int? accuracy;

  const _AnalysisViewport({
    this.imagePath,
    this.accuracy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 280,
      decoration: BoxDecoration(
        color: const Color(0xFFF5EBF0), // Prim
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.accent1),
      ),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Captured Image
          if (imagePath != null)
            Image.file(
              File(imagePath!),
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            )
          else
            Center(
              child: Icon(
                Icons.face,
                size: 100,
                color: AppColors.accent1.withValues(alpha: 0.5),
              ),
            ),
          
          // Overlays
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.transparent,
                  Colors.white.withValues(alpha: 0.9),
                ],
              ),
            ),
          ),
          // Corners
          Positioned(top: 16, left: 16, child: _buildCorner(true, true)),
          Positioned(top: 16, right: 16, child: _buildCorner(true, false)),
          Positioned(bottom: 60, left: 16, child: _buildCorner(false, true)),
          Positioned(bottom: 60, right: 16, child: _buildCorner(false, false)),
          // Bottom Status Bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.accent1, width: 1),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'CAHAYA OPTIMAL TERDETEKSI',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.primaryLight,
                      fontSize: 8,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${accuracy ?? 0}%',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.primary,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildCorner(bool isTop, bool isLeft) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        border: Border(
          top: isTop ? const BorderSide(color: AppColors.primary, width: 1.5) : BorderSide.none,
          bottom: !isTop ? const BorderSide(color: AppColors.primary, width: 1.5) : BorderSide.none,
          left: isLeft ? const BorderSide(color: AppColors.primary, width: 1.5) : BorderSide.none,
          right: !isLeft ? const BorderSide(color: AppColors.primary, width: 1.5) : BorderSide.none,
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final String? undertone;
  final String? shadeName;

  const _ResultCard({
    this.undertone,
    this.shadeName,
  });

  @override
  Widget build(BuildContext context) {
    String description;
    String brightness;
    String season;
    String safeUndertone = undertone ?? 'BELUM DIANALISIS';

    if (safeUndertone.contains('COOL')) {
      description = 'Kulit dengan rona dasar kebiruan atau merah muda. Warna perak dan perhiasan dingin akan sangat menonjol pada Anda.';
      brightness = 'Fair — Light';
      season = 'Winter';
    } else if (safeUndertone.contains('DEEP')) {
      description = 'Kulit dengan rona dasar emas pekat atau zaitun. Warna emas dan perhiasan hangat akan memancarkan pesona eksotis Anda.';
      brightness = 'Tan — Deep';
      season = 'Autumn';
    } else if (safeUndertone.contains('WARM')) {
      description = 'Kulit dengan rona dasar seimbang antara hangat dan dingin. Anda cocok menggunakan hampir semua jenis perhiasan.';
      brightness = 'Medium — Tan';
      season = 'Spring / Summer';
    } else {
      description = 'Silakan lakukan Try-On dan simpan tampilan untuk melihat hasil analisis rona kulit Anda.';
      brightness = '-';
      season = '-';
    }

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'HASIL ANALISIS',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.primaryLight,
                  fontSize: 9,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.accent2,
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Text(
                  shadeName != null ? 'SHADE $shadeName' : 'BELUM ADA',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.primaryLight,
                    fontSize: 8,
                  ),
                ),
              )
            ],
          ),
          const SizedBox(height: 12),
          Text(
            safeUndertone,
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textDark,
              height: 1.5,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _buildSubCard(context, 'KECERAHAN', brightness)),
              const SizedBox(width: 12),
              Expanded(child: _buildSubCard(context, 'MUSIM WARNA', season)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSubCard(BuildContext context, String title, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFCEDF0),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.accent1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.textLight,
              fontSize: 8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              // Pindah ke tab Beranda lalu tutup semua layar yang ditumpuk.
              MainNavigation.selectedTab.value = 0;
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            icon: const Icon(Icons.home_rounded, size: 16, color: AppColors.primary),
            label: Text(
              'BERANDA',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.primary,
                fontSize: 11,
                letterSpacing: 2,
              ),
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.refresh_rounded, size: 16, color: AppColors.white),
            label: Text(
              'COBA LAGI',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.white,
                fontSize: 11,
                letterSpacing: 2,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
          ),
        ),
      ],
    );
  }
}

class _ColorRecommendations extends StatelessWidget {
  final String? undertone;
  const _ColorRecommendations({this.undertone});

  @override
  Widget build(BuildContext context) {
    String safeUndertone = undertone ?? 'BELUM DIANALISIS';
    List<Map<String, dynamic>> colors = [];
    
    if (safeUndertone.contains('COOL')) {
      colors = [
        {'color': const Color(0xFFC51162), 'name': 'Magenta'},
        {'color': const Color(0xFF880E4F), 'name': 'Plum'},
        {'color': const Color(0xFFF06292), 'name': 'Soft Pink'},
        {'color': const Color(0xFF8E24AA), 'name': 'Purple'},
        {'color': const Color(0xFFE91E63), 'name': 'Rose'},
      ];
    } else if (safeUndertone.contains('DEEP')) {
      colors = [
        {'color': const Color(0xFFD84315), 'name': 'Brick'},
        {'color': const Color(0xFFBF360C), 'name': 'Crimson'},
        {'color': const Color(0xFFE65100), 'name': 'Burnt'},
        {'color': const Color(0xFFF4511E), 'name': 'Rust'},
        {'color': const Color(0xFF3E2723), 'name': 'Mocha'},
      ];
    } else if (safeUndertone.contains('WARM')) {
      colors = [
        {'color': const Color(0xFFFF5252), 'name': 'Coral'},
        {'color': const Color(0xFFFF7043), 'name': 'Peach'},
        {'color': const Color(0xFFFFAB91), 'name': 'Salmon'},
        {'color': const Color(0xFF8D6E63), 'name': 'Nude'},
        {'color': const Color(0xFFD4A87C), 'name': 'Gold'},
      ];
    } else {
      colors = [
        {'color': AppColors.recColor1, 'name': 'Berry'},
        {'color': AppColors.recColor2, 'name': 'Royal'},
        {'color': AppColors.recColor3, 'name': 'Emerald'},
        {'color': AppColors.recColor4, 'name': 'Pearl', 'border': true},
        {'color': AppColors.recColor5, 'name': 'Fuchsia'},
      ];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'REKOMENDASI WARNA MAUPUN AKSESORIS',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.textLight,
            fontSize: 9,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: colors.map((c) => _buildColorCircle(
            context, 
            c['color'], 
            c['name'], 
            hasBorder: c['border'] ?? false
          )).toList(),
        )
      ],
    );
  }

  Widget _buildColorCircle(BuildContext context, Color color, String name, {bool hasBorder = false}) {
    return Column(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
            border: hasBorder ? Border.all(color: AppColors.accent1) : null,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          name,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.textLight,
            fontSize: 8,
            letterSpacing: 1,
            textBaseline: TextBaseline.alphabetic,
          ),
        ),
      ],
    );
  }
}
