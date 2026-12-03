import 'package:flutter/foundation.dart';

import '../models/post.dart';

class SearchState extends ChangeNotifier {
  String _query = '';

  String get query => _query;

  bool get isActive => _query.trim().isNotEmpty;

  void setQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  void clear() => setQuery('');

  List<Post> filter(List<Post> posts) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return posts;
    return posts.where((post) {
      return post.description.toLowerCase().contains(q) ||
          post.location.toLowerCase().contains(q) ||
          post.authorName.toLowerCase().contains(q) ||
          post.authorHandle.toLowerCase().contains(q);
    }).toList();
  }
}
