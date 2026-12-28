# UI state coverage
| State | Render | Interaction |
|---|---|---|
| Initial/loading | Progress, meaningful label or stable skeleton | Disable only conflicting actions |
| Content | Real content; announce the result count after filtering | Normal intents |
| Empty | Explain no records | CTA if meaningful |
| No search results | Search-specific message | Keep filter editable |
| Error | Safe message | Retry or next step |
| Refresh | Existing content + visible progress, also when a button starts it | Avoid resetting scroll |
| Submit | Busy label, disabled action | Guard duplicates in ViewModel |
| Offline/stale | Explicit stale status | Retry and existing data if allowed |
Only implement applicable states; never invent an offline cache or imply successful writes before confirmation. Keep errors localized and never expose backend bodies or PII.
Use bounded layout for loading, match skeleton shape to content, and avoid indefinite skeleton during a terminal error.
The demo catalog keeps its content during a refresh, using the pattern below.

## Example: refresh that keeps content
Avoid a single status enum that replaces the list with a spinner or error on every refresh. Keep items separate from request status, and show the full-page state only when there is nothing to display. Every refresh needs visible progress: buttons call `RefreshIndicatorState.show()`, which runs `onRefresh` with the same spinner as the pull gesture. Calling `load` directly would look as if nothing happened.
```dart
import 'package:flutter_bloc/flutter_bloc.dart';

class OrdersState {
  const OrdersState({this.items, this.loading = false, this.failed = false});

  /// Null until the first successful load; an empty list is a real result.
  final List<String>? items;
  final bool loading, failed;
}

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit(this._fetch) : super(const OrdersState());
  final Future<List<String>> Function() _fetch;

  Future<void> load() async {
    if (isClosed || state.loading) return;
    final previous = state.items;
    emit(OrdersState(items: previous, loading: true));
    try {
      final items = List<String>.unmodifiable(await _fetch());
      if (!isClosed) emit(OrdersState(items: items));
    } catch (error, stackTrace) {
      addError(error, stackTrace); // Reaches BlocObserver, not the UI.
      if (!isClosed) emit(OrdersState(items: previous, failed: true));
    }
  }
}

class OrdersView extends StatefulWidget {
  const OrdersView({super.key});

  @override
  State<OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends State<OrdersView> {
  final _refreshIndicator = GlobalKey<RefreshIndicatorState>();

  void _refresh() => _refreshIndicator.currentState?.show();

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<OrdersCubit, OrdersState>(builder: (context, state) {
        final load = context.read<OrdersCubit>().load;
        final items = state.items;
        if (items == null) {
          return Center(
            child: state.failed
                ? FilledButton(onPressed: load, child: const Text('Retry'))
                : const CircularProgressIndicator(),
          );
        }
        return RefreshIndicator(
          key: _refreshIndicator,
          onRefresh: load,
          child: ListView(
            // Allows pull-to-refresh on a short or empty list.
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              if (state.failed)
                ListTile(
                  title: const Text('Could not refresh. Showing saved items.'),
                  trailing: TextButton(
                      onPressed: _refresh, child: const Text('Retry')),
                ),
              if (items.isEmpty)
                ListTile(
                  title: const Text('No orders yet'),
                  trailing: TextButton(
                      onPressed: _refresh, child: const Text('Refresh')),
                ),
              for (final item in items)
                ListTile(key: ValueKey(item), title: Text(item)),
            ],
          ),
        );
      });
}
```
For long lists use `ListView.builder` or slivers.

In a test, leave the request pending, tap Retry, pump fixed frames, then assert that `RefreshProgressIndicator` is shown and the old items remain.
