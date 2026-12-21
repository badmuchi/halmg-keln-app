import '../entities/kalmyk_entry.dart';

final class CaseForm {
  const CaseForm({
    required this.caseName,
    required this.affixRule,
    required this.form,
    required this.isVerified,
  });

  final String caseName;
  final String affixRule;
  final String form;
  final bool isVerified;
}

final class NineCasesDecliner {
  const NineCasesDecliner();

  static const Set<String> _frontVowels = <String>{
    'э',
    'ә',
    'ө',
    'ү',
    'и',
    'е',
    'ё',
    'ю',
    'я',
  };

  static const Set<String> _backVowels = <String>{
    'а',
    'о',
    'у',
    'ы',
  };

  static const Set<String> _voicelessConsonants = <String>{
    'п',
    'т',
    'к',
    'ч',
    'ц',
    'с',
    'ш',
    'щ',
    'ф',
    'х',
  };

  String _normalize(String input) =>
      input.trim().toLowerCase().replaceAll('ё', 'е');

  VowelHarmony detectHarmony(String word) {
    final String lower = _normalize(word);
    for (int i = lower.length - 1; i >= 0; i--) {
      final String ch = lower[i];
      if (_frontVowels.contains(ch)) return VowelHarmony.feminine;
      if (_backVowels.contains(ch)) return VowelHarmony.masculine;
    }
    return VowelHarmony.neutral;
  }

  List<CaseForm> decline({
    required String stem,
    DeclensionType declType = DeclensionType.consonant,
    Map<String, String> verifiedForms = const <String, String>{},
  }) {
    final String clean = stem.trim();
    if (clean.isEmpty) return const <CaseForm>[];

    final bool isFront = detectHarmony(clean) == VowelHarmony.feminine;
    final String lastChar = clean[clean.length - 1].toLowerCase();
    final bool hasUnstableN =
        declType == DeclensionType.unstableN && clean.toLowerCase().endsWith('н');
    final String base = hasUnstableN ? clean.substring(0, clean.length - 1) : clean;

    String genSuffix = isFront ? 'ин' : 'ын';
    String datSuffix = _voicelessConsonants.contains(lastChar) ? 'т' : 'д';
    String accSuffix = isFront ? 'иг' : 'ыг';
    String instSuffix = isFront ? 'әр' : 'ар';
    String comSuffix = isFront ? 'лә' : 'ла';
    String ablSuffix = isFront ? 'әс' : 'ас';
    String dirSuffix = isFront ? 'үр' : 'ур';
    String posSuffix = 'хн';

    if (hasUnstableN) {
      datSuffix = 'д';
      posSuffix = '${clean}хн';
    } else if (declType == DeclensionType.vowel) {
      genSuffix = 'һ$genSuffix';
      accSuffix = 'һ$accSuffix';
      instSuffix = 'һ$instSuffix';
      ablSuffix = 'һ$ablSuffix';
    }

    CaseForm buildRow(String key, String name, String affix, String draft) {
      final String? verified = verifiedForms[key];
      return CaseForm(
        caseName: name,
        affixRule: affix,
        form: verified ?? draft,
        isVerified: verified != null,
      );
    }

    return <CaseForm>[
      buildRow('nom', '1. Нерәдгч', 'stem', clean),
      buildRow('gen', '2. Төргч', '-$genSuffix', '$base$genSuffix'),
      buildRow('dat', '3. Өггч', '-$datSuffix', '$base$datSuffix'),
      buildRow('acc', '4. Гемнгч', '-$accSuffix', '$base$accSuffix'),
      buildRow('inst', '5. Бүрдәгч', '-$instSuffix', '$base$instSuffix'),
      buildRow('com', '6. Ниилүлгч', '-$comSuffix', '$base$comSuffix'),
      buildRow('abl', '7. Хамцулгч', '-$ablSuffix', '$base$ablSuffix'),
      buildRow('dir', '8. Һаргч', '-$dirSuffix', '$base$dirSuffix'),
      buildRow(
        'poss',
        '9. Залгч',
        hasUnstableN ? 'stem + -хн' : '-хн',
        hasUnstableN ? posSuffix : '$clean$posSuffix',
      ),
    ];
  }
}