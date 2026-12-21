import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../../core/result/app_result.dart';
import '../../domain/entities/kalmyk_entry.dart';

final class AssetCorpusDatasource {
  const AssetCorpusDatasource({
    this.assetBundle,
    this.assetPath = 'assets/corpus/kalmyk_corpus.v1.json',
  });

  final AssetBundle? assetBundle;
  final String assetPath;

  Future<AppResult<List<KalmykEntry>>> loadEntries() async {
    try {
      final AssetBundle bundle = assetBundle ?? rootBundle;
      final String rawJson = await bundle.loadString(assetPath);
      final Object? decoded = jsonDecode(rawJson);

      if (decoded is! List<dynamic>) {
        return const Failure<List<KalmykEntry>>(
          'Корпус должен быть JSON-массивом записей',
        );
      }

      final List<KalmykEntry> entries = <KalmykEntry>[];
      for (int i = 0; i < decoded.length; i++) {
        final Object? item = decoded[i];
        if (item is! Map<String, dynamic>) {
          return Failure<List<KalmykEntry>>(
            'Элемент #$i в корпусе не является JSON-объектом',
          );
        }
        entries.add(_mapEntry(item, index: i));
      }

      return Success<List<KalmykEntry>>(entries);
    } on FlutterError catch (e) {
      return Failure<List<KalmykEntry>>(
        'Не удалось прочитать ассет "$assetPath": ${e.message}',
      );
    } on FormatException catch (e) {
      return Failure<List<KalmykEntry>>(
        'Ошибка формата JSON в "$assetPath": ${e.message}',
      );
    } catch (e) {
      return Failure<List<KalmykEntry>>(
        'Непредвиденная ошибка при загрузке корпуса: $e',
      );
    }
  }

  KalmykEntry _mapEntry(Map<String, dynamic> json, {required int index}) {
    final String id = _readString(json, 'id', fallback: 'kal-${index + 1}');
    final String lemmaCyrillic = _readString(json, 'lemmaCyrillic');
    final String latinTranslit = _readString(json, 'latinTranslit');
    final String russianGloss = _readString(json, 'russianGloss');
    final String? englishGloss = _readNullableString(json, 'englishGloss');
    final String pos = _readString(json, 'pos', fallback: 'noun');
    final String? todoBichig = _readNullableString(json, 'todoBichig');
    final String? exampleRu = _readNullableString(json, 'exampleRu');
    final String? exampleEn = _readNullableString(json, 'exampleEn');
    final String sourceCorpus =
        _readString(json, 'sourceCorpus', fallback: 'seed');

    final VowelHarmony harmony = switch (json['harmony']?.toString().trim()) {
      'feminine' => VowelHarmony.feminine,
      'masculine' => VowelHarmony.masculine,
      _ => VowelHarmony.neutral,
    };

    final SourceType sourceType = switch (json['sourceType']?.toString().trim()) {
      'tv_video' => SourceType.tvVideo,
      'song' => SourceType.song,
      'folklore' => SourceType.folklore,
      'phrasebook' => SourceType.phrasebook,
      _ => SourceType.dictionary,
    };

    final Map<String, String> verifiedForms = <String, String>{};
    final Object? rawVerified = json['verifiedForms'];
    if (rawVerified is Map<dynamic, dynamic>) {
      rawVerified.forEach((Object? key, Object? value) {
        if (key != null && value != null) {
          verifiedForms[key.toString()] = value.toString();
        }
      });
    }

    return KalmykEntry(
      id: id,
      lemmaCyrillic: lemmaCyrillic,
      latinTranslit: latinTranslit,
      russianGloss: russianGloss,
      englishGloss: englishGloss,
      pos: pos,
      harmony: harmony,
      todoBichig: todoBichig,
      exampleRu: exampleRu,
      exampleEn: exampleEn,
      sourceType: sourceType,
      sourceCorpus: sourceCorpus,
      verifiedForms: verifiedForms,
    );
  }

  String _readString(
    Map<String, dynamic> json,
    String key, {
    String fallback = '',
  }) {
    final Object? value = json[key];
    if (value == null) return fallback;
    final String text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }

  String? _readNullableString(Map<String, dynamic> json, String key) {
    final Object? value = json[key];
    if (value == null) return null;
    final String text = value.toString().trim();
    return text.isEmpty ? null : text;
  }
}