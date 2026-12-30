/// US-04.4 words that are hidden (****) in report descriptions and comments.
/// English, romanised Nepali and Devanagari. Add a word in lower case to
/// extend the list.
class AbusiveWords {
  static const List<String> latin = [
    "fuck", "fucking", "fucker", "motherfucker", "shit", "bullshit", "bitch",
    "bastard", "asshole", "dick", "cunt", "slut", "whore", "dumbass",
    // romanised Nepali
    "muji", "mujhi", "machikne", "machikney", "randi", "radi", "harami",
    "lado", "puti", "chikne", "kukur ko chhora",
  ];

  static const List<String> devanagari = [
    "मुजी", "माचिक्ने", "रण्डी", "राँडी", "हरामी", "लाडो", "पुती", "चिक्ने",
    "कुकुरको छोरा",
  ];
}
