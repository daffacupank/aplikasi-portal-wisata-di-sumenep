import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_theme.dart';
import '../../providers/ulasan_provider.dart';
import '../../widgets/loading_widget.dart';

class ManageUlasanScreen extends StatefulWidget {
  const ManageUlasanScreen({super.key});
  @override
  State<ManageUlasanScreen> createState() => _ManageUlasanScreenState();
}

class _ManageUlasanScreenState extends State<ManageUlasanScreen> {
  @override
  void initState() {
    super.initState();
    Provider.of<UlasanProvider>(context, listen: false).loadAllUlasan();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Ulasan'), flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppTheme.primaryGradient))),
      body: Consumer<UlasanProvider>(builder: (context, p, _) {
        if (p.isLoading) return const LoadingWidget();
        if (p.allUlasan.isEmpty) return const EmptyState(icon: Icons.rate_review, title: 'Belum Ada Ulasan', subtitle: '');
        return ListView.builder(padding: const EdgeInsets.all(16), itemCount: p.allUlasan.length, itemBuilder: (context, i) {
          final u = p.allUlasan[i];
          return Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: AppTheme.cardShadow),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                CircleAvatar(radius: 18, backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1), child: Text((u.nama ?? 'U')[0].toUpperCase(), style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.w600))),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(u.nama ?? 'User', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  Text(u.namaDestinasi ?? '-', style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                ])),
                Row(children: List.generate(5, (j) => Icon(Icons.star, size: 14, color: j < u.rating ? AppTheme.starColor : Colors.grey[300]))),
                const SizedBox(width: 8),
                IconButton(icon: const Icon(Icons.delete, color: AppTheme.errorColor, size: 20), onPressed: () => p.deleteUlasanAdmin(u.idUlasan)),
              ]),
              if (u.komentar != null && u.komentar!.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(u.komentar!, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary))),
            ]),
          );
        });
      }),
    );
  }
}
