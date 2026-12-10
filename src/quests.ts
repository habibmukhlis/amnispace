import { countWords } from './words';

export interface QuestDef {
  id: 'anchor' | 'journal';
  title: string;
  minWords: number;
  window: string;
  questions: string[];
}

export const QUESTS: QuestDef[] = [
  {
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
  },
  {
    id: 'journal',
    title: "Qur'an Journal",
    minWords: 30,
    window: '15:00–22:00',
    questions: [
      'Which ayah struck you today? Write the surah and ayah.',
      'What is your reflection on it, and what does it ask of you?',
      'Self-audit: where do you stand today, and what is one thing you will change?',
    ],
  },
];

export function questComplete(def: QuestDef, answers: readonly string[]): boolean {
  return countWords(answers.join(' ')) >= def.minWords && answers.every((a) => countWords(a) > 0);
}
