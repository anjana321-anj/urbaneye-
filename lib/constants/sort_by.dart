/// Sorting options for citizen feed and admin report lists.
enum SortByOption {
  newest,
  oldest,
  mostUpvoted,
  nearestLocation,
}

extension SortByOptionX on SortByOption {
  String get label {
    switch (this) {
      case SortByOption.newest:
        return 'Newest First';
      case SortByOption.oldest:
        return 'Oldest First';
      case SortByOption.mostUpvoted:
        return 'Most Upvoted ("I face this too")';
      case SortByOption.nearestLocation:
        return 'Nearest to Me';
    }
  }
}
