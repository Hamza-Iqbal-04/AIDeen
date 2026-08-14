import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class CharacterFieldEditor extends StatelessWidget {
  final String label;
  final String hintText;
  final String initialValue;
  final bool isMultiline;
  final int minLines;
  final int maxLines;
  final void Function(String) onChanged;

  const CharacterFieldEditor({
    super.key,
    required this.label,
    required this.hintText,
    required this.initialValue,
    required this.onChanged,
    this.isMultiline = false,
    this.minLines = 1,
    this.maxLines = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.titleSmall.copyWith(color: AppColors.textPrimary),
          ),
          const SizedBox(height: 6),
          TextFormField(
            initialValue: initialValue,
            onChanged: onChanged,
            minLines: isMultiline ? minLines : 1,
            maxLines: isMultiline ? maxLines : 1,
            keyboardType: isMultiline ? TextInputType.multiline : TextInputType.text,
            style: AppTypography.bodyMedium,
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
              filled: true,
              fillColor: AppColors.surfaceLight,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.border, width: 0.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.primary, width: 1.0),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}
