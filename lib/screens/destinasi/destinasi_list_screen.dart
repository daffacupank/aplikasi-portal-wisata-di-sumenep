import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_theme.dart';
import '../../providers/destinasi_provider.dart';
import '../../providers/kategori_provider.dart';
import '../../widgets/destinasi_card.dart';
import '../../widgets/kategori_chip.dart';
import '../../widgets/loading_widget.dart';
import 'destinasi_detail_screen.dart';

class DestinasiListScreen extends StatefulWidget {
  final String? initialKategori;
  const DestinasiListScreen({super.key, this.initialKategori});

  @override
  State<DestinasiListScreen> createState() => _DestinasiListScreenState();
}

class _DestinasiListScreenState extends State<DestinasiListScreen> {
  final _searchController = TextEditingController();
  String? _selectedKategori;

  @override
  void initState() {
    super.initState();
    _selectedKategori = widget.initialKategori;
    _loadData();
  }

  Future<void> _loadData() async {
    await Provider.of<DestinasiProvider>(context, listen: false)
        .loadAllDestinasi(kategori: _selectedKategori, search: _searchController.text.isNotEmpty ? _searchController.text : null);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Jelajahi Destinasi'),
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppTheme.primaryGradient)),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // Search
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: TextField(
              controller: _searchController,
              onChanged: (_) => _loadData(),
              decoration: InputDecoration(
                hintText: 'Cari destinasi wisata...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _loadData();
                        },
                      )
                    : null,
              ),
            ),
          ),
          // Kategori filter
          Consumer<KategoriProvider>(
            builder: (context, provider, _) {
              return SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: KategoriChip(
                        label: 'Semua',
                        icon: Icons.apps,
                        isSelected: _selectedKategori == null,
                        onTap: () {
                          setState(() => _selectedKategori = null);
                          _loadData();
                        },
                      ),
                    ),
                    ...provider.kategoriList.map((kat) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: KategoriChip(
                          label: kat.namaKategori,
                          icon: KategoriChip.getIconForKategori(kat.namaKategori),
                          isSelected: _selectedKategori == kat.idKategori.toString(),
                          onTap: () {
                            setState(() => _selectedKategori = kat.idKategori.toString());
                            _loadData();
                          },
                        ),
                      );
                    }),
                  ],
                ),
              );
            },
          ),
          // List
          Expanded(
            child: Consumer<DestinasiProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) return const LoadingWidget();
                if (provider.allDestinasi.isEmpty) {
                  return const EmptyState(
                    icon: Icons.explore_off,
                    title: 'Tidak Ada Destinasi',
                    subtitle: 'Coba ubah filter atau kata kunci pencarian',
                  );
                }
                return RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.allDestinasi.length,
                    itemBuilder: (context, index) {
                      final dest = provider.allDestinasi[index];
                      return DestinasiCard(
                        destinasi: dest,
                        isHorizontal: true,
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
          ),
        ],
      ),
    );
  }
}
