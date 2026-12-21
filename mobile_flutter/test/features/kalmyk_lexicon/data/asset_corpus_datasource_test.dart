import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halmg_keln_mobile/core/result/app_result.dart';
import 'package:halmg_keln_mobile/features/kalmyk_lexicon/data/datasources/asset_corpus_datasource.dart';
import 'package:halmg_keln_mobile/features/kalmyk_lexicon/domain/entities/kalmyk_entry.dart';

final class _FakeAssetBundle extends CachingAssetBundle {
_FakeAssetBundle(this._payload);

final String _payload;

@override
Future<ByteData> load(String key) async {
final Uint8List bytes = Uint8List.fromList(utf8.encode(_payload));
return ByteData.view(bytes.buffer);
}
}

void main() {
test('loads valid Kalmyk corpus JSON into KalmykEntry list', () async {
const String jsonPayload = '''
[
{
"id": "kal-001",
"lemmaCyrillic": "менд",
"latinTranslit": "mend",
"russianGloss": "приветствие; здоровье",
"englishGloss": "greeting; health",
"pos": "noun",
"harmony": "feminine",
"todoBichig": "ᡏᡋᠨᡊ"
}
]
''';

final AssetCorpusDatasource datasource = AssetCorpusDatasource(
  assetBundle: _FakeAssetBundle(jsonPayload),
);

final AppResult<List<KalmykEntry>> result = await datasource.loadEntries();

expect(result.isSuccess, isTrue);
result.when(
  success: (List<KalmykEntry> entries) {
    expect(entries, hasLength(1));
    expect(entries.first.lemmaCyrillic, 'менд');
    expect(entries.first.englishGloss, 'greeting; health');
    expect(entries.first.harmony, VowelHarmony.feminine);
  },
  failure: (String message) => fail('Expected success, got: $message'),
);
});

test('returns Failure on malformed JSON', () async {
final AssetCorpusDatasource datasource = AssetCorpusDatasource(
  assetBundle: _FakeAssetBundle('{broken json'),
);

final AppResult<List<KalmykEntry>> result = await datasource.loadEntries();

expect(result.isSuccess, isFalse);
});
}
