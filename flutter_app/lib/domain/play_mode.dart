enum PlayMode {
  none,
  leadingOnly,
  vowelOnly,
  syllable,
}

PlayMode resolvePlayMode({
  required bool leadingActive,
  required bool vowelActive,
}) {
  if (leadingActive && vowelActive) {
    return PlayMode.syllable;
  }
  if (leadingActive) {
    return PlayMode.leadingOnly;
  }
  if (vowelActive) {
    return PlayMode.vowelOnly;
  }
  return PlayMode.none;
}
