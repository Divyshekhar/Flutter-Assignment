String formatCategory(String value) {
  if (value == 'All') return value;

  return value
      .split('-')
      .map((word) =>
          word.isEmpty ? word : '${word[0].toUpperCase()}${word.substring(1)}')
      .join(' ');
}
