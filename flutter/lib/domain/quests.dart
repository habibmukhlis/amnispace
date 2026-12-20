import 'words.dart';

class QuestDef {
  const QuestDef({
    required this.id,
    required this.title,
    required this.minWords,
    required this.window,
    required this.questions,
  });

  final String id; // 'anchor' | 'journal'
  final String title;
  final int minWords;
  final String window;
  final List<String> questions;
}

const List<QuestDef> questsList = [
  QuestDef(
    id: 'anchor',
    title: "Qur'an Daily Anchor",
    minWords: 40,
    window: '05:00–22:00',
    questions: [
      'Morning — Remembering death: what does it stir in you this morning?',
      'Morning — What is one thing you repent from now, and what is one small repair you will make today?',
      'Morning — Name three blessings you are grateful for today.',
      'Evening — Did you delay repentance today?',
      'Evening — Was your heart content today?',
      'Evening — What is one act of worship you did with energy today?',
    ],
  ),
  QuestDef(
    id: 'journal',
    title: "Qur'an Journal",
    minWords: 30,
    window: '15:00–22:00',
    questions: [
      'Which ayah struck you today? Write the surah and ayah.',
      'What is your reflection on it, and what does it ask of you?',
      'Self-audit: where do you stand today, and what is one thing you will change?',
    ],
  ),
];

bool questComplete(QuestDef def, List<String> answers) {
  return countWords(answers.join(' ')) >= def.minWords &&
      answers.length == def.questions.length &&
      answers.every((a) => countWords(a) > 0);
}
