import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Import semua screen yang dibutuhkan
import 'package:laporparkir/auth/screen/login_screen.dart';
import 'package:laporparkir/pengguna/screens/add_laporan_screen.dart';
import 'package:laporparkir/pengguna/screens/favorite_screen.dart';
import 'package:laporparkir/pengguna/screens/laporan_screen.dart';
import 'package:laporparkir/pengguna/screens/profile_screen.dart';
import 'package:laporparkir/pengguna/screens/dashboard_screen.dart'; 

// --- 1. VARIABEL GLOBAL UNTUK MENGONTROL TEMA ---
// Variabel ini dipanggil di profil_screen.dart saat toggle ditekan
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); 
  
  // Inisialisasi Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // --- 2. BUNGKUS MATERIAL APP DENGAN ValueListenableBuilder ---
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, ThemeMode currentMode, __) {
        return MaterialApp(
          title: 'Lapor Parkir',
          debugShowCheckedModeBanner: false,
          
          // --- 3. PENGATURAN TEMA TERANG (LIGHT MODE) ---
          theme: ThemeData.light().copyWith(
            primaryColor: Colors.blueAccent,
            scaffoldBackgroundColor: const Color(0xFFF8F9FA),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFFF8F9FA),
              iconTheme: IconThemeData(color: Colors.black87),
              titleTextStyle: TextStyle(color: Colors.black87, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            colorScheme: ColorScheme.fromSwatch().copyWith(
              primary: Colors.blueAccent,
              secondary: Colors.blueAccent,
            ),
          ),

          // --- 4. PENGATURAN TEMA GELAP (DARK MODE) ---
          darkTheme: ThemeData.dark().copyWith(
            primaryColor: Colors.blueAccent,
            scaffoldBackgroundColor: const Color(0xFF121212), // Background gelap
            cardColor: const Color(0xFF1E1E1E), // Card gelap
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF121212),
              iconTheme: IconThemeData(color: Colors.white),
              titleTextStyle: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            bottomAppBarTheme: const BottomAppBarThemeData(
              color: Color(0xFF1E1E1E), 
            ),
            colorScheme: ColorScheme.fromSwatch(brightness: Brightness.dark).copyWith(
              primary: Colors.blueAccent,
              secondary: Colors.blueAccent,
            ),
          ),
          
          // Tema saat ini akan menyesuaikan dengan nilai themeNotifier
          themeMode: currentMode, 
          
          // Halaman awal
          home: const LoginScreen(), 
        );
      },
    );
  }
}

// --- PEMBUNGKUS NAVIGASI UTAMA (SETELAH BERHASIL LOGIN) ---
class MainPenggunaScreen extends StatefulWidget {
  const MainPenggunaScreen({super.key});

  @override
  State<MainPenggunaScreen> createState() => _MainPenggunaScreenState();
}

class _MainPenggunaScreenState extends State<MainPenggunaScreen> {
  int _currentIndex = 0;

  // Daftar halaman untuk tiap tab di BottomNavBar (Index 0 sampai 3)
  final List<Widget> _pages = [
    DashboardScreen(), 
    const LaporanScreen(),
    const FavoritScreen(),
    const ProfilScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Hapus warna kaku (const Color(0xFFF8F9FA)) agar otomatis mengikuti tema
      backgroundColor: Theme.of(context).scaffoldBackgroundColor, 
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      // Tombol '+' di tengah untuk tambah laporan
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddLaporanScreen()),
          );
        },
        backgroundColor: Colors.blueAccent,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0, 
        // Background color BottomAppBar otomatis mengikuti darkTheme/theme di atas
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(icon: Icons.home, label: 'Beranda', index: 0),
              _buildNavItem(icon: Icons.description, label: 'Laporan', index: 1),
              const SizedBox(width: 48), // Ruang kosong untuk FAB di tengah
              _buildNavItem(icon: Icons.bookmark, label: 'Favorit', index: 2),
              _buildNavItem(icon: Icons.person, label: 'Profil', index: 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({required IconData icon, required String label, required int index}) {
    final isSelected = _currentIndex == index;
    // Deteksi mode gelap untuk warna icon/text non-aktif
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final unselectedColor = isDarkMode ? Colors.grey.shade500 : Colors.grey;

    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: isSelected ? Colors.blueAccent : unselectedColor),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isSelected ? Colors.blueAccent : unselectedColor,
            ),
          ),
        ],
      ),
    );
  }
}