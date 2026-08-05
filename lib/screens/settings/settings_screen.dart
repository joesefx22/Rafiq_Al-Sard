import 'package:flutter/material.dart';
import '../../core/colors.dart';
import '../../core/typography.dart';
import '../../widgets/animated_button.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBg,
      appBar: AppBar(
        title: Text('الإعدادات', style: AppTypography.arabicTitle()),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildTile(
            icon: Icons.delete_forever_rounded,
            color: AppColors.singleMistakeFg,
            title: 'إعادة ضبط جميع الأخطاء',
            onTap: () => _showConfirmDialog(context, 'إعادة ضبط الأخطاء'),
          ),
          _buildTile(
            icon: Icons.delete_outline_rounded,
            color: Colors.orangeAccent,
            title: 'إعادة ضبط المتشابهات',
            onTap: () => _showConfirmDialog(context, 'إعادة ضبط المتشابهات'),
          ),
          const Divider(color: AppColors.glassBorder, height: 32),
          _buildTile(
            icon: Icons.share_rounded,
            color: AppColors.primaryAccent,
            title: 'تصدير قاعدة البيانات',
            onTap: () {
              // وظيفة التصدير
            },
          ),
          _buildTile(
            icon: Icons.info_outline_rounded,
            color: AppColors.mutedText,
            title: 'عن التطبيق',
            subtitle: 'Quran Tracker v1.0',
          ),
        ],
      ),
    );
  }

  Widget _buildTile({
    required IconData icon,
    required Color color,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.glassBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: AppTypography.arabicBody()),
        subtitle: subtitle != null ? Text(subtitle, style: AppTypography.caption()) : null,
        trailing: const Icon(Icons.arrow_forward_ios, color: AppColors.mutedText, size: 16),
        onTap: onTap,
      ),
    );
  }

  void _showConfirmDialog(BuildContext context, String action) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.secondaryBg,
        title: Text(action, style: AppTypography.arabicTitle()),
        content: Text('هل أنت متأكد من $action؟', style: AppTypography.arabicBody()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('إلغاء', style: AppTypography.arabicBody()),
          ),
          AnimatedButton(
            backgroundColor: AppColors.singleMistakeBg,
            onPressed: () {
              // تنفيذ الإعادة
              Navigator.pop(ctx);
            },
            child: Text('تأكيد', style: AppTypography.arabicBody(color: AppColors.singleMistakeFg)),
          ),
        ],
      ),
    );
  }
}