import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/loading_widget.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});
  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  @override
  void initState() {
    super.initState();
    Provider.of<AuthProvider>(context, listen: false).loadAllUsers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Pengguna'), flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppTheme.primaryGradient))),
      body: Consumer<AuthProvider>(builder: (context, auth, _) {
        if (auth.users.isEmpty) return const LoadingWidget();
        return ListView.builder(padding: const EdgeInsets.all(16), itemCount: auth.users.length, itemBuilder: (context, i) {
          final u = auth.users[i];
          return Container(margin: const EdgeInsets.only(bottom: 8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: AppTheme.cardShadow),
            child: ListTile(
              leading: CircleAvatar(backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1), child: Text(u.nama[0].toUpperCase(), style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.w600))),
              title: Text(u.nama, style: const TextStyle(fontWeight: FontWeight.w500)),
              subtitle: Text('${u.email} • ${u.role}', style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              trailing: u.role != 'admin' ? IconButton(icon: const Icon(Icons.delete, color: AppTheme.errorColor), onPressed: () {
                showDialog(context: context, builder: (ctx) => AlertDialog(
                  title: const Text('Hapus Pengguna'), content: Text('Hapus "${u.nama}"?'),
                  actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
                    ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor), onPressed: () { auth.deleteUser(u.idUser); Navigator.pop(ctx); }, child: const Text('Hapus'))],
                ));
              }) : const Chip(label: Text('Admin', style: TextStyle(fontSize: 11)), backgroundColor: Color(0xFFE3F2FD)),
            ),
          );
        });
      }),
    );
  }
}
