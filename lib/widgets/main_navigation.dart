import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_colors.dart';
import '../screens/home_screen.dart';
import '../screens/try_on_screen.dart';
import '../screens/analysis_screen.dart';
import '../screens/guide_screen.dart';
import '../screens/profile_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  /// Kanal perintah untuk berpindah tab dari layar mana pun.
  /// Contoh: MainNavigation.selectedTab.value = 0; // ke Beranda
  static final ValueNotifier<int> selectedTab = ValueNotifier<int>(0);

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    MainNavigation.selectedTab.addListener(_onExternalTabChange);
  }

  @override
  void dispose() {
    MainNavigation.selectedTab.removeListener(_onExternalTabChange);
    super.dispose();
  }

  void _onExternalTabChange() {
    if (!mounted) return;
    setState(() {
      _selectedIndex = MainNavigation.selectedTab.value;
    });
  }

  final List<Widget> _screens = [
    const HomeScreen(),
    const TryOnScreen(),
    const AnalysisScreen(),
    const GuideScreen(),
    const ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    if ((index == 1 || index == 2)) {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        // User belum login
        _showLoginRequiredDialog(context);
        return; // Hentikan navigasi
      }
    }

    setState(() {
      _selectedIndex = index;
    });
    MainNavigation.selectedTab.value = index;
  }

  void _showLoginRequiredDialog(BuildContext context) {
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
        content: const Text('Silakan Login atau Daftar Akun terlebih dahulu untuk menggunakan fitur ini.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: AppColors.textLight)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.pop(context); // Tutup dialog
              setState(() {
                _selectedIndex = 4; // Arahkan ke tab Profil
              });
              MainNavigation.selectedTab.value = 4;
            },
            child: const Text('Ke Profil', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.accent1, width: 0.8),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          backgroundColor: AppColors.white,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.inactiveIcon,
          selectedLabelStyle: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w500,
            letterSpacing: 1.5,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w400,
            letterSpacing: 1.5,
          ),
          items: const [
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Icon(LucideIcons.home, size: 18),
              ),
              label: 'BERANDA',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Icon(LucideIcons.sparkles, size: 18),
              ),
              label: 'TRY-ON',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Icon(LucideIcons.scanFace, size: 18),
              ),
              label: 'ANALISIS',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Icon(LucideIcons.bookOpen, size: 18),
              ),
              label: 'PANDUAN',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Icon(LucideIcons.user, size: 18),
              ),
              label: 'PROFIL',
            ),
          ],
        ),
      ),
    );
  }
}
