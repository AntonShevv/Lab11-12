import 'package:equatable/equatable.dart';

import '../models/post.dart';

class SearchState extends Equatable {
  final String query;

  const SearchState({this.query = ''});

  bool get isActive => query.trim().isNotEmpty;

  List<Post> filter(List<Post> posts) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return posts;
    return posts.where((post) {
      return post.description.toLowerCase().contains(q) ||
          post.location.toLowerCase().contains(q) ||
          post.authorName.toLowerCase().contains(q) ||
          post.authorHandle.toLowerCase().contains(q);
    }).toList();
  }

  @override
  List<Object?> get props => [query];
}
