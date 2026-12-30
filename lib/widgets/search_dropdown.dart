import 'package:flutter/material.dart';
import 'package:dropdown_search/dropdown_search.dart';
import '../core/app_design.dart';
import '../core/typography.dart';
import '../utils/quran_helpers.dart';

class SearchDropdown<T> extends StatelessWidget {
  final String hint;
  final List<T> items;
  final T? selectedItem;
  final String Function(T) itemAsString;
  final void Function(T?) onChanged;
  final bool Function(T, T)? compareFn;

  const SearchDropdown({
    super.key,
    required this.hint,
    required this.items,
    this.selectedItem,
    required this.itemAsString,
    required this.onChanged,
    this.compareFn,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownSearch<T>(
      selectedItem: selectedItem,
      compareFn: compareFn,
      popupProps: PopupProps.menu(
        showSearchBox: true,
        // التوقيع الصحيح: 4 معاملات (BuildContext, T, bool, bool)
        itemBuilder: (context, item, isSelected, isDisabled) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppDesign.glassBorder),
              ),
            ),
            child: Text(
              itemAsString(item),
              style: AppTypography.arabicBody(
                color: isSelected ? AppDesign.gold : AppDesign.textPrimary,
              ),
              textAlign: TextAlign.right,
            ),
          );
        },
        searchFieldProps: TextFieldProps(
          style: AppTypography.arabicBody(color: AppDesign.textPrimary),
          decoration: InputDecoration(
            hintText: 'بحث...',
            hintStyle: AppTypography.caption(color: AppDesign.textSecondary),
            fillColor: AppDesign.surfaceLight,
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        menuProps: MenuProps(
          backgroundColor: AppDesign.surface,
        ),
      ),
      dropdownBuilder: (context, selectedItem) {
        if (selectedItem == null) {
          return Text(hint, style: AppTypography.arabicBody(color: AppDesign.textSecondary));
        }
        return Text(
          itemAsString(selectedItem),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.arabicBody(color: AppDesign.textPrimary),
        );
      },
      onChanged: onChanged,
      // دالة البحث المخصصة
      items: (filter, loadProps) {
        if (filter.trim().isEmpty) return items;
        final normalizedFilter = QuranHelpers.normalizeArabicForSearch(filter);
        return items
            .where(
              (item) => QuranHelpers.normalizeArabicForSearch(itemAsString(item))
                  .contains(normalizedFilter),
            )
            .toList();
      },
      decoratorProps: DropDownDecoratorProps(
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppTypography.arabicBody(color: AppDesign.textSecondary),
          fillColor: AppDesign.surface.withValues(alpha: 0.5),
          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}