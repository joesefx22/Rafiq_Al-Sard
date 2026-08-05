import 'package:flutter/material.dart';
import 'package:dropdown_search/dropdown_search.dart';
import '../core/colors.dart';
import '../core/typography.dart';

class SearchDropdown<T> extends StatelessWidget {
  final String hint;
  final List<T> items;
  final T? selectedItem;
  final String Function(T) itemAsString;
  final void Function(T?) onChanged;

  const SearchDropdown({
    super.key,
    required this.hint,
    required this.items,
    this.selectedItem,
    required this.itemAsString,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownSearch<T>(
      items: items,
      selectedItem: selectedItem,
      popupProps: PopupProps.menu(
        showSearchBox: true,
        searchFieldProps: TextFieldProps(
          decoration: InputDecoration(
            hintText: 'بحث...',
            hintStyle: AppTypography.caption(),
            fillColor: AppColors.tertiaryBg,
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        menuProps: MenuProps(
          backgroundColor: AppColors.secondaryBg,
        ),
      ),
      dropdownBuilder: (context, selectedItem) {
        if (selectedItem == null) {
          return Text(hint, style: AppTypography.arabicBody(color: AppColors.mutedText));
        }
        return Text(itemAsString(selectedItem),
            style: AppTypography.arabicBody(color: AppColors.warmWhite));
      },
      onChanged: onChanged,
      dropdownDecoratorProps: DropDownDecoratorProps(
        dropdownSearchDecoration: InputDecoration(
          hintText: hint,
          hintStyle: AppTypography.arabicBody(color: AppColors.mutedText),
          fillColor: AppColors.glassBg,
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