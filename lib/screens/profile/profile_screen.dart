import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../constants/api_constants.dart';
import '../../constants/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../auth/login_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuthProvider>(context, listen: false).loadProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Saya'),
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppTheme.primaryGradient)),
        automaticallyImplyLeading: false,
      ),
      body: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          if (auth.user == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.person_off, size: 80, color: AppTheme.textLight),
                  const SizedBox(height: 16),
                  const Text('Anda belum login', style: TextStyle(fontSize: 16, color: AppTheme.textSecondary)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                    child: const Text('Login Sekarang'),
                  ),
                ],
              ),
            );
          }

          final user = auth.user!;
          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 24),
                // Avatar
                Center(
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 55,
                        backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                        backgroundImage: user.fotoProfil != null
                            ? CachedNetworkImageProvider('${ApiConstants.uploadsUrl}/${user.fotoProfil}')
                            : null,
                        child: user.fotoProfil == null
                            ? Text(user.nama[0].toUpperCase(), style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w700, color: AppTheme.primaryColor))
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () => _pickImage(auth),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(user.nama, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                const SizedBox(height: 4),
                Text(user.email, style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
                if (user.isAdmin)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('Admin', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500)),
                  ),
                const SizedBox(height: 30),
                // Menu
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      _buildMenuItem(Icons.edit, 'Edit Profil', () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen()));
                      }),
                      _buildMenuItem(Icons.lock_outline, 'Ganti Password', () => _showChangePasswordDialog(auth)),
                      _buildMenuItem(Icons.info_outline, 'Tentang Aplikasi', () => _showAboutDialog()),
                      const SizedBox(height: 8),
                      _buildMenuItem(Icons.logout, 'Keluar', () async {
                        await auth.logout();
                        if (!context.mounted) return;
                        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
                      }, isDestructive: true),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap, {bool isDestructive = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.cardShadow,
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: (isDestructive ? AppTheme.errorColor : AppTheme.primaryColor).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: isDestructive ? AppTheme.errorColor : AppTheme.primaryColor, size: 22),
        ),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.w500, color: isDestructive ? AppTheme.errorColor : AppTheme.textPrimary)),
        trailing: Icon(Icons.chevron_right, color: isDestructive ? AppTheme.errorColor : AppTheme.textLight),
        onTap: onTap,
      ),
    );
  }

  Future<void> _pickImage(AuthProvider auth) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, maxWidth: 800);
    if (picked != null) {
      await auth.updateProfile(auth.user!.nama, foto: File(picked.path));
    }
  }

  void _showChangePasswordDialog(AuthProvider auth) {
    final oldPwdCtrl = TextEditingController();
    final newPwdCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ganti Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: oldPwdCtrl, obscureText: true, decoration: const InputDecoration(hintText: 'Password Lama')),
            const SizedBox(height: 12),
            TextField(controller: newPwdCtrl, obscureText: true, decoration: const InputDecoration(hintText: 'Password Baru')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final success = await auth.changePassword(oldPwdCtrl.text, newPwdCtrl.text);
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(success ? 'Password berhasil diubah' : auth.error ?? 'Gagal'),
                backgroundColor: success ? AppTheme.successColor : AppTheme.errorColor,
              ));
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tentang Aplikasi'),
        content: const Text(
          'Portal Destinasi Wisata Kabupaten Sumenep\nVersi 1.0.0\n\n'
          'Aplikasi ini bertujuan untuk memperkenalkan dan mempermudah masyarakat maupun wisatawan dalam mencari informasi mengenai berbagai destinasi wisata yang ada di Kabupaten Sumenep, Madura.',
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup'))],
      ),
    );
  }
}
