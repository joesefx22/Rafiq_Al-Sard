import 'package:flutter/material.dart';
import '../core/colors.dart';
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
        color: AppColors.glassBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.glassBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: DropdownButton<T>(
        value: value,
        isExpanded: true,
        underline: const SizedBox(),
        icon: const Icon(Icons.keyboard_arrow_down_rounded,
            color: AppColors.primaryAccent),
        dropdownColor: AppColors.secondaryBg,
        hint: Text(
          hint,
          style: AppTypography.arabicBody(color: AppColors.mutedText),
        ),
        items: items.map((item) {
          return DropdownMenuItem<T>(
            value: item,
            child: Text(
              itemAsString(item),
              style: AppTypography.arabicBody(color: AppColors.warmWhite),
            ),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }
}