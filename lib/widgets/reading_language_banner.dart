import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../config/router.dart' show AppRouter;
import '../i18n/translations.g.dart';
import '../providers/auth_provider.dart';

class ReadingLanguageBanner extends StatelessWidget {
  final String readingLanguage;
  final VoidCallback onRegenerate;
  final bool isRegenerating;

  const ReadingLanguageBanner({
    super.key,
    required this.readingLanguage,
    required this.onRegenerate,
    required this.isRegenerating,
  });

  String _getLanguageName(BuildContext context, String code) {
    final t = Translations.of(context);
    switch (code.toLowerCase()) {
      case 'it':
        return t.ui.languageItalian;
      case 'en':
        return t.ui.languageEnglish;
      default:
        return code.toUpperCase();
    }
  }

  Widget _buildSmallLoader(Color color) {
    return SizedBox(
      width: 16,
      height: 16,
      child: CircularProgressIndicator(strokeWidth: 2, color: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentLang = Localizations.localeOf(context).languageCode;
    if (readingLanguage == currentLang) {
      return const SizedBox.shrink();
    }

    final t = Translations.of(context);
    final authProvider = context.watch<AuthProvider>();
    final readingLangName = _getLanguageName(context, readingLanguage);
    final currentLangName = _getLanguageName(context, currentLang);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline
                  .withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.translate,
                    size: 18,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      t.ui.readingGeneratedIn(language: readingLangName),
                      style: TextStyle(
                        fontSize: 16,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (authProvider.canGenerateReadings)
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: isRegenerating ? null : onRegenerate,
                    child: isRegenerating
                        ? _buildSmallLoader(
                            Theme.of(context).colorScheme.primary,
                          )
                        : Text(
                            t.ui.regenerateInLanguage(
                              language: currentLangName,
                            ),
                          ),
                  ),
                )
              else ...[
                Text(
                  authProvider.isAuthenticated
                      ? t.ui.openRouterRequiredForRegeneration
                      : t.ui.signInRequiredForRegeneration,
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => context.push(
                      authProvider.isAuthenticated
                          ? AppRouter.openRouterSettings
                          : AppRouter.login,
                    ),
                    child: Text(
                      authProvider.isAuthenticated
                          ? t.ui.connectOpenRouter
                          : t.ui.signIn,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
