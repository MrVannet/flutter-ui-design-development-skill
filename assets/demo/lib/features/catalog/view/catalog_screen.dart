import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/utils/extensions/context_extension.dart';
import '../../../core/widgets/motion_switcher.dart';
import '../../../core/widgets/responsive_body.dart';
import '../../../core/widgets/status_panel.dart';
import '../model/catalog_model.dart';
import '../viewmodel/catalog_view_model_cubit.dart';
import '../viewmodel/catalog_view_model_state.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _search = TextEditingController();
  final _refreshIndicator = GlobalKey<RefreshIndicatorState>();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Runs `load` with the same visible progress as the pull gesture.
  void _refresh() => _refreshIndicator.currentState?.show();

  @override
  Widget build(BuildContext context) {
    final tokens = DsTokens.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('catalog_title'))),
      body: ResponsiveBody(
        builder: (context, size, gutter) =>
            BlocBuilder<CatalogViewModelCubit, CatalogViewModelState>(
              builder: (context, state) {
                final query = _search.text.trim().toLowerCase();
                final items = (state.items ?? const <CatalogItem>[])
                    .where(
                      (item) =>
                          item.name.toLowerCase().contains(query) ||
                          item.description.toLowerCase().contains(query),
                    )
                    .toList();
                final status = _statusPanel(context, state, items);
                return RefreshIndicator(
                  key: _refreshIndicator,
                  onRefresh: context.read<CatalogViewModelCubit>().load,
                  child: CustomScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    // Lets a drag refresh or close the keyboard on short content.
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          gutter,
                          tokens.spaceM,
                          gutter,
                          tokens.spaceL,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: _searchHeader(context),
                        ),
                      ),
                      if (state.items != null &&
                          state.status == CatalogStatus.failure)
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            gutter,
                            0,
                            gutter,
                            tokens.spaceM,
                          ),
                          sliver: SliverToBoxAdapter(
                            child: _RefreshFailedBanner(onRetry: _refresh),
                          ),
                        ),
                      if (status == null && query.isNotEmpty)
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            gutter,
                            0,
                            gutter,
                            tokens.spaceM,
                          ),
                          sliver: SliverToBoxAdapter(
                            child: Semantics(
                              container: true,
                              liveRegion: true,
                              child: Text(
                                items.length == 1
                                    ? context.tr('catalog_result_one')
                                    : context.tr(
                                        'catalog_result_many',
                                        args: {'n': '${items.length}'},
                                      ),
                              ),
                            ),
                          ),
                        ),
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          gutter,
                          0,
                          gutter,
                          tokens.spaceM,
                        ),
                        sliver: status == null
                            ? _CatalogGrid(items: items, size: size)
                            : SliverToBoxAdapter(
                                child: MotionSwitcher(child: status),
                              ),
                      ),
                    ],
                  ),
                );
              },
            ),
      ),
    );
  }

  Widget _searchHeader(BuildContext context) => DsGlassSurface(
    child: Padding(
      padding: EdgeInsets.all(DsTokens.of(context).spaceM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            container: true,
            header: true,
            child: Text(
              context.tr('catalog_heading'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          SizedBox(height: DsTokens.of(context).spaceM),
          TapformTextField(
            // Only this constructor can translate the clear button.
            type: TapformTextFieldType.search,
            key: const ValueKey('catalog_search'),
            controller: _search,
            label: context.tr('catalog_search'),
            clearButtonSemanticLabel: context.tr('catalog_clear_search'),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
    ),
  );

  /// The full-width state to show, or null when there are items to list.
  Widget? _statusPanel(
    BuildContext context,
    CatalogViewModelState state,
    List<CatalogItem> items,
  ) {
    final loaded = state.items;
    if (loaded == null) {
      if (state.status == CatalogStatus.failure) {
        return StatusPanel(
          key: const ValueKey('failure'),
          title: context.tr('catalog_failed'),
          message: context.tr('please_try_again'),
          icon: Icons.error_outline,
          actionLabel: context.tr('retry'),
          onAction: context.read<CatalogViewModelCubit>().load,
        );
      }
      return StatusPanel(
        key: const ValueKey('loading'),
        title: context.tr('catalog_loading'),
        message: context.tr('please_wait'),
        icon: Icons.hourglass_empty,
        loading: true,
      );
    }
    if (loaded.isEmpty) {
      return StatusPanel(
        key: const ValueKey('empty'),
        title: context.tr('catalog_empty'),
        message: context.tr('catalog_empty_message'),
        icon: Icons.inventory_2_outlined,
        actionLabel: context.tr('refresh'),
        onAction: _refresh,
      );
    }
    if (items.isEmpty) {
      return StatusPanel(
        key: const ValueKey('no_results'),
        title: context.tr('catalog_no_results'),
        message: context.tr('catalog_no_results_message'),
        icon: Icons.search_off,
      );
    }
    return null;
  }
}

/// Shown above content kept from an earlier load.
class _RefreshFailedBanner extends StatelessWidget {
  const _RefreshFailedBanner({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      DsFeedback(
        kind: DsFeedbackKind.error,
        kindLabel: context.tr('error'),
        message: context.tr('catalog_refresh_failed'),
      ),
      TapformButton.text(label: context.tr('retry'), onPressed: onRetry),
    ],
  );
}

/// Builds rows lazily; cards in a row share the tallest card's height.
class _CatalogGrid extends StatelessWidget {
  const _CatalogGrid({required this.items, required this.size});
  final List<CatalogItem> items;
  final DsSize size;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) {
      final gap = DsTokens.of(context).spaceM;
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      final preferred = switch (size) {
        DsSize.compact => 1,
        DsSize.medium => 2,
        DsSize.expanded => 3,
      };
      final possible = (constraints.crossAxisExtent / (260 * scale)).floor();
      final columns = possible.clamp(1, preferred);
      return SliverList.separated(
        itemCount: (items.length / columns).ceil(),
        separatorBuilder: (_, __) => SizedBox(height: gap),
        itemBuilder: (context, row) => IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var column = 0; column < columns; column++) ...[
                if (column > 0) SizedBox(width: gap),
                Expanded(
                  child: row * columns + column < items.length
                      ? _CatalogCard(item: items[row * columns + column])
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

class _CatalogCard extends StatelessWidget {
  _CatalogCard({required this.item})
    : super(key: ValueKey('catalog_item_${item.id}'));
  final CatalogItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = DsTokens.of(context);
    return DsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Icon(
              Icons.inventory_2_outlined,
              color: theme.colorScheme.primary,
            ),
          ),
          SizedBox(height: tokens.spaceS),
          Text(item.name, style: theme.textTheme.titleMedium),
          SizedBox(height: tokens.spaceXs),
          Text(item.description),
        ],
      ),
    );
  }
}
