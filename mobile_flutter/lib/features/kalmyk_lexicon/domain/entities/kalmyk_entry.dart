enum VowelHarmony {
  masculine,
  feminine,
  neutral,
}

enum DeclensionType {
  consonant,
  unstableN,
  vowel,
}

enum SourceType {
  dictionary,
  tvVideo,
  song,
  folklore,
  phrasebook,
}

final class KalmykEntry {
  const KalmykEntry({
    required this.id,
    required this.lemmaCyrillic,
    required this.latinTranslit,
    required this.russianGloss,
    required this.pos,
    required this.harmony,
    this.englishGloss,
    this.todoBichig,
    this.exampleRu,
    this.exampleEn,
    this.sourceType = SourceType.dictionary,
    this.sourceCorpus = 'seed',
    this.verifiedForms = const <String, String>{},
  });

  final String id;
  final String lemmaCyrillic;
  final String latinTranslit;
  final String russianGloss;
  final String? englishGloss;
  final String pos;
  final VowelHarmony harmony;
  final String? todoBichig;
  final String? exampleRu;
  final String? exampleEn;
  final SourceType sourceType;
  final String sourceCorpus;
  final Map<String, String> verifiedForms;
}