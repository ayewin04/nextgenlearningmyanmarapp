class VocabularyModel {
  final String id;
  final String exam;
  final String level;
  final String word;
  final String? pronunciation;
  final String meaning;
  final String? translation;
  final String? exampleSentence;
  final String? exampleTranslation;
  final String? audioUrl;
  final String? imageUrl;
  final int difficulty;
  final List<String> tags;

  VocabularyModel({
    required this.id,
    required this.exam,
    required this.level,
    required this.word,
    this.pronunciation,
    required this.meaning,
    this.translation,
    this.exampleSentence,
    this.exampleTranslation,
    this.audioUrl,
    this.imageUrl,
    this.difficulty = 1,
    this.tags = const [],
  });

  factory VocabularyModel.fromMap(String id, Map<String, dynamic> data) {
    return VocabularyModel(
      id: id,
      exam: data['exam'] ?? '',
      level: data['level'] ?? '',
      word: data['word'] ?? '',
      pronunciation: data['pronunciation'],
      meaning: data['meaning'] ?? '',
      translation: data['translation'],
      exampleSentence: data['exampleSentence'],
      exampleTranslation: data['exampleTranslation'],
      audioUrl: data['audioUrl'],
      imageUrl: data['imageUrl'],
      difficulty: data['difficulty'] ?? 1,
      tags: List<String>.from(data['tags'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'exam': exam,
      'level': level,
      'word': word,
      'pronunciation': pronunciation,
      'meaning': meaning,
      'translation': translation,
      'exampleSentence': exampleSentence,
      'exampleTranslation': exampleTranslation,
      'audioUrl': audioUrl,
      'imageUrl': imageUrl,
      'difficulty': difficulty,
      'tags': tags,
    };
  }
}