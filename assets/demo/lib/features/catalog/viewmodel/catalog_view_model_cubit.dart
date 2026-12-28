import 'package:flutter_bloc/flutter_bloc.dart';

import '../repository/catalog_repository.dart';
import 'catalog_view_model_state.dart';

class CatalogViewModelCubit extends Cubit<CatalogViewModelState> {
  CatalogViewModelCubit(this.repository)
    : super(CatalogViewModelState(CatalogStatus.initial));
  final CatalogRepository repository;

  Future<void> load() async {
    if (isClosed || state.status == CatalogStatus.loading) return;
    // Kept through a refresh, so loading or an error never clears the list.
    final previous = state.items;
    emit(CatalogViewModelState(CatalogStatus.loading, items: previous));
    try {
      final items = await repository.fetch();
      if (!isClosed) {
        emit(CatalogViewModelState(CatalogStatus.success, items: items));
      }
    } catch (error, stackTrace) {
      // Reaches BlocObserver for logging; the UI only sees a safe status.
      addError(error, stackTrace);
      if (!isClosed) {
        emit(CatalogViewModelState(CatalogStatus.failure, items: previous));
      }
    }
  }
}
