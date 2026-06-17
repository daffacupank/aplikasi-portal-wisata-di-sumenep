import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_theme.dart';
import '../../providers/kategori_provider.dart';
import '../../widgets/loading_widget.dart';

class ManageKategoriScreen extends StatefulWidget {
  const ManageKategoriScreen({super.key});
  @override
  State<ManageKategoriScreen> createState() => _ManageKategoriScreenState();
}

class _ManageKategoriScreenState extends State<ManageKategoriScreen> {
  @override
  void initState() {
    super.initState();
    Provider.of<KategoriProvider>(context, listen: false).loadKategori();
  }

  void _showForm({int? id, String? name}) {
    final ctrl = TextEditingController(text: name ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(id != null ? 'Edit Kategori' : 'Tambah Kategori'),
        content: TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'Nama kategori')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(onPressed: () async {
            if (ctrl.text.isEmpty) return;
            final p = Provider.of<KategoriProvider>(context, listen: false);
            id != null ? await p.updateKategori(id, ctrl.text) : await p.createKategori(ctrl.text);
            if (ctx.mounted) Navigator.pop(ctx);
          }, child: const Text('Simpan')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Kategori'), flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppTheme.primaryGradient))),
      floatingActionButton: FloatingActionButton(onPressed: () => _showForm(), backgroundColor: AppTheme.primaryColor, child: const Icon(Icons.add, color: Colors.white)),
      body: Consumer<KategoriProvider>(builder: (context, p, _) {
        if (p.isLoading) return const LoadingWidget();
        if (p.kategoriList.isEmpty) return const EmptyState(icon: Icons.category, title: 'Belum Ada', subtitle: 'Tambahkan kategori baru');
        return ListView.builder(padding: const EdgeInsets.all(16), itemCount: p.kategoriList.length, itemBuilder: (context, i) {
          final k = p.kategoriList[i];
          return Container(margin: const EdgeInsets.only(bottom: 8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: AppTheme.cardShadow),
            child: ListTile(
              leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppTheme.secondaryColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.category, color: AppTheme.secondaryColor)),
              title: Text(k.namaKategori, style: const TextStyle(fontWeight: FontWeight.w500)),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(icon: const Icon(Icons.edit, color: AppTheme.primaryColor), onPressed: () => _showForm(id: k.idKategori, name: k.namaKategori)),
                IconButton(icon: const Icon(Icons.delete, color: AppTheme.errorColor), onPressed: () { p.deleteKategori(k.idKategori); }),
              ]),
            ),
          );
        });
      }),
    );
  }
}
