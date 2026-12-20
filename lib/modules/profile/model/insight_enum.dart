enum ZodiacSign {
  aries("Aries", "♈"),
  taurus("Taurus", "♉"),
  gemini("Gemini", "♊"),
  cancer("Cancer", "♋"),
  leo("Leo", "♌"),
  virgo("Virgo", "♍"),
  libra("Libra", "♎"),
  scorpio("Scorpio", "♏"),
  sagittarius("Sagittarius", "♐"),
  capricorn("Capricorn", "♑"),
  aquarius("Aquarius", "♒"),
  pisces("Pisces", "♓");

  final String name;
  final String symbol;
  const ZodiacSign(this.name, this.symbol);

  /// Find enum from API string
  static ZodiacSign? fromString(String? zodiac) {
    if (zodiac == null) return null;
    return ZodiacSign.values.firstWhere(
      (z) => z.name.toLowerCase() == zodiac.toLowerCase(),
      orElse: () => ZodiacSign.aries, // fallback
    );
  }
}
