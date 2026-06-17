import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/destinasi_provider.dart';
import '../../providers/kategori_provider.dart';
import '../../providers/favorit_provider.dart';
import '../../widgets/destinasi_card.dart';
import '../../widgets/kategori_chip.dart';
import '../../widgets/loading_widget.dart';
import '../destinasi/destinasi_list_screen.dart';
import '../destinasi/destinasi_detail_screen.dart';
import '../favorit/favorit_screen.dart';
import '../profile/profile_screen.dart';
import '../admin/admin_dashboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final destProvider = Provider.of<DestinasiProvider>(context, listen: false);
    final katProvider = Provider.of<KategoriProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final favProvider = Provider.of<FavoritProvider>(context, listen: false);

    await Future.wait([
      destProvider.loadPopularDestinasi(),
      destProvider.loadLatestDestinasi(),
      katProvider.loadKategori(),
      if (authProvider.isLoggedIn) favProvider.loadFavorit(),
    ]);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final pages = [
      _buildHomePage(),
      const DestinasiListScreen(),
      const FavoritScreen(),
      const ProfileScreen(),
      if (auth.isAdmin) const AdminDashboardScreen(),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 20, offset: const Offset(0, -5))],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppTheme.primaryColor,
          unselectedItemColor: AppTheme.textLight,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          elevation: 0,
          items: [
            const BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Beranda'),
            const BottomNavigationBarItem(icon: Icon(Icons.explore_rounded), label: 'Jelajahi'),
            const BottomNavigationBarItem(icon: Icon(Icons.favorite_rounded), label: 'Favorit'),
            const BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profil'),
            if (auth.isAdmin) const BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Admin'),
          ],
        ),
      ),
    );
  }

  Widget _buildHomePage() {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              _buildSearchBar(),
              const SizedBox(height: 24),
              _buildKategoriSection(),
              const SizedBox(height: 24),
              _buildPopularSection(),
              const SizedBox(height: 24),
              _buildLatestSection(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          decoration: const BoxDecoration(
            gradient: AppTheme.headerGradient,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Halo, ${auth.user?.nama ?? 'Wisatawan'}! 👋',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Jelajahi destinasi wisata Sumenep',
                          style: TextStyle(fontSize: 14, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.notifications_outlined, color: Colors.white),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        onTap: () {
          setState(() => _currentIndex = 1);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            boxShadow: AppTheme.cardShadow,
          ),
          child: const Row(
            children: [
              Icon(Icons.search, color: AppTheme.textLight),
              SizedBox(width: 12),
              Text('Cari destinasi wisata...', style: TextStyle(color: AppTheme.textLight, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKategoriSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text('Kategori Wisata', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
        ),
        const SizedBox(height: 12),
        Consumer<KategoriProvider>(
          builder: (context, provider, _) {
            if (provider.kategoriList.isEmpty) {
              return const SizedBox(height: 40, child: Center(child: CircularProgressIndicator(strokeWidth: 2)));
            }
            return SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: provider.kategoriList.length,
                itemBuilder: (context, index) {
                  final kat = provider.kategoriList[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: KategoriChip(
                      label: kat.namaKategori,
                      icon: KategoriChip.getIconForKategori(kat.namaKategori),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DestinasiListScreen(initialKategori: kat.idKategori.toString()),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildPopularSection() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Destinasi Populer 🔥', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
              GestureDetector(
                onTap: () => setState(() => _currentIndex = 1),
                child: const Text('Lihat Semua', style: TextStyle(fontSize: 13, color: AppTheme.primaryColor, fontWeight: FontWeight.w500)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Consumer<DestinasiProvider>(
          builder: (context, provider, _) {
            if (provider.popularDestinasi.isEmpty) {
              return SizedBox(
                height: 220,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: 3,
                  itemBuilder: (_, __) => const ShimmerCard(),
                ),
              );
            }
            return SizedBox(
              height: 220,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: provider.popularDestinasi.length,
                itemBuilder: (context, index) {
                  final dest = provider.popularDestinasi[index];
                  return DestinasiCard(
                    destinasi: dest,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => DestinasiDetailScreen(idDestinasi: dest.idDestinasi)),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildLatestSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Destinasi Terbaru ✨', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          const SizedBox(height: 12),
          Consumer<DestinasiProvider>(
            builder: (context, provider, _) {
              if (provider.latestDestinasi.isEmpty) {
                return Column(
                  children: List.generate(3, (_) => const ShimmerCard(isHorizontal: true)),
                );
              }
              return Column(
                children: provider.latestDestinasi.map((dest) {
                  return DestinasiCard(
                    destinasi: dest,
                    isHorizontal: true,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => DestinasiDetailScreen(idDestinasi: dest.idDestinasi)),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
