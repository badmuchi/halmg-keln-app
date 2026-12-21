import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result/app_result.dart';
import '../../data/datasources/asset_corpus_datasource.dart';
import '../../domain/entities/kalmyk_entry.dart';

enum UiLanguage {
ru,
en,
}

sealed class LexiconEvent {
const LexiconEvent();
}

final class LoadLexiconRequested extends LexiconEvent {
const LoadLexiconRequested();
}

final class SearchQueryChanged extends LexiconEvent {
const SearchQueryChanged(this.query);
final String query;
}

final class HarmonyFilterChanged extends LexiconEvent {
const HarmonyFilterChanged(this.harmony);
final VowelHarmony? harmony;
}

final class UiLanguageToggled extends LexiconEvent {
const UiLanguageToggled();
}

final class UiLanguageChanged extends LexiconEvent {
const UiLanguageChanged(this.language);
final UiLanguage language;
}

final class LexiconState {
const LexiconState({
this.isLoading = false,
this.allEntries = const <KalmykEntry>[],
this.filteredEntries = const <KalmykEntry>[],
this.query = '',
this.harmonyFilter,
this.language = UiLanguage.ru,
this.errorMessage,
});

final bool isLoading;
final List<KalmykEntry> allEntries;
final List<KalmykEntry> filteredEntries;
final String query;
final VowelHarmony? harmonyFilter;
final UiLanguage language;
final String? errorMessage;

LexiconState copyWith({
bool? isLoading,
List<KalmykEntry>? allEntries,
List<KalmykEntry>? filteredEntries,
String? query,
VowelHarmony? harmonyFilter,
bool clearHarmonyFilter = false,
UiLanguage? language,
String? errorMessage,
bool clearError = false,
}) {
return LexiconState(
  isLoading: isLoading ?? this.isLoading,
  allEntries: allEntries ?? this.allEntries,
  filteredEntries: filteredEntries ?? this.filteredEntries,
  query: query ?? this.query,
  harmonyFilter:
      clearHarmonyFilter ? null : (harmonyFilter ?? this.harmonyFilter),
  language: language ?? this.language,
  errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
);
}
}

final class LexiconBloc extends Bloc<LexiconEvent, LexiconState> {
LexiconBloc({
required AssetCorpusDatasource datasource,
})  : _datasource = datasource,
    super(const LexiconState()) {
on<LoadLexiconRequested>(_onLoadRequested);
on<SearchQueryChanged>(_onSearchQueryChanged);
on<HarmonyFilterChanged>(_onHarmonyFilterChanged);
on<UiLanguageToggled>(_onLanguageToggled);
on<UiLanguageChanged>(_onLanguageChanged);
}

final AssetCorpusDatasource _datasource;

Future<void> _onLoadRequested(
LoadLexiconRequested event,
Emitter<LexiconState> emit,
) async {
emit(state.copyWith(isLoading: true, clearError: true));

final AppResult<List<KalmykEntry>> result = await _datasource.loadEntries();
result.when(
  success: (List<KalmykEntry> entries) {
    emit(
      state.copyWith(
        isLoading: false,
        allEntries: entries,
        filteredEntries: _applyFilters(
          entries: entries,
          query: state.query,
          harmony: state.harmonyFilter,
        ),
        clearError: true,
      ),
    );
  },
  failure: (String message) {
    emit(
      state.copyWith(
        isLoading: false,
        errorMessage: message,
      ),
    );
  },
);
}

void _onSearchQueryChanged(
SearchQueryChanged event,
Emitter<LexiconState> emit,
) {
final String nextQuery = event.query;
emit(
  state.copyWith(
    query: nextQuery,
    filteredEntries: _applyFilters(
      entries: state.allEntries,
      query: nextQuery,
      harmony: state.harmonyFilter,
    ),
  ),
);
}

void _onHarmonyFilterChanged(
HarmonyFilterChanged event,
Emitter<LexiconState> emit,
) {
final VowelHarmony? nextHarmony = event.harmony;
emit(
  state.copyWith(
    harmonyFilter: nextHarmony,
    clearHarmonyFilter: nextHarmony == null,
    filteredEntries: _applyFilters(
      entries: state.allEntries,
      query: state.query,
      harmony: nextHarmony,
    ),
  ),
);
}

void _onLanguageToggled(
UiLanguageToggled event,
Emitter<LexiconState> emit,
) {
final UiLanguage next =
    state.language == UiLanguage.ru ? UiLanguage.en : UiLanguage.ru;
emit(state.copyWith(language: next));
}

void _onLanguageChanged(
UiLanguageChanged event,
Emitter<LexiconState> emit,
) {
emit(state.copyWith(language: event.language));
}

String _normalize(String text) =>
  text.trim().toLowerCase().replaceAll('ё', 'е');

List<KalmykEntry> _applyFilters({
required List<KalmykEntry> entries,
required String query,
required VowelHarmony? harmony,
}) {
final String q = _normalize(query);
return entries.where((KalmykEntry entry) {
  if (harmony != null && entry.harmony != harmony) {
    return false;
  }
  if (q.isEmpty) return true;

  final List<String> haystacks = <String>[
    entry.lemmaCyrillic,
    entry.latinTranslit,
    entry.russianGloss,
    entry.englishGloss ?? '',
    entry.todoBichig ?? '',
    entry.exampleRu ?? '',
    entry.exampleEn ?? '',
    ...entry.verifiedForms.values,
  ];

  return haystacks.any((String field) => _normalize(field).contains(q));
}).toList(growable: false);
}
}
