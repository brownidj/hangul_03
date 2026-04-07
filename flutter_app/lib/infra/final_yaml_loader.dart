import 'package:flutter/services.dart';
import 'package:yaml/yaml.dart';

import '../domain/hangul_errors.dart';
import 'yaml_loader_error_mapper.dart';

class FinalYamlLoader {
  const FinalYamlLoader();

  Future<List<String>> loadBatchimBasicsFinals() async {
    try {
      final String yamlText =
          await rootBundle.loadString('assets/data/finals.yaml');
      return loadBatchimBasicsFinalsFromString(yamlText);
    } catch (error) {
      throw mapYamlLoadError(error);
    }
  }

  Future<Map<String, String>> loadFinalSoundBucketsByWrittenFinal() async {
    try {
      final String yamlText =
          await rootBundle.loadString('assets/data/finals.yaml');
      return loadFinalSoundBucketsByWrittenFinalFromString(yamlText);
    } catch (error) {
      throw mapYamlLoadError(error);
    }
  }

  List<String> loadBatchimBasicsFinalsFromString(String yamlText) {
    final YamlMap doc = loadYaml(yamlText) as YamlMap;
    final YamlList finals = doc['finals'] as YamlList;

    final List<String> basics = [];
    for (final entry in finals) {
      final YamlMap finalEntry = entry as YamlMap;
      final String? stage = finalEntry['teaching_stage'] as String?;
      final String? glyph = finalEntry['glyph'] as String?;
      if (stage == 'batchim_basics' && glyph != null && glyph.isNotEmpty) {
        basics.add(glyph);
      }
    }

    if (basics.isEmpty) {
      throw HangulError(
        HangulErrorCode.emptyDataset,
        'No batchim basics finals found.',
      );
    }

    return basics;
  }

  Map<String, String> loadFinalSoundBucketsByWrittenFinalFromString(
    String yamlText,
  ) {
    final YamlMap doc = loadYaml(yamlText) as YamlMap;
    final YamlList finals = doc['finals'] as YamlList;

    final Map<String, String> mapping = {};
    for (final entry in finals) {
      final YamlMap finalEntry = entry as YamlMap;
      final String? glyph = finalEntry['glyph'] as String?;
      final String? bucket = finalEntry['final_sound_bucket'] as String?;
      if (glyph != null &&
          glyph.isNotEmpty &&
          bucket != null &&
          bucket.isNotEmpty) {
        mapping[glyph] = bucket;
      }
    }

    final YamlMap? neutralization = doc['neutralization'] as YamlMap?;
    if (neutralization != null) {
      neutralization.forEach((Object? bucket, Object? spellings) {
        if (bucket is! String || spellings is! YamlList) {
          return;
        }
        for (final spelling in spellings) {
          final String? written = spelling is String ? spelling : null;
          if (written == null || written.isEmpty) {
            continue;
          }
          mapping[written] = bucket;
        }
      });
    }

    if (mapping.isEmpty) {
      throw HangulError(
        HangulErrorCode.emptyDataset,
        'No final sound mapping found.',
      );
    }

    return mapping;
  }
}
