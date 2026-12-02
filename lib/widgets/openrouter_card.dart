import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../constants/text_styles.dart';
import '../i18n/translations.g.dart';
import '../providers/auth_provider.dart';
import '../services/api_client.dart';
import '../services/openrouter_service.dart';
import '../utils/error_utils.dart';
import '../utils/session_utils.dart';
import '../utils/snackbar_utils.dart';
import 'openrouter_model_picker.dart';

class OpenRouterCard extends StatefulWidget {
  const OpenRouterCard({super.key});

  @override
  State<OpenRouterCard> createState() => _OpenRouterCardState();
}

class _OpenRouterCardState extends State<OpenRouterCard> {
  Future<OpenRouterModels>? _models;
  bool _isWorking = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _isWorking = true);
    try {
      await action();
    } on ApiException catch (e) {
      if (mounted) {
        SessionUtils.handleApiException(
          context,
          e,
          (message) => SnackbarUtils.showError(context, message),
        );
      }
    } finally {
      if (mounted) setState(() => _isWorking = false);
    }
  }

  Future<void> _connect(AuthProvider authProvider) => _run(() async {
    await authProvider.connectOpenRouter();
    if (mounted && authProvider.currentUser!.openrouterConnected) {
      SnackbarUtils.showSuccess(
        context,
        Translations.of(context).ui.openRouterConnectedSuccessfully,
      );
    }
  });

  Future<void> _chooseModel(
    AuthProvider authProvider,
    OpenRouterModels catalog,
  ) async {
    final modelId = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => OpenRouterModelPicker(
          catalog: catalog,
          selected: authProvider.currentUser!.openrouterModel!,
        ),
      ),
    );
    if (modelId == null) return;
    await _run(() => authProvider.chooseOpenRouterModel(modelId));
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser!;
    final mutedStyle = AppTextStyles.getBodyStyle(context)
        .copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);

    return Card(
      color: Theme.of(context).colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (user.openrouterConnected) ...[
              Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      t.ui.openRouterConnected,
                      style: AppTextStyles.getBodyStyle(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(t.ui.openRouterModel, style: mutedStyle),
              const SizedBox(height: 8),
              FutureBuilder<OpenRouterModels>(
                future: _models ??= OpenRouterService().getModels(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Text(
                      userErrorMessage(context, snapshot.error!),
                      style: mutedStyle,
                    );
                  }
                  final catalog = snapshot.data;
                  if (catalog == null) {
                    return const LinearProgressIndicator();
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _CurrentModel(
                        modelId: user.openrouterModel!,
                        catalog: catalog,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _isWorking
                            ? null
                            : () => _chooseModel(authProvider, catalog),
                        icon: const Icon(Icons.tune),
                        label: Text(t.ui.changeOpenRouterModel),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _isWorking
                      ? null
                      : () => _run(authProvider.disconnectOpenRouter),
                  child: Text(t.ui.disconnectOpenRouter),
                ),
              ),
            ] else ...[
              Text(
                t.ui.openRouterExplanation,
                style: AppTextStyles.getBodyStyle(context),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _isWorking ? null : () => _connect(authProvider),
                  icon: const Icon(Icons.link),
                  label: Text(t.ui.connectOpenRouter),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CurrentModel extends StatelessWidget {
  final String modelId;
  final OpenRouterModels catalog;

  const _CurrentModel({required this.modelId, required this.catalog});

  @override
  Widget build(BuildContext context) {
    // OpenRouter retires models, so the chosen one can leave the catalog
    final model = catalog.models
        .where((model) => model.id == modelId)
        .firstOrNull;
    final mutedStyle = AppTextStyles.getBodyStyle(context)
        .copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          model?.name ?? modelId,
          style: AppTextStyles.getBodyLargeStyle(context),
        ),
        if (model != null)
          Text(
            '${model.provider} · ${openRouterReadingCost(context, model)}',
            style: mutedStyle,
          ),
      ],
    );
  }
}
