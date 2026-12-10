/** Word counting matching AmniQuest's WritingReflectionConfig.countWords:
 *  whitespace-split tokens that contain at least one letter or digit. */
export function countWords(text: string): number {
  const trimmed = text.trim();
  if (!trimmed) return 0;
  return trimmed.split(/\s+/u).filter((token) => /[\p{L}\p{N}]/u.test(token)).length;
}
