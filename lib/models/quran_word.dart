class VerseExample {
  final String ref;
  final String arabic;
  final String english;
  final String tafsir;

  const VerseExample({
    required this.ref,
    required this.arabic,
    required this.english,
    required this.tafsir,
  });

  factory VerseExample.fromJson(Map<String, dynamic> json, int index) {
    return VerseExample(
      ref: json['verse_ref_$index'] as String? ?? '',
      arabic: json['verse_arabic_$index'] as String? ?? '',
      english: json['verse_english_$index'] as String? ?? '',
      tafsir: json['verse_tafsir_$index'] as String? ?? '',
    );
  }
}

class QuranWord {
  final int rank;
  final String arabic;
  final String transliteration;
  final String meaning;
  final int frequency;
  final String type;
  final String partOfSpeechDetail;
  final String gender;
  final String number;
  final String person;
  final String morphologicalForm;
  final String rootLetters;
  final String grammaticalNotes;
  final String commonArabicUsage;
  final String grammaticalCategory;
  final String rhetoricalDevice;
  final String thematicTags;
  final VerseExample verse1;
  final VerseExample verse2;

  const QuranWord({
    required this.rank,
    required this.arabic,
    required this.transliteration,
    required this.meaning,
    required this.frequency,
    required this.type,
    required this.partOfSpeechDetail,
    required this.gender,
    required this.number,
    required this.person,
    required this.morphologicalForm,
    required this.rootLetters,
    required this.grammaticalNotes,
    required this.commonArabicUsage,
    required this.grammaticalCategory,
    required this.rhetoricalDevice,
    required this.thematicTags,
    required this.verse1,
    required this.verse2,
  });

  List<String> get rootLettersList {
    if (rootLetters == 'n/a' || rootLetters.isEmpty) return [];
    return rootLetters.split(' ');
  }

  factory QuranWord.fromJson(Map<String, dynamic> json) {
    return QuranWord(
      rank: int.parse(json['rank'] as String),
      arabic: json['arabic'] as String? ?? '',
      transliteration: json['transliteration'] as String? ?? '',
      meaning: json['meaning'] as String? ?? '',
      frequency: int.parse(json['frequency'] as String? ?? '0'),
      type: json['type'] as String? ?? 'word',
      partOfSpeechDetail: json['part_of_speech_detail'] as String? ?? '',
      gender: json['gender'] as String? ?? 'n/a',
      number: json['number'] as String? ?? 'n/a',
      person: json['person'] as String? ?? 'n/a',
      morphologicalForm: json['morphological_form'] as String? ?? '',
      rootLetters: json['root_letters'] as String? ?? 'n/a',
      grammaticalNotes: json['grammatical_notes'] as String? ?? '',
      commonArabicUsage: json['common_arabic_usage'] as String? ?? '',
      grammaticalCategory: json['grammatical_category'] as String? ?? '',
      rhetoricalDevice: json['rhetorical_device'] as String? ?? 'none',
      thematicTags: json['thematic_tags'] as String? ?? '',
      verse1: VerseExample.fromJson(json, 1),
      verse2: VerseExample.fromJson(json, 2),
    );
  }
}
