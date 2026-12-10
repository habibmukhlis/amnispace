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

export class Store {
  private state: AppState;
  private readonly storage: StorageLike;

  constructor(storage: StorageLike) {
    this.storage = storage;
    this.state = this.load();
  }

  private load(): AppState {
    try {
      const raw = this.storage.getItem(STORAGE_KEY);
      if (!raw) return seedState();
      const parsed = JSON.parse(raw) as Partial<AppState>;
      if (parsed.version !== 1) return seedState();
      return { ...seedState(), ...parsed, version: 1 };
    } catch {
      return seedState();
    }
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
    try {
      const parsed = JSON.parse(json) as Partial<AppState>;
      if (parsed.version !== 1 || typeof parsed.tasks !== 'object' || parsed.tasks === null)
        return false;
      this.state = { ...seedState(), ...parsed, version: 1 };
      this.storage.setItem(STORAGE_KEY, JSON.stringify(this.state));
      return true;
    } catch {
      return false;
    }
  }

  reset(): void {
    this.state = seedState();
    this.storage.removeItem(STORAGE_KEY);
    this.storage.setItem(STORAGE_KEY, JSON.stringify(this.state));
  }
}
