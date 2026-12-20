/// Word counting matching AmniQuest's WritingReflectionConfig.countWords:
/// whitespace-split tokens that contain at least one letter or digit.
int countWords(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return 0;
  final whitespace = RegExp(r'\s+', unicode: true);
  final letterOrDigit = RegExp(r'[\p{L}\p{N}]', unicode: true);
  return trimmed.split(whitespace).where(letterOrDigit.hasMatch).length;
}
