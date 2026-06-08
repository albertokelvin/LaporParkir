import 'package:flutter/material.dart';
import 'package:laporparkir/auth/screen/login_screen.dart'; // Sesuaikan path Anda

class AdminSidebar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;
  final bool isMobile;

  const AdminSidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (!isMobile) const SizedBox(height: 30),
        
        // Header Sidebar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Row(
            children: [
              if (!isMobile)
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.blueAccent, borderRadius: BorderRadius.circular(8)),
                  child: const Text('P', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                ),
              if (!isMobile) const SizedBox(width: 10),
              if (!isMobile)
                const Text('Lapor Parkir', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
            ],
          ),
        ),
        
        // Profil Admin
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage('https://ui-avatars.com/api/?name=Admin+Parkir&background=0D8ABC&color=fff'),
              ),
              SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Admin ParkirLapor', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  Text('Administrator', style: TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              )
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Menu Navigasi
        _buildSidebarItem(context, icon: Icons.dashboard_outlined, title: 'Dashboard', index: 0),
        _buildSidebarItem(context, icon: Icons.insert_drive_file_outlined, title: 'Data Laporan', index: 1),
        // --- MENU BARU ---
        _buildSidebarItem(context, icon: Icons.chat_bubble_outline, title: 'Semua Chat', index: 2),
        _buildSidebarItem(context, icon: Icons.people_outline, title: 'Data Pengguna', index: 3),
        
        const Spacer(),
        const Divider(),
        
        // Tombol Keluar
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.redAccent),
          title: const Text('Keluar', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          onTap: () {
            Navigator.pushAndRemoveUntil(
              context, 
              MaterialPageRoute(builder: (context) => const LoginScreen()),
              (route) => false,
            );
          },
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildSidebarItem(BuildContext context, {required IconData icon, required String title, required int index}) {
    bool isSelected = selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        tileColor: isSelected ? Colors.blue.shade50 : Colors.transparent,
        leading: Icon(icon, color: isSelected ? Colors.blueAccent : Colors.grey.shade600),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.blueAccent : Colors.grey.shade800,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        onTap: () {
          onItemSelected(index); 
          if (isMobile) {
            Navigator.pop(context); 
          }
        },
      ),
    );
  }
}