import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/text_styles.dart';
import '../i18n/translations.g.dart';
import '../services/openrouter_service.dart';
import 'search_field.dart';

enum _ModelOrder { newest, cheapest, priciest, name }

String _usd(BuildContext context, double amount, {bool keepCents = true}) =>
    (NumberFormat.currency(
      locale: Localizations.localeOf(context).languageCode,
      symbol: r'$',
      decimalDigits: 2,
    )..minimumFractionDigits = keepCents ? 2 : 0).format(amount);

String openRouterReadingCost(BuildContext context, OpenRouterModel model) {
  final t = Translations.of(context);
  if (model.readingCost == 0) return t.ui.openRouterFreeModel;
  if (model.readingCost < 0.01) {
    return t.ui.openRouterReadingCostBelow(cost: _usd(context, 0.01));
  }
  return t.ui.openRouterReadingCost(cost: _usd(context, model.readingCost));
}

/// Returns the id of the model the reader picks.
class OpenRouterModelPicker extends StatefulWidget {
  final OpenRouterModels catalog;
  final String selected;

  const OpenRouterModelPicker({
    super.key,
    required this.catalog,
    required this.selected,
  });

  @override
  State<OpenRouterModelPicker> createState() => _OpenRouterModelPickerState();
}

class _OpenRouterModelPickerState extends State<OpenRouterModelPicker> {
  final _search = TextEditingController();
  String? _provider;
  _ModelOrder _order = _ModelOrder.newest;

  late final List<String> _providers = () {
    final counts = <String, int>{};
    for (final model in widget.catalog.models) {
      counts.update(model.provider, (count) => count + 1, ifAbsent: () => 1);
    }
    return counts.keys.toList()
      ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
  }();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(OpenRouterModel model, String query) =>
      (_provider == null || model.provider == _provider) &&
      [
        model.name,
        model.provider,
        model.id,
      ].any((field) => field.toLowerCase().contains(query));

  int _compare(OpenRouterModel a, OpenRouterModel b) => switch (_order) {
    _ModelOrder.newest => b.released.compareTo(a.released),
    _ModelOrder.cheapest => a.readingCost.compareTo(b.readingCost),
    _ModelOrder.priciest => b.readingCost.compareTo(a.readingCost),
    _ModelOrder.name => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
  };

  List<OpenRouterModel> _visibleModels() {
    final query = _search.text.trim().toLowerCase();
    final recommended = widget.catalog.recommended;
    return widget.catalog.models
        .where((model) => _matches(model, query))
        .toList()
      ..sort(
        (a, b) => a.id == recommended
            ? -1
            : b.id == recommended
            ? 1
            : _compare(a, b),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final models = _visibleModels();
    final orderLabels = {
      _ModelOrder.newest: t.ui.openRouterSortNewest,
      _ModelOrder.cheapest: t.ui.openRouterSortCheapest,
      _ModelOrder.priciest: t.ui.openRouterSortPriciest,
      _ModelOrder.name: t.ui.openRouterSortName,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(t.ui.openRouterModelPickerTitle),
        actions: [
          PopupMenuButton<_ModelOrder>(
            icon: const Icon(Icons.sort),
            tooltip: t.ui.openRouterSort,
            initialValue: _order,
            onSelected: (order) => setState(() => _order = order),
            itemBuilder: (context) => [
              for (final entry in orderLabels.entries)
                CheckedPopupMenuItem(
                  value: entry.key,
                  checked: entry.key == _order,
                  child: Text(entry.value),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: SearchField(
              controller: _search,
              hintText: t.ui.openRouterSearchModels,
              onChanged: (_) => setState(() {}),
              onCleared: () => setState(() {}),
            ),
          ),
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                for (final provider in [null, ..._providers])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(provider ?? t.ui.openRouterAllProviders),
                      labelStyle: provider == _provider
                          ? TextStyle(
                              color: Theme.of(context).colorScheme.onPrimary,
                            )
                          : null,
                      selected: provider == _provider,
                      onSelected: (_) => setState(() => _provider = provider),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              t.ui.openRouterEstimateNote,
              style: AppTextStyles.getCaptionStyle(context),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: models.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        t.ui.openRouterNoModelsFound,
                        style: AppTextStyles.getBodyStyle(context),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: models.length,
                    itemBuilder: (context, index) => _ModelTile(
                      model: models[index],
                      recommended:
                          models[index].id == widget.catalog.recommended,
                      selected: models[index].id == widget.selected,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ModelTile extends StatelessWidget {
  final OpenRouterModel model;
  final bool recommended;
  final bool selected;

  const _ModelTile({
    required this.model,
    required this.recommended,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final captionStyle = AppTextStyles.getCaptionStyle(context);

    return ListTile(
      selected: selected,
      onTap: () => Navigator.of(context).pop(model.id),
      title: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: model.name),
            if (recommended)
              TextSpan(
                text: '  ${t.ui.openRouterRecommended}',
                style: captionStyle.copyWith(color: colorScheme.primary),
              ),
          ],
        ),
        style: AppTextStyles.getBodyStyle(context),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${model.provider} · ${openRouterReadingCost(context, model)}',
            style: AppTextStyles.getBodyStyle(context)
                .copyWith(color: colorScheme.onSurfaceVariant),
          ),
          Text(
            t.ui.openRouterTokenPrices(
              input: _usd(
                context,
                model.inputPricePerMillion,
                keepCents: false,
              ),
              output: _usd(
                context,
                model.outputPricePerMillion,
                keepCents: false,
              ),
            ),
            style: captionStyle,
          ),
        ],
      ),
      trailing: selected ? Icon(Icons.check, color: colorScheme.primary) : null,
    );
  }
}
