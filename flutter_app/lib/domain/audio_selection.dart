class AudioSelection {
  AudioSelection({required this.selectedWpm, required this.fallbackWpm});

  int selectedWpm;
  final List<int> fallbackWpm;

  List<int> buildPreferenceList() {
    final List<int> prefs = <int>[selectedWpm];
    if (selectedWpm == 160) {
      // Explicitly prefer the fully populated 120wpm pack when 160 is missing.
      prefs.add(120);
    }
    for (final int wpm in fallbackWpm) {
      if (wpm != selectedWpm && !prefs.contains(wpm)) {
        prefs.add(wpm);
      }
    }
    return prefs;
  }
}
