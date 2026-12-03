String formatCount(int value) {
  if (value < 1000) return '$value';
  if (value < 1000000) {
    final k = value / 1000;
    return '${k.toStringAsFixed(k >= 10 ? 0 : 1)}K';
  }
  final m = value / 1000000;
  return '${m.toStringAsFixed(1)}M';
}

class Post {
  final String id;
  final String authorId;
  final String authorName;
  final String authorHandle;
  final String avatarAsset;
  final String imageAsset;
  final String description;
  final String location;
  final int likes;
  final int shares;
  final int comments;
  final bool liked;
  final List<String> gallery;
  final int createdAt;

  const Post({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.authorHandle,
    required this.avatarAsset,
    required this.imageAsset,
    required this.description,
    required this.location,
    required this.likes,
    required this.shares,
    required this.comments,
    required this.liked,
    required this.gallery,
    required this.createdAt,
  });

  String get likesLabel => formatCount(likes);
  String get sharesLabel => formatCount(shares);
  String get commentsLabel => formatCount(comments);

  Post copyWith({
    String? authorId,
    String? authorName,
    String? authorHandle,
    String? avatarAsset,
    String? imageAsset,
    String? description,
    String? location,
    int? likes,
    int? shares,
    int? comments,
    bool? liked,
    List<String>? gallery,
    int? createdAt,
  }) {
    return Post(
      id: id,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorHandle: authorHandle ?? this.authorHandle,
      avatarAsset: avatarAsset ?? this.avatarAsset,
      imageAsset: imageAsset ?? this.imageAsset,
      description: description ?? this.description,
      location: location ?? this.location,
      likes: likes ?? this.likes,
      shares: shares ?? this.shares,
      comments: comments ?? this.comments,
      liked: liked ?? this.liked,
      gallery: gallery ?? this.gallery,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'authorId': authorId,
    'authorName': authorName,
    'authorHandle': authorHandle,
    'avatarAsset': avatarAsset,
    'imageAsset': imageAsset,
    'description': description,
    'location': location,
    'likes': likes,
    'shares': shares,
    'comments': comments,
    'liked': liked,
    'gallery': gallery,
    'createdAt': createdAt,
  };

  factory Post.fromJson(Map<String, dynamic> json) => Post(
    id: json['id'] as String,
    authorId: json['authorId'] as String,
    authorName: json['authorName'] as String,
    authorHandle: json['authorHandle'] as String,
    avatarAsset: json['avatarAsset'] as String,
    imageAsset: json['imageAsset'] as String,
    description: json['description'] as String,
    location: json['location'] as String,
    likes: json['likes'] as int,
    shares: json['shares'] as int,
    comments: json['comments'] as int,
    liked: json['liked'] as bool,
    gallery: (json['gallery'] as List).cast<String>(),
    createdAt: json['createdAt'] as int,
  );
}
