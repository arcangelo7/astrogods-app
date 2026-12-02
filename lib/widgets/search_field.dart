import 'package:material_ui/material_ui.dart';

import '../constants/text_styles.dart';
import '../i18n/translations.g.dart';

class SearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback onCleared;

  const SearchField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    required this.onCleared,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = Theme.of(context).colorScheme.onSurface
        .withValues(alpha: 0.6);
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: AppTextStyles.getBodyStyle(context),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: AppTextStyles.getCaptionStyle(context),
        prefixIcon: Icon(Icons.search, color: iconColor),
        suffixIcon: controller.text.isNotEmpty
            ? IconButton(
                onPressed: () {
                  controller.clear();
                  onCleared();
                },
                tooltip: Translations.of(context).ui.clearSearch,
                icon: Icon(Icons.clear, color: iconColor),
              )
            : null,
        filled: true,
        fillColor: Theme.of(context).colorScheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
    );
  }
}
