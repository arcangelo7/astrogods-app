import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../constants/text_styles.dart';
import '../i18n/translations.g.dart';
import '../providers/auth_provider.dart';
import '../utils/date_utils.dart' as app_date_utils;

class PaidAccessNotice extends StatelessWidget {
  const PaidAccessNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final paidAccessUntil = context.watch<AuthProvider>().paidAccessUntil;
    if (paidAccessUntil == null) return const SizedBox.shrink();

    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      color: colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                Translations.of(context).ui.paidAccessNotice(
                  date: app_date_utils.DateUtils.formatDate(
                    context,
                    paidAccessUntil.toLocal(),
                  ),
                ),
                style: AppTextStyles.getBodyStyle(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
