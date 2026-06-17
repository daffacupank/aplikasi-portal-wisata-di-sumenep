import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_theme.dart';
import '../../providers/destinasi_provider.dart';
import 'manage_destinasi_screen.dart';
import 'manage_kategori_screen.dart';
import 'manage_users_screen.dart';
import 'manage_ulasan_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    Provider.of<DestinasiProvider>(context, listen: false).loadStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Admin'),
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppTheme.headerGradient)),
        automaticallyImplyLeading: false,
      ),
      body: Consumer<DestinasiProvider>(
        builder: (context, provider, _) {
          final stats = provider.stats;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Statistik', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                const SizedBox(height: 16),
                // Stats grid
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.5,
                  children: [
                    _buildStatCard('Destinasi', '${stats['total_destinasi'] ?? 0}', Icons.place, const Color(0xFF1E88E5)),
                    _buildStatCard('Pengguna', '${stats['total_user'] ?? 0}', Icons.people, const Color(0xFF26A69A)),
                    _buildStatCard('Ulasan', '${stats['total_ulasan'] ?? 0}', Icons.rate_review, const Color(0xFFF59E0B)),
                    _buildStatCard('Kategori', '${stats['total_kategori'] ?? 0}', Icons.category, const Color(0xFFEF4444)),
                  ],
                ),
                const SizedBox(height: 30),
                const Text('Kelola Data', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                const SizedBox(height: 16),
                _buildMenuCard(Icons.place, 'Kelola Destinasi', 'Tambah, edit, hapus destinasi wisata', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageDestinasiScreen()));
                }),
                _buildMenuCard(Icons.category, 'Kelola Kategori', 'Atur kategori destinasi wisata', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageKategoriScreen()));
                }),
                _buildMenuCard(Icons.people, 'Kelola Pengguna', 'Lihat dan kelola data pengguna', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageUsersScreen()));
                }),
                _buildMenuCard(Icons.rate_review, 'Kelola Ulasan', 'Moderasi ulasan pengguna', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageUlasanScreen()));
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 22),
          ),
          const Spacer(),
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: color)),
          Text(title, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildMenuCard(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.cardShadow,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
        trailing: const Icon(Icons.chevron_right, color: AppTheme.textLight),
        onTap: onTap,
      ),
    );
  }
}
