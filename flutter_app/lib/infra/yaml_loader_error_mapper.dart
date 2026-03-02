import '../domain/hangul_errors.dart';

HangulError mapYamlLoadError(Object error) {
  final String text = error.toString();
  if (text.contains('Unable to load asset')) {
    return HangulError(
      HangulErrorCode.assetMissing,
      'Failed to load asset.',
      cause: error,
    );
  }
  if (text.contains('YamlException') || text.contains('YAML')) {
    return HangulError(
      HangulErrorCode.invalidFormat,
      'Invalid YAML format.',
      cause: error,
    );
  }

  return HangulError(
    HangulErrorCode.unknown,
    'Failed to load data.',
    cause: error,
  );
}
