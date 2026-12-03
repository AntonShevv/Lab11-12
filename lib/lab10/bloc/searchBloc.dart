import 'package:bloc/bloc.dart';

import 'searchEvent.dart';
import 'searchState.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc() : super(const SearchState()) {
    on<SearchQueryChanged>(_onQueryChanged);
    on<SearchCleared>(_onCleared);
  }

  void _onQueryChanged(SearchQueryChanged event, Emitter<SearchState> emit) {
    if (event.query == state.query) return;
    emit(SearchState(query: event.query));
  }

  void _onCleared(SearchCleared event, Emitter<SearchState> emit) {
    if (state.query.isEmpty) return;
    emit(const SearchState());
  }
}
