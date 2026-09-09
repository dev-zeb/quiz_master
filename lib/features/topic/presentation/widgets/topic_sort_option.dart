enum TopicSortOption {
  recommended,
  titleAscending,
  progressDescending,
  chaptersDescending,
  durationAscending,
}

extension TopicSortOptionX on TopicSortOption {
  String get label => switch (this) {
    TopicSortOption.recommended => 'Recommended',
    TopicSortOption.titleAscending => 'Title: A–Z',
    TopicSortOption.progressDescending => 'Most progress',
    TopicSortOption.chaptersDescending => 'Most chapters',
    TopicSortOption.durationAscending => 'Shortest first',
  };
}
