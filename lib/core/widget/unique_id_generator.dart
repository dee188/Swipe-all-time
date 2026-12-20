class UniqueIdGenerator {
  // 1. Simple incremental counter
  static int _counter = 0;
  static int getIncrementalId() {
    _counter = (_counter + 1) % (1 << 31); // Ensure it stays under 32 bits
    return _counter;
  }

  // 2. Timestamp-based ID generation
  static int getTimestampId() {
    return DateTime.now().millisecondsSinceEpoch & ((1 << 31) - 1);
  }

  // 3. Random ID generation
  static int getRandomId() {
    return DateTime.now().millisecondsSinceEpoch.hashCode & ((1 << 31) - 1);
  }

  // 4. Combination of timestamp and random element
  static int getCompositeId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = DateTime.now().microsecondsSinceEpoch.hashCode;
    return (timestamp ^ random) & ((1 << 31) - 1);
  }

  // 5. UUID-based integer conversion
  static int getUuidBasedId() {
    final uuid = DateTime.now().toString().hashCode;
    return uuid & ((1 << 31) - 1);
  }
}
