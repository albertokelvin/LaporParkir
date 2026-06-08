import 'package:flutter/material.dart';
import '../components/admin_sidebar.dart';
import 'admin_dashboard_screen.dart';
import 'data_laporan_screen.dart';
import 'admin_chat_list_screen.dart'; // IMPORT BARU
import 'admin_pengguna_screen.dart'; // IMPORT BARU

class AdminLayout extends StatefulWidget {
  const AdminLayout({super.key});

  @override
  State<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends State<AdminLayout> {
  int _selectedIndex = 0;

  // Daftar halaman konten yang akan dirender di sisi kanan
  final List<Widget> _pages = [
    const AdminDashboardScreen(),
    const DataLaporanScreen(),
    const AdminChatListScreen(), // INDEX 2
    const AdminPenggunaScreen(), // INDEX 3
  ];

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width >= 850;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: isDesktop
          ? null
          : AppBar(
              backgroundColor: Colors.white,
              elevation: 1,
              iconTheme: const IconThemeData(color: Colors.black87),
              title: const Text('Lapor Parkir', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
            ),
      drawer: isDesktop
          ? null
          : Drawer(
              backgroundColor: Colors.white,
              child: AdminSidebar(
                selectedIndex: _selectedIndex,
                isMobile: true,
                onItemSelected: (index) {
                  setState(() => _selectedIndex = index);
                },
              ),
            ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isDesktop)
            Container(
              width: 250,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(right: BorderSide(color: Colors.grey.shade300)),
              ),
              child: AdminSidebar(
                selectedIndex: _selectedIndex,
                isMobile: false,
                onItemSelected: (index) {
                  setState(() => _selectedIndex = index);
                },
              ),
            ),
          
          Expanded(
            child: _pages[_selectedIndex],
          ),
        ],
      ),
    );
  }
}