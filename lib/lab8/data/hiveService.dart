import 'dart:convert';
import 'dart:math';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../models/appUser.dart';
import '../models/favoriteItem.dart';
import '../models/post.dart';
import 'adapters.dart';

class WrongKeyResult {
  final bool failed;
  final String message;
  final int readableItems;
  final String wrongKeyPreview;
  final String correctKeyPreview;

  const WrongKeyResult({
    required this.failed,
    required this.message,
    required this.readableItems,
    required this.wrongKeyPreview,
    required this.correctKeyPreview,
  });
}

class CompressionStats {
  final int rawBytes;
  final int compressedBytes;
  final int items;
  final String createdAt;

  const CompressionStats({
    required this.rawBytes,
    required this.compressedBytes,
    required this.items,
    required this.createdAt,
  });

  int get savedBytes => rawBytes - compressedBytes;

  double get ratio => rawBytes == 0 ? 1 : compressedBytes / rawBytes;

  String get ratioLabel => '${(ratio * 100).toStringAsFixed(1)}%';
}

class HiveService {
  HiveService._();

  static final HiveService instance = HiveService._();

  static const String userBoxName = 'users_box';
  static const String postBoxName = 'posts_box';
  static const String favoriteBoxName = 'favorites_box';
  static const String compressedBoxName = 'posts_gzip_box';
  static const String metaBoxName = 'app_meta';

  static const String _keyName = 'hive_aes_key_v1';
  static const String _wrongKeyName = 'hive_aes_key_wrong_v1';

  static const List<String> imageAssets = [
    'assets/images/flower.jpg',
    'assets/images/flower_new.jpg',
    'assets/images/flower_new_2.jpg',
    'assets/images/flower_new_3.jpg',
    'assets/images/pinkfflower.jpg',
    'assets/images/sofa_1.jpg',
    'assets/images/sofa_2.jpg',
    'assets/images/flower_profile.jpg',
  ];

  static const List<String> avatarAssets = [
    'assets/images/man_1.jpg',
    'assets/images/man_2.jpg',
    'assets/images/man_3.jpg',
    'assets/images/man_4.jpg',
    'assets/images/woman_1.jpg',
    'assets/images/woman_2.jpg',
    'assets/images/woman_3.jpg',
    'assets/images/woman_4.jpg',
  ];

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  late Box<AppUser> _usersBox;
  late Box<Post> _postsBox;
  late Box<FavoriteItem> _favoritesBox;
  late Box<dynamic> _compressedBox;
  late Box<dynamic> _metaBox;

  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  String? _currentUserId;
  bool _keyInSecureStorage = true;

  Box<AppUser> get usersBox => _usersBox;
  Box<Post> get postsBox => _postsBox;
  Box<FavoriteItem> get favoritesBox => _favoritesBox;
  Box<dynamic> get compressedBox => _compressedBox;

  bool get keyStoredInSecureStorage => _keyInSecureStorage;

  AppUser? get currentUser =>
      _currentUserId == null ? null : _usersBox.get(_currentUserId);

  String? get currentUserId => _currentUserId;

  bool get canManagePosts => currentUser?.canManagePosts ?? false;

  List<AppUser> get users {
    final list = _usersBox.values.toList();
    list.sort((a, b) => a.role.index.compareTo(b.role.index));
    return list;
  }

  List<Post> get posts {
    final list = _postsBox.values.toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  List<Post> postsOf(String userId) =>
      posts.where((p) => p.authorId == userId).toList();

  void _bump() => revision.value++;

  Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(AppUserAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(PostAdapter());
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(FavoriteItemAdapter());
    }

    await _openBoxes();
    if (_usersBox.isEmpty) await _seedUsers();
    if (_postsBox.isEmpty) await _seedPosts();

    final storedUser = _metaBox.get('currentUserId') as String?;
    if (storedUser != null && _usersBox.containsKey(storedUser)) {
      _currentUserId = storedUser;
    }
    _bump();
  }

  Future<void> _openBoxes() async {
    _metaBox = await Hive.openBox(metaBoxName);
    final key = await _loadOrCreateKey();
    final cipher = HiveAesCipher(key);
    _usersBox = await Hive.openBox<AppUser>(userBoxName);
    _postsBox = await Hive.openBox<Post>(postBoxName, encryptionCipher: cipher);
    _favoritesBox = await Hive.openBox<FavoriteItem>(
      favoriteBoxName,
      encryptionCipher: cipher,
    );
    _compressedBox = await Hive.openBox(
      compressedBoxName,
      encryptionCipher: cipher,
    );
  }

  List<int> _randomKey() {
    final random = Random.secure();
    return List<int>.generate(32, (_) => random.nextInt(256));
  }

  Future<List<int>> _loadOrCreateKey() async {
    final stored = await _readSecret(_keyName);
    if (stored != null) {
      final bytes = base64Decode(stored);
      if (bytes.length == 32) return bytes;
    }
    final key = _randomKey();
    await _writeSecret(_keyName, base64Encode(key));
    return key;
  }

  Future<List<int>> _loadOrCreateWrongKey() async {
    final stored = await _readSecret(_wrongKeyName);
    if (stored != null) return base64Decode(stored);
    final key = _randomKey();
    await _writeSecret(_wrongKeyName, base64Encode(key));
    return key;
  }

  Future<String?> _readSecret(String name) async {
    try {
      final value = await _secureStorage.read(key: name);
      if (value != null) {
        _keyInSecureStorage = true;
        return value;
      }
    } on Object catch (error) {
      _keyInSecureStorage = false;
      debugPrint('flutter_secure_storage недоступен: $error');
    }
    return _metaBox.get('secret_$name') as String?;
  }

  Future<void> _writeSecret(String name, String value) async {
    try {
      await _secureStorage.write(key: name, value: value);
      _keyInSecureStorage = true;
    } on Object catch (error) {
      _keyInSecureStorage = false;
      debugPrint('flutter_secure_storage: запись не удалась ($error)');
      await _metaBox.put('secret_$name', value);
    }
  }

  Future<String> correctKeyPreview() async {
    final key = await _loadOrCreateKey();
    return '${base64Encode(key)}';
  }

  Future<String> wrongKeyPreview() async {
    final key = await _loadOrCreateWrongKey();
    return '${base64Encode(key)}';
  }

  String get keyStorageLabel => _keyInSecureStorage
      ? 'flutter_secure_storage'
      : 'служебный Hive-бокс (fallback)';

  Future<void> selectUser(String userId) async {
    _currentUserId = userId;
    await _metaBox.put('currentUserId', userId);
    _bump();
  }

  Future<void> logout() async {
    _currentUserId = null;
    await _metaBox.delete('currentUserId');
    _bump();
  }

  Future<void> updateUserRole(String userId, UserRole role) async {
    final user = _usersBox.get(userId);
    if (user == null) return;
    await _usersBox.put(userId, user.copyWith(role: role));
    _bump();
  }

  Future<Post> createPost({
    required String description,
    required String location,
    required String imageAsset,
    required int likes,
    required int shares,
    required int comments,
  }) async {
    final author = currentUser;
    if (author == null) {
      throw StateError('Сначала выберите пользователя');
    }
    if (!author.canManagePosts) {
      throw StateError('Недостаточно прав: нужна роль admin');
    }
    final id = 'post_${DateTime.now().microsecondsSinceEpoch}';
    final post = Post(
      id: id,
      authorId: author.id,
      authorName: author.name,
      authorHandle: author.handle,
      avatarAsset: author.avatarAsset,
      imageAsset: imageAsset,
      description: description,
      location: location,
      likes: likes,
      shares: shares,
      comments: comments,
      liked: false,
      gallery: [
        imageAsset,
        ...imageAssets.where((a) => a != imageAsset).take(3),
      ],
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
    await _postsBox.put(id, post);
    _bump();
    return post;
  }

  Future<void> updatePost(Post post) async {
    if (!canManagePosts) {
      throw StateError('Недостаточно прав для редактирования');
    }
    await _postsBox.put(post.id, post);
    _bump();
  }

  Future<void> deletePost(String postId) async {
    if (!canManagePosts) {
      throw StateError('Недостаточно прав для удаления');
    }
    await _postsBox.delete(postId);
    for (final favorite
        in _favoritesBox.values.where((f) => f.postId == postId).toList()) {
      await _favoritesBox.delete(favorite.id);
    }
    _bump();
  }

  Future<void> toggleLike(Post post) async {
    final updated = post.liked
        ? post.copyWith(liked: false, likes: max(0, post.likes - 1))
        : post.copyWith(liked: true, likes: post.likes + 1);
    await _postsBox.put(post.id, updated);
    _bump();
  }

  bool isFavorite(String postId) {
    final userId = _currentUserId;
    if (userId == null) return false;
    return _favoritesBox.containsKey(FavoriteItem.buildId(userId, postId));
  }

  Future<void> toggleFavorite(String postId) async {
    final userId = _currentUserId;
    if (userId == null) return;
    final id = FavoriteItem.buildId(userId, postId);
    if (_favoritesBox.containsKey(id)) {
      await _favoritesBox.delete(id);
    } else {
      await _favoritesBox.put(
        id,
        FavoriteItem(
          id: id,
          userId: userId,
          postId: postId,
          addedAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );
    }
    _bump();
  }

  Future<void> removeFavorite(String postId) => toggleFavorite(postId);

  List<Post> get favoritePosts {
    final userId = _currentUserId;
    if (userId == null) return const [];
    return favoritesOf(userId);
  }

  List<Post> favoritesOf(String userId) {
    final favorites =
        _favoritesBox.values.where((f) => f.userId == userId).toList()
          ..sort((a, b) => b.addedAt.compareTo(a.addedAt));
    return favorites
        .map((f) => _postsBox.get(f.postId))
        .whereType<Post>()
        .toList();
  }

  int favoriteCount(String postId) =>
      _favoritesBox.values.where((f) => f.postId == postId).length;

  Future<WrongKeyResult> readWithWrongKey() async {
    final wrongKey = await _loadOrCreateWrongKey();
    final correctKey = await _loadOrCreateKey();
    final wrongPreview = '${base64Encode(wrongKey)}';
    final correctPreview = '${base64Encode(correctKey)}';

    await Hive.close();

    var failed = false;
    var readable = 0;
    var message = '';

    try {
      final box = await Hive.openBox<Post>(
        postBoxName,
        encryptionCipher: HiveAesCipher(wrongKey),
      );
      try {
        readable = box.values.length;
        message =
            'Ключ не подошёл';
        failed = true;
      } on Object catch (error) {
        failed = true;
        message = 'Чтение с неправильным ключом завершилось ошибкой: $error';
      }
      await box.close();
    } on Object catch (error) {
      failed = true;
      message =
          '$error. ';
    } finally {
      await _openBoxes();
      _bump();
    }

    return WrongKeyResult(
      failed: failed,
      message: message,
      readableItems: readable,
      wrongKeyPreview: wrongPreview,
      correctKeyPreview: correctPreview,
    );
  }

  Future<CompressionStats> compressPosts() async {
    final raw = utf8.encode(
      jsonEncode(_postsBox.values.map((post) => post.toJson()).toList()),
    );
    final compressed = GZipEncoder().encodeBytes(raw);
    final createdAt = DateTime.now().toIso8601String();

    await _compressedBox.clear();
    await _compressedBox.put('snapshot', compressed);
    await _compressedBox.put('rawBytes', raw.length);
    await _compressedBox.put('compressedBytes', compressed.length);
    await _compressedBox.put('items', _postsBox.length);
    await _compressedBox.put('createdAt', createdAt);

    _bump();
    return CompressionStats(
      rawBytes: raw.length,
      compressedBytes: compressed.length,
      items: _postsBox.length,
      createdAt: createdAt,
    );
  }

  CompressionStats? get lastCompression {
    final raw = _compressedBox.get('rawBytes') as int?;
    final compressed = _compressedBox.get('compressedBytes') as int?;
    if (raw == null || compressed == null) return null;
    return CompressionStats(
      rawBytes: raw,
      compressedBytes: compressed,
      items: (_compressedBox.get('items') as int?) ?? 0,
      createdAt: (_compressedBox.get('createdAt') as String?) ?? '',
    );
  }

  String? readCompressedSnapshot() {
    final snapshot = _compressedBox.get('snapshot');
    if (snapshot is! List) return null;
    final bytes = snapshot.cast<int>();
    return utf8.decode(GZipDecoder().decodeBytes(bytes));
  }

  Future<void> _seedUsers() async {
    final users = [
      const AppUser(
        id: 'u_admin',
        name: 'Alex Carter',
        handle: '@alex_carter',
        avatarAsset: 'assets/images/man_1.jpg',
        bio: 'Администратор сообщества: публикую и модерирую контент.',
        role: UserRole.admin,
      ),
      const AppUser(
        id: 'u_manager',
        name: 'Jennie Star',
        handle: '@jennie_star',
        avatarAsset: 'assets/images/woman_1.jpg',
        bio: 'Люблю цветы и мягкий свет.',
        role: UserRole.user,
      ),
      const AppUser(
        id: 'u_user',
        name: 'Nathan Rusl',
        handle: '@nathan_rusl',
        avatarAsset: 'assets/images/woman_2.jpg',
        bio: "Nature's beauty is the best remedy for a restless soul.",
        role: UserRole.user,
      ),
      const AppUser(
        id: 'u_rachel',
        name: 'Rachel Flowear',
        handle: '@rachelflow',
        avatarAsset: 'assets/images/man_2.jpg',
        bio: 'Люблю озёра и тишину.',
        role: UserRole.user,
      ),
      const AppUser(
        id: 'u_sofia',
        name: 'Sofia Lane',
        handle: '@sofia_lane',
        avatarAsset: 'assets/images/woman_3.jpg',
        bio: 'Городские вечера и тёплый свет.',
        role: UserRole.user,
      ),
    ];
    for (final user in users) {
      await _usersBox.put(user.id, user);
    }
  }

  Future<void> _seedPosts() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    const hour = 3600 * 1000;
    final seeds = [
      Post(
        id: 'p_1',
        authorId: 'u_user',
        authorName: 'Nathan Rusl',
        authorHandle: '@nathan_rusl',
        avatarAsset: 'assets/images/woman_2.jpg',
        imageAsset: 'assets/images/flower.jpg',
        description: "Nature's beauty is the best remedy for a restless soul #findYourPeace",
        location: 'Альпы, Швейцария',
        likes: 12300,
        shares: 250,
        comments: 100,
        liked: false,
        gallery: [
          'assets/images/sofa_2.jpg',
          'assets/images/woman_3.jpg',
          'assets/images/flower.jpg',
          'assets/images/sofa_1.jpg',
        ],
        createdAt: now - hour,
      ),
      Post(
        id: 'p_2',
        authorId: 'u_manager',
        authorName: 'Jennie Star',
        authorHandle: '@jennie_star',
        avatarAsset: 'assets/images/woman_1.jpg',
        imageAsset: 'assets/images/flower_new.jpg',
        description: 'Soft petals, warm light #flowerpower',
        location: 'Киото, Япония',
        likes: 8100,
        shares: 180,
        comments: 64,
        liked: false,
        gallery: [
          'assets/images/pinkfflower.jpg',
          'assets/images/flower_new.jpg',
          'assets/images/woman_4.jpg',
          'assets/images/sofa_2.jpg',
        ],
        createdAt: now - 2 * hour,
      ),
      Post(
        id: 'p_3',
        authorId: 'u_rachel',
        authorName: 'Rachel Flowear',
        authorHandle: '@rachelflow',
        avatarAsset: 'assets/images/man_2.jpg',
        imageAsset: 'assets/images/flower_new_2.jpg',
        description: 'Lakeside view',
        location: 'Осло, Норвегия',
        likes: 3100,
        shares: 110,
        comments: 45,
        liked: false,
        gallery: [
          'assets/images/woman_2.jpg',
          'assets/images/woman_3.jpg',
          'assets/images/sofa_2.jpg',
          'assets/images/flower_new.jpg',
        ],
        createdAt: now - 3 * hour,
      ),
      Post(
        id: 'p_4',
        authorId: 'u_sofia',
        authorName: 'Sofia Lane',
        authorHandle: '@sofia_lane',
        avatarAsset: 'assets/images/woman_3.jpg',
        imageAsset: 'assets/images/flower_new_3.jpg',
        description: 'City evening',
        location: 'Прага, Чехия',
        likes: 2700,
        shares: 95,
        comments: 38,
        liked: false,
        gallery: [
          'assets/images/woman_3.jpg',
          'assets/images/sofa_1.jpg',
          'assets/images/woman_1.jpg',
          'assets/images/sofa_2.jpg',
        ],
        createdAt: now - 4 * hour,
      ),
      Post(
        id: 'p_5',
        authorId: 'u_user',
        authorName: 'Nathan Rusl',
        authorHandle: '@nathan_rusl',
        avatarAsset: 'assets/images/woman_2.jpg',
        imageAsset: 'assets/images/sofa_1.jpg',
        description: 'Hay & sunshine',
        location: 'Тоскана, Италия',
        likes: 2100,
        shares: 60,
        comments: 25,
        liked: false,
        gallery: [
          'assets/images/woman_4.jpg',
          'assets/images/sofa_2.jpg',
          'assets/images/woman_2.jpg',
          'assets/images/flower_new.jpg',
        ],
        createdAt: now - 5 * hour,
      ),
      Post(
        id: 'p_6',
        authorId: 'u_admin',
        authorName: 'Alex Carter',
        authorHandle: '@alex_carter',
        avatarAsset: 'assets/images/man_1.jpg',
        imageAsset: 'assets/images/pinkfflower.jpg',
        description: 'Studio light, quiet mood',
        location: 'Берлин, Германия',
        likes: 1240,
        shares: 40,
        comments: 18,
        liked: false,
        gallery: [
          'assets/images/man_1.jpg',
          'assets/images/flower_new.jpg',
          'assets/images/sofa_1.jpg',
          'assets/images/sofa_2.jpg',
        ],
        createdAt: now - 6 * hour,
      ),
    ];
    for (final post in seeds) {
      await _postsBox.put(post.id, post);
    }
  }
}
