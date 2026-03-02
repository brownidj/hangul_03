enum HangulErrorCode {
  assetMissing,
  invalidFormat,
  emptyDataset,
  unknown,
}

class HangulError implements Exception {
  HangulError(this.code, this.message, {this.cause});

  final HangulErrorCode code;
  final String message;
  final Object? cause;

  @override
  String toString() => message;
}
