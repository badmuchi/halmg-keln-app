import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'features/kalmyk_lexicon/data/datasources/asset_corpus_datasource.dart';
import 'features/kalmyk_lexicon/domain/entities/kalmyk_entry.dart';
import 'features/kalmyk_lexicon/presentation/bloc/lexicon_bloc.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KalmykTrainerApp());
}

final class KalmykTrainerApp extends StatelessWidget {
  const KalmykTrainerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LexiconBloc>(
      create: (_) => LexiconBloc(
        datasource: const AssetCorpusDatasource(),
      )..add(const LoadLexiconRequested()),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Хальмг келн / Kalmyk Trainer',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1F5E4B)),
          useMaterial3: true,
        ),
        home: const LexiconScreen(),
      ),
    );
  }
}

final class LexiconScreen extends StatelessWidget {
  const LexiconScreen({super.key});

  String _title(UiLanguage lang) =>
      lang == UiLanguage.en ? 'Kalmyk Trainer' : 'Хальмг келн';

  String _searchHint(UiLanguage lang) => lang == UiLanguage.en
      ? 'Search word, translit, gloss...'
      : 'Поиск: слово, перевод, транслит...';

  String _emptyText(UiLanguage lang) =>
      lang == UiLanguage.en ? 'No matching entries' : 'Ничего не найдено';

  String _harmonyLabel(UiLanguage lang, VowelHarmony harmony) {
    if (lang == UiLanguage.en) {
      return switch (harmony) {
        VowelHarmony.masculine => 'Back vowels',
        VowelHarmony.feminine => 'Front vowels',
        VowelHarmony.neutral => 'Neutral',
      };
    }
    return switch (harmony) {
      VowelHarmony.masculine => 'Твёрдый ряд',
      VowelHarmony.feminine => 'Мягкий ряд',
      VowelHarmony.neutral => 'Нейтральный',
    };
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LexiconBloc, LexiconState>(
      builder: (BuildContext context, LexiconState state) {
        final UiLanguage lang = state.language;

        return Scaffold(
          appBar: AppBar(
            title: Text(_title(lang)),
            actions: <Widget>[
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: SegmentedButton<UiLanguage>(
                  segments: const <ButtonSegment<UiLanguage>>[
                    ButtonSegment<UiLanguage>(
                      value: UiLanguage.ru,
                      label: Text('RU'),
                    ),
                    ButtonSegment<UiLanguage>(
                      value: UiLanguage.en,
                      label: Text('EN'),
                    ),
                  ],
                  selected: <UiLanguage>{lang},
                  onSelectionChanged: (Set<UiLanguage> selection) {
                    context
                        .read<LexiconBloc>()
                        .add(UiLanguageChanged(selection.first));
                  },
                ),
              ),
            ],
          ),
          body: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: _searchHint(lang),
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (String value) {
                    context
                        .read<LexiconBloc>()
                        .add(SearchQueryChanged(value));
                  },
                ),
              ),
              Expanded(
                child: _buildBody(context, state),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, LexiconState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(state.errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  context
                      .read<LexiconBloc>()
                      .add(const LoadLexiconRequested());
                },
                child: Text(
                  state.language == UiLanguage.en ? 'Retry' : 'Повторить',
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (state.filteredEntries.isEmpty) {
      return Center(child: Text(_emptyText(state.language)));
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: state.filteredEntries.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (BuildContext context, int index) {
        final KalmykEntry entry = state.filteredEntries[index];
        final String gloss = state.language == UiLanguage.en
            ? (entry.englishGloss ?? entry.russianGloss)
            : entry.russianGloss;
        final String? example = state.language == UiLanguage.en
            ? (entry.exampleEn ?? entry.exampleRu)
            : entry.exampleRu;

        return Card(
          child: ListTile(
            title: Text(
              '${entry.lemmaCyrillic}  [${entry.latinTranslit}]',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SizedBox(height: 4),
                Text(gloss),
                if (entry.todoBichig != null) ...<Widget>[
                  const SizedBox(height: 2),
                  Text('Тодо бичг: ${entry.todoBichig}'),
                ],
                if (example != null) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    example,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  _harmonyLabel(state.language, entry.harmony),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}