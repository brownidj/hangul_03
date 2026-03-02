class AudioSelection {
  AudioSelection({required this.selectedWpm, required this.fallbackWpm});

  int selectedWpm;
  final List<int> fallbackWpm;

  List<int> buildPreferenceList() {
    final List<int> prefs = [selectedWpm];
    for (final int wpm in fallbackWpm) {
      if (wpm != selectedWpm) {
        prefs.add(wpm);
      }
    }
    return prefs;
  }
}
