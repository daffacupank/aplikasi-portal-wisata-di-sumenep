import 'package:flutter/material.dart';
import '../constants/app_theme.dart';

class KategoriChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const KategoriChip({
    super.key,
    required this.label,
    required this.icon,
    this.isSelected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected ? AppTheme.primaryGradient : null,
          color: isSelected ? null : Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
          border: isSelected ? null : Border.all(color: const Color(0xFFE5E7EB)),
          boxShadow: isSelected ? AppTheme.softShadow : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: isSelected ? Colors.white : AppTheme.textSecondary),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.white : AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static IconData getIconForKategori(String kategori) {
    switch (kategori.toLowerCase()) {
      case 'pantai': return Icons.beach_access;
      case 'pulau': return Icons.sailing;
      case 'sejarah': return Icons.account_balance;
      case 'religi': return Icons.mosque;
      case 'budaya': return Icons.theater_comedy;
      case 'alam': return Icons.forest;
      default: return Icons.place;
    }
  }
}
