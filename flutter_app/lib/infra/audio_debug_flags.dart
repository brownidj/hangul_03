class AudioDebugFlags {
  static const bool forceBackend = bool.fromEnvironment(
    'HANGUL_FORCE_BACKEND',
    defaultValue: false,
  );

  const AudioDebugFlags._();
}
