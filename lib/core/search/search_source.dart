import 'package:eiga_v2/core/search/search_models.dart';

typedef SearchFetcher<T> = Future<SearchPage<T>> Function(SearchQuery query);

class SearchSource<T> {
  const SearchSource({
    required this.fetch,
    required this.idOf,
    this.minQueryLength = 2,
    this.debounce = const Duration(milliseconds: 500),
    this.searchOnEmpty = false,
});

  final SearchFetcher<T> fetch;
  final String Function(T) idOf;
  final int  minQueryLength;
  final Duration debounce;
  final bool searchOnEmpty;
}