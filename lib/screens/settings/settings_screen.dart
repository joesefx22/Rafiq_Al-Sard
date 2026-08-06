import 'package:flutter/material.dart';
import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../widgets/animated_button.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text('الإعدادات', style: AppTypography.arabicTitle(color: AppDesign.gold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDesign.space16),
        children: [
          _buildTile(
            icon: Icons.delete_forever_rounded,
            color: AppDesign.danger,
            title: 'إعادة ضبط جميع الأخطاء',
            onTap: () => _showConfirmDialog(context, 'إعادة ضبط الأخطاء'),
          ),
          _buildTile(
            icon: Icons.delete_outline_rounded,
            color: AppDesign.warning,
            title: 'إعادة ضبط المتشابهات',
            onTap: () => _showConfirmDialog(context, 'إعادة ضبط المتشابهات'),
          ),
          const Divider(color: AppDesign.glassBorder, height: 32),
          _buildTile(
            icon: Icons.share_rounded,
            color: AppDesign.gold,
            title: 'تصدير قاعدة البيانات',
            onTap: () {},
          ),
          _buildTile(
            icon: Icons.info_outline_rounded,
            color: AppDesign.textSecondary,
            title: 'عن التطبيق',
            subtitle: 'رفيق السرد v1.0',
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
      margin: const EdgeInsets.only(bottom: AppDesign.space12),
      decoration: BoxDecoration(
        color: AppDesign.surface.withOpacity(0.7),
        borderRadius: BorderRadius.circular(AppDesign.radius14),
        border: Border.all(color: AppDesign.glassBorder),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(AppDesign.radius10),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: AppTypography.arabicBody(color: AppDesign.textPrimary)),
        subtitle: subtitle != null ? Text(subtitle, style: AppTypography.caption(color: AppDesign.textSecondary)) : null,
        trailing: Icon(Icons.arrow_forward_ios, color: AppDesign.textSecondary, size: 16),
        onTap: onTap,
      ),
    );
  }

  void _showConfirmDialog(BuildContext context, String action) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppDesign.surface,
        title: Text(action, style: AppTypography.arabicTitle(color: AppDesign.gold)),
        content: Text('هل أنت متأكد من $action؟', style: AppTypography.arabicBody(color: AppDesign.textPrimary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('إلغاء', style: AppTypography.arabicBody(color: AppDesign.textSecondary)),
          ),
          AnimatedButton(
            backgroundColor: AppDesign.danger.withOpacity(0.2),
            onPressed: () => Navigator.pop(ctx),
            child: Text('تأكيد', style: AppTypography.arabicBody(color: AppDesign.danger)),
          ),
        ],
      ),
    );
  }
}