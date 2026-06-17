import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_theme.dart';
import '../../providers/favorit_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/destinasi_card.dart';
import '../../widgets/loading_widget.dart';
import '../destinasi/destinasi_detail_screen.dart';

class FavoritScreen extends StatefulWidget {
  const FavoritScreen({super.key});

  @override
  State<FavoritScreen> createState() => _FavoritScreenState();
}

class _FavoritScreenState extends State<FavoritScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<FavoritProvider>(context, listen: false).loadFavorit();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Destinasi Favorit'),
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppTheme.primaryGradient)),
        automaticallyImplyLeading: false,
      ),
      body: !auth.isLoggedIn
          ? const EmptyState(
              icon: Icons.login,
              title: 'Login Diperlukan',
              subtitle: 'Silakan login untuk melihat destinasi favorit Anda',
            )
          : Consumer<FavoritProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) return const LoadingWidget();
                if (provider.favoritList.isEmpty) {
                  return const EmptyState(
                    icon: Icons.favorite_border,
                    title: 'Belum Ada Favorit',
                    subtitle: 'Tambahkan destinasi favorit Anda dari halaman detail',
                  );
                }
                return RefreshIndicator(
                  onRefresh: () => provider.loadFavorit(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.favoritList.length,
                    itemBuilder: (context, index) {
                      final dest = provider.favoritList[index];
                      return Dismissible(
                        key: Key(dest.idDestinasi.toString()),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: AppTheme.errorColor,
                            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                          ),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) => provider.removeFavoritByDestinasi(dest.idDestinasi),
                        child: DestinasiCard(
                          destinasi: dest,
                          isHorizontal: true,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => DestinasiDetailScreen(idDestinasi: dest.idDestinasi)),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
