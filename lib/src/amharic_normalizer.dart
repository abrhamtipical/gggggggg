class AmharicNormalizer {
  static final Map<String, String> _normalizationMap = {};

  /// Memoised results, keyed by the raw input.
  ///
  /// Bounded LRU. This was an unbounded static map, and callers pass whole
  /// documents to it — `normalize(mezmur.geezLyrics)` runs per song per
  /// keystroke during search — so every distinct lyric sheet and every query
  /// ever typed was retained, as both key and value, for the life of the
  /// process. The cap is generous enough to hold a full mezmur list without
  /// thrashing while still being bounded.
  static final Map<String, String> _normalizationMemoCache = {};
  static const int _maxMemoEntries = 1000;

  static bool _initialized = false;

  /// Drops the memo cache. Safe to call on memory pressure.
  static void clearMemoCache() => _normalizationMemoCache.clear();

  static void _initializeMap() {
    if (_initialized) return;

    final groups = [
      ['ሀ', 'ሐ', 'ኀ', 'ሃ', 'ሓ', 'ኃ'],
      ['ሁ', 'ሑ', 'ኁ'],
      ['ሂ', 'ሒ', 'ኂ'],
      ['ሄ', 'ሔ', 'ኄ'],
      ['ህ', 'ሕ', 'ኅ'],
      ['ሆ', 'ሖ', 'ኆ'],
      ['ሠ', 'ሰ'],
      ['ሡ', 'ሱ'],
      ['ሢ', 'ሲ'],
      ['ሣ', 'ሳ'],
      ['ሤ', 'ሴ'],
      ['ሥ', 'ስ'],
      ['ሦ', 'ሶ'],
      ['ሧ', 'ሷ'],
      ['ዐ', 'አ', 'ዓ', 'ኣ'],
      ['ዑ', 'ኡ'],
      ['ዒ', 'ኢ'],
      ['ዔ', 'ኤ'],
      ['ዕ', 'እ'],
      ['ዖ', 'ኦ'],
      ['ጸ', 'ፀ'],
      ['ጹ', 'ፁ'],
      ['ጺ', 'ፂ'],
      ['ጻ', 'ፃ'],
      ['ጼ', 'ፄ'],
      ['ጽ', 'ፅ'],
      ['ጾ', 'ፆ']
    ];

    for (var group in groups) {
      final normalized = group[0];
      for (var c in group) {
        _normalizationMap[c] = normalized;
      }
    }
    _initialized = true;
  }

  static String normalize(String input) {
    _initializeMap();

    final memoised = _normalizationMemoCache[input];
    if (memoised != null) {
      // Re-insert so the key moves to the most-recently-used end.
      _normalizationMemoCache.remove(input);
      _normalizationMemoCache[input] = memoised;
      return memoised;
    }

    final buffer = StringBuffer();
    for (int i = 0; i < input.length; i++) {
      final c = input[i];
      buffer.write(_normalizationMap[c] ?? c);
    }

    final result = buffer.toString();

    if (_normalizationMemoCache.length >= _maxMemoEntries) {
      _normalizationMemoCache.remove(_normalizationMemoCache.keys.first);
    }
    _normalizationMemoCache[input] = result;
    return result;
  }
}
