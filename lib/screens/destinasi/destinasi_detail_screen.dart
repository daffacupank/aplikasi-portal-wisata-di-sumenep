import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../constants/api_constants.dart';
import '../../constants/app_theme.dart';
import '../../providers/destinasi_provider.dart';
import '../../providers/favorit_provider.dart';
import '../../providers/ulasan_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/loading_widget.dart';

class DestinasiDetailScreen extends StatefulWidget {
  final int idDestinasi;
  const DestinasiDetailScreen({super.key, required this.idDestinasi});

  @override
  State<DestinasiDetailScreen> createState() => _DestinasiDetailScreenState();
}

class _DestinasiDetailScreenState extends State<DestinasiDetailScreen> {
  bool _isFavorit = false;
  int _currentImage = 0;
  final _komentarController = TextEditingController();
  double _ratingValue = 5;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final destProvider = Provider.of<DestinasiProvider>(context, listen: false);
    final favProvider = Provider.of<FavoritProvider>(context, listen: false);
    final ulasanProvider = Provider.of<UlasanProvider>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context, listen: false);

    await destProvider.loadDestinasiDetail(widget.idDestinasi);
    await ulasanProvider.loadUlasan(widget.idDestinasi);

    if (auth.isLoggedIn) {
      final result = await favProvider.checkFavorit(widget.idDestinasi);
      if (mounted) setState(() => _isFavorit = result['is_favorit'] ?? false);
    }
  }

  Future<void> _toggleFavorit() async {
    final favProvider = Provider.of<FavoritProvider>(context, listen: false);
    if (_isFavorit) {
      await favProvider.removeFavoritByDestinasi(widget.idDestinasi);
    } else {
      await favProvider.addFavorit(widget.idDestinasi);
    }
    setState(() => _isFavorit = !_isFavorit);
  }

  Future<void> _openMaps(double lat, double lng) async {
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _submitUlasan() async {
    if (_komentarController.text.isEmpty) return;
    final ulasanProvider = Provider.of<UlasanProvider>(context, listen: false);
    await ulasanProvider.createUlasan(widget.idDestinasi, _ratingValue.toInt(), _komentarController.text);
    _komentarController.clear();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ulasan berhasil ditambahkan'), backgroundColor: AppTheme.successColor),
      );
    }
  }

  @override
  void dispose() {
    _komentarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<DestinasiProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading || provider.selectedDestinasi == null) return const LoadingWidget();
          final dest = provider.selectedDestinasi!;

          // Combine main image + gallery
          List<String> images = [];
          if (dest.gambar != null) images.add(dest.gambar!);
          images.addAll(dest.galeri.map((g) => g.gambar));
          if (images.isEmpty) images.add('');

          return CustomScrollView(
            slivers: [
              // Image Gallery AppBar
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                backgroundColor: AppTheme.primaryColor,
                leading: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                ),
                actions: [
                  GestureDetector(
                    onTap: _toggleFavorit,
                    child: Container(
                      margin: const EdgeInsets.all(8),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _isFavorit ? Icons.favorite : Icons.favorite_border,
                        color: _isFavorit ? Colors.red : Colors.white,
                      ),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    children: [
                      PageView.builder(
                        itemCount: images.length,
                        onPageChanged: (i) => setState(() => _currentImage = i),
                        itemBuilder: (context, index) {
                          return CachedNetworkImage(
                            imageUrl: '${ApiConstants.uploadsUrl}/${images[index]}',
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorWidget: (_, __, ___) => Container(
                              color: AppTheme.primaryColor.withValues(alpha: 0.2),
                              child: const Icon(Icons.landscape, size: 60, color: AppTheme.primaryColor),
                            ),
                          );
                        },
                      ),
                      // Image indicators
                      if (images.length > 1)
                        Positioned(
                          bottom: 16,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: images.asMap().entries.map((entry) {
                              return Container(
                                width: _currentImage == entry.key ? 24 : 8,
                                height: 8,
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  color: _currentImage == entry.key ? Colors.white : Colors.white54,
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              // Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title + Rating
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              dest.namaDestinasi,
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppTheme.starColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.star, size: 18, color: AppTheme.starColor),
                                const SizedBox(width: 4),
                                Text(dest.rating.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Kategori badge
                      if (dest.namaKategori != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(dest.namaKategori!, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500)),
                        ),
                      const SizedBox(height: 16),
                      // Location
                      if (dest.alamat != null) _buildInfoRow(Icons.location_on, dest.alamat!),
                      if (dest.jamOperasional != null) _buildInfoRow(Icons.access_time, dest.jamOperasional!),
                      if (dest.hargaTiket != null) _buildInfoRow(Icons.confirmation_number, dest.hargaTiket!),
                      const SizedBox(height: 20),
                      // Deskripsi
                      const Text('Deskripsi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                      const SizedBox(height: 8),
                      Text(dest.deskripsi ?? '-', style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary, height: 1.6)),
                      const SizedBox(height: 20),
                      // Fasilitas
                      if (dest.fasilitas != null && dest.fasilitas!.isNotEmpty) ...[
                        const Text('Fasilitas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: dest.fasilitas!.split(',').map((f) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppTheme.secondaryColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppTheme.secondaryColor.withValues(alpha: 0.3)),
                              ),
                              child: Text(f.trim(), style: const TextStyle(fontSize: 12, color: AppTheme.secondaryColor, fontWeight: FontWeight.w500)),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                      ],
                      // Maps button
                      if (dest.latitude != null && dest.longitude != null)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _openMaps(dest.latitude!, dest.longitude!),
                            icon: const Icon(Icons.map),
                            label: const Text('Buka di Google Maps'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.secondaryColor,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),
                      // Ulasan section
                      _buildUlasanSection(),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppTheme.secondaryColor),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary))),
        ],
      ),
    );
  }

  Widget _buildUlasanSection() {
    final auth = Provider.of<AuthProvider>(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Ulasan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
        const SizedBox(height: 12),
        // Add review form
        if (auth.isLoggedIn)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Tulis Ulasan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                Center(
                  child: RatingBar.builder(
                    initialRating: _ratingValue,
                    minRating: 1,
                    direction: Axis.horizontal,
                    allowHalfRating: false,
                    itemCount: 5,
                    itemSize: 32,
                    itemPadding: const EdgeInsets.symmetric(horizontal: 2),
                    itemBuilder: (context, _) => const Icon(Icons.star, color: AppTheme.starColor),
                    onRatingUpdate: (rating) => _ratingValue = rating,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _komentarController,
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'Tulis komentar Anda...'),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submitUlasan,
                    child: const Text('Kirim Ulasan'),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        // Reviews list
        Consumer<UlasanProvider>(
          builder: (context, provider, _) {
            if (provider.ulasanList.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('Belum ada ulasan', style: TextStyle(color: AppTheme.textLight)),
                ),
              );
            }
            return Column(
              children: provider.ulasanList.map((ulasan) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    boxShadow: AppTheme.cardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                            child: Text(
                              (ulasan.nama ?? 'U')[0].toUpperCase(),
                              style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(ulasan.nama ?? 'User', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                                Row(
                                  children: List.generate(5, (i) => Icon(
                                    Icons.star,
                                    size: 14,
                                    color: i < ulasan.rating ? AppTheme.starColor : Colors.grey[300],
                                  )),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (ulasan.komentar != null && ulasan.komentar!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(ulasan.komentar!, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                      ],
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}
