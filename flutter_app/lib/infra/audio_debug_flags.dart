class AudioDebugFlags {
  static const bool logsEnabled = bool.fromEnvironment(
    'HANGUL_DEBUG_LOGS',
    defaultValue: false,
  );

  static const bool forceBackend = bool.fromEnvironment(
    'HANGUL_FORCE_BACKEND',
    defaultValue: false,
  );

  const AudioDebugFlags._();
}
