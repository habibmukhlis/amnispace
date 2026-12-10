/** Routine module registry — add a new tracker by registering a module here.
 *  A module renders a daily card; its tick state is stored per-date in state.routines. */
import type { AppState } from '../store';

export interface RoutineModule {
  id: string;
  title: string;
  description: string;
  /** HTML for today's card body. `done` reflects today's tick. */
  renderCard(done: boolean): string;
}

const modules: RoutineModule[] = [];

export function registerModule(m: RoutineModule): void {
  if (!modules.some((x) => x.id === m.id)) modules.push(m);
}

export function listModules(): readonly RoutineModule[] {
  return modules;
}

export function routineDone(state: AppState, date: string, moduleId: string): boolean {
  return state.routines[date]?.[moduleId] ?? false;
}
