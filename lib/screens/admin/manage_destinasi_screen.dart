import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_theme.dart';
import '../../providers/destinasi_provider.dart';
import '../../widgets/loading_widget.dart';
import 'form_destinasi_screen.dart';

class ManageDestinasiScreen extends StatefulWidget {
  const ManageDestinasiScreen({super.key});

  @override
  State<ManageDestinasiScreen> createState() => _ManageDestinasiScreenState();
}

class _ManageDestinasiScreenState extends State<ManageDestinasiScreen> {
  @override
  void initState() {
    super.initState();
    Provider.of<DestinasiProvider>(context, listen: false).loadAllDestinasi();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Destinasi'),
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppTheme.primaryGradient)),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const FormDestinasiScreen()));
          if (mounted) Provider.of<DestinasiProvider>(context, listen: false).loadAllDestinasi();
        },
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Consumer<DestinasiProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) return const LoadingWidget();
          if (provider.allDestinasi.isEmpty) {
            return const EmptyState(icon: Icons.place, title: 'Belum Ada Destinasi', subtitle: 'Tambahkan destinasi baru');
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.allDestinasi.length,
            itemBuilder: (context, index) {
              final dest = provider.allDestinasi[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  boxShadow: AppTheme.cardShadow,
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.landscape, color: AppTheme.primaryColor),
                  ),
                  title: Text(dest.namaDestinasi, style: const TextStyle(fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(dest.namaKategori ?? '-', style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: AppTheme.primaryColor),
                        onPressed: () async {
                          await Navigator.push(context, MaterialPageRoute(
                            builder: (_) => FormDestinasiScreen(destinasi: dest),
                          ));
                          if (mounted) Provider.of<DestinasiProvider>(context, listen: false).loadAllDestinasi();
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: AppTheme.errorColor),
                        onPressed: () => _confirmDelete(provider, dest.idDestinasi, dest.namaDestinasi),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _confirmDelete(DestinasiProvider provider, int id, String nama) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Destinasi'),
        content: Text('Yakin ingin menghapus "$nama"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
            onPressed: () {
              provider.deleteDestinasi(id);
              Navigator.pop(ctx);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
