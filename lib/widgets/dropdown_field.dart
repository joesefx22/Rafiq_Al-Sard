import 'package:flutter/material.dart';
import '../core/app_design.dart';
import '../core/typography.dart';

class DropdownField<T> extends StatelessWidget {
  final String hint;
  final List<T> items;
  final T? value;
  final String Function(T) itemAsString;
  final void Function(T?) onChanged;

  const DropdownField({
    super.key,
    required this.hint,
    required this.items,
    this.value,
    required this.itemAsString,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppDesign.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppDesign.glassBorder),
      ),
      child: DropdownButton<T>(
        value: value,
        isExpanded: true,
        underline: const SizedBox(),
        icon: Icon(Icons.keyboard_arrow_down_rounded, color: AppDesign.gold),
        dropdownColor: AppDesign.surface,
        hint: Text(hint, style: AppTypography.arabicBody(color: AppDesign.textSecondary)),
        items: items.map((item) => DropdownMenuItem<T>(
          value: item,
          child: Text(itemAsString(item), style: AppTypography.arabicBody(color: AppDesign.textPrimary)),
        )).toList(),
        onChanged: onChanged,
      ),
    );
  }
}