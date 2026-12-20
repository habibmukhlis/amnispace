/** Versioned localStorage store. All AMMISPACE data stays on-device. */

export type JuzState = 0 | 1 | 2 | 3; // 0 not started, 1 recited, 2 checked, 3 weak spots logged
export type WeakSpotKind = 'hesitation' | 'mutashabihat' | 'mistake' | 'other';

export interface WeakSpot {
  id: string;
  ref: string;
  kind: WeakSpotKind;
  note: string;
  resolved: boolean;
  created: string;
}

export interface QuestEntry {
  answers: string[];
  done: boolean;
  updated: string;
}

export interface AppState {
  version: 1;
  tasks: Record<string, boolean>;
  missedDays: number[];
  juz: Record<string, JuzState>;
  weakSpots: WeakSpot[];
  quests: Record<string, Partial<Record<'anchor' | 'journal', QuestEntry>>>;
  routines: Record<string, Record<string, boolean>>;
}

export const STORAGE_KEY = 'ammispace-v1';

export function seedState(): AppState {
  return {
    version: 1,
    tasks: { 'd1-t1-hizb19': true }, // confirmed done 9 Dec 2026
    missedDays: [],
    juz: {},
    weakSpots: [],
    quests: {},
    routines: {},
  };
}

export interface StorageLike {
  getItem(key: string): string | null;
  setItem(key: string, value: string): void;
  removeItem(key: string): void;
}

const WEAK_SPOT_KINDS = new Set<WeakSpotKind>(['hesitation', 'mutashabihat', 'mistake', 'other']);

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value);
}

function isBooleanRecord(value: unknown): value is Record<string, boolean> {
  return isRecord(value) && Object.values(value).every((v) => typeof v === 'boolean');
}

function isWeakSpot(value: unknown): value is WeakSpot {
  return (
    isRecord(value) &&
    typeof value.id === 'string' &&
    typeof value.ref === 'string' &&
    typeof value.kind === 'string' &&
    WEAK_SPOT_KINDS.has(value.kind as WeakSpotKind) &&
    typeof value.note === 'string' &&
    typeof value.resolved === 'boolean' &&
    typeof value.created === 'string'
  );
}

function isQuestEntry(value: unknown): value is QuestEntry {
  return (
    isRecord(value) &&
    Array.isArray(value.answers) &&
    value.answers.every((a) => typeof a === 'string') &&
    typeof value.done === 'boolean' &&
    typeof value.updated === 'string'
  );
}

function parseAppState(raw: string): AppState | null {
  try {
    const parsed: unknown = JSON.parse(raw);
    if (!isRecord(parsed) || parsed.version !== 1 || !isBooleanRecord(parsed.tasks)) return null;

    const base = seedState();

    if (
      parsed.missedDays !== undefined &&
      (!Array.isArray(parsed.missedDays) ||
        !parsed.missedDays.every((d) => typeof d === 'number' && Number.isInteger(d)))
    ) {
      return null;
    }

    if (
      parsed.juz !== undefined &&
      (!isRecord(parsed.juz) ||
        !Object.values(parsed.juz).every((v) => v === 0 || v === 1 || v === 2 || v === 3))
    ) {
      return null;
    }

    if (
      parsed.weakSpots !== undefined &&
      (!Array.isArray(parsed.weakSpots) || !parsed.weakSpots.every(isWeakSpot))
    ) {
      return null;
    }

    if (
      parsed.quests !== undefined &&
      (!isRecord(parsed.quests) ||
        !Object.values(parsed.quests).every(
          (day) =>
            isRecord(day) &&
            (day.anchor === undefined || isQuestEntry(day.anchor)) &&
            (day.journal === undefined || isQuestEntry(day.journal)),
        ))
    ) {
      return null;
    }

    if (
      parsed.routines !== undefined &&
      (!isRecord(parsed.routines) || !Object.values(parsed.routines).every(isBooleanRecord))
    ) {
      return null;
    }

    return {
      version: 1,
      tasks: parsed.tasks,
      missedDays: (parsed.missedDays as number[] | undefined) ?? base.missedDays,
      juz: (parsed.juz as Record<string, JuzState> | undefined) ?? base.juz,
      weakSpots: (parsed.weakSpots as WeakSpot[] | undefined) ?? base.weakSpots,
      quests: (parsed.quests as AppState['quests'] | undefined) ?? base.quests,
      routines:
        (parsed.routines as Record<string, Record<string, boolean>> | undefined) ?? base.routines,
    };
  } catch {
    return null;
  }
}

export class Store {
  private state: AppState;
  private readonly storage: StorageLike;

  constructor(storage: StorageLike) {
    this.storage = storage;
    this.state = this.load();
  }

  private load(): AppState {
    const raw = this.storage.getItem(STORAGE_KEY);
    if (!raw) return seedState();
    return parseAppState(raw) ?? seedState();
  }

  get(): AppState {
    return this.state;
  }

  update(mutator: (s: AppState) => void): void {
    mutator(this.state);
    this.storage.setItem(STORAGE_KEY, JSON.stringify(this.state));
  }

  exportJSON(): string {
    return JSON.stringify(this.state, null, 2);
  }

  importJSON(json: string): boolean {
    const parsed = parseAppState(json);
    if (!parsed) return false;
    this.state = parsed;
    this.storage.setItem(STORAGE_KEY, JSON.stringify(this.state));
    return true;
  }

  reset(): void {
    this.state = seedState();
    this.storage.removeItem(STORAGE_KEY);
    this.storage.setItem(STORAGE_KEY, JSON.stringify(this.state));
  }
}
