import 'package:hive_ce/hive_ce.dart';

import '../models/appUser.dart';
import '../models/favoriteItem.dart';
import '../models/post.dart';

class AppUserAdapter extends TypeAdapter<AppUser> {
  @override
  final int typeId = 1;

  @override
  AppUser read(BinaryReader reader) {
    final name = reader.readString();
    final handle = reader.readString();
    final avatarAsset = reader.readString();
    final bio = reader.readString();
    final role = reader.readString();
    return AppUser(
      id: reader.readString(),
      name: name,
      handle: handle,
      avatarAsset: avatarAsset,
      bio: bio,
      role: UserRole.values.firstWhere(
        (r) => r.name == role,
        orElse: () => UserRole.user,
      ),
    );
  }

  @override
  void write(BinaryWriter writer, AppUser obj) {
    writer
      ..writeString(obj.name)
      ..writeString(obj.handle)
      ..writeString(obj.avatarAsset)
      ..writeString(obj.bio)
      ..writeString(obj.role.name)
      ..writeString(obj.id);
  }
}

class PostAdapter extends TypeAdapter<Post> {
  @override
  final int typeId = 2;

  @override
  Post read(BinaryReader reader) {
    return Post(
      id: reader.readString(),
      authorId: reader.readString(),
      authorName: reader.readString(),
      authorHandle: reader.readString(),
      avatarAsset: reader.readString(),
      imageAsset: reader.readString(),
      description: reader.readString(),
      location: reader.readString(),
      likes: reader.readInt(),
      shares: reader.readInt(),
      comments: reader.readInt(),
      liked: reader.readBool(),
      gallery: reader.readList().cast<String>(),
      createdAt: reader.readInt(),
    );
  }

  @override
  void write(BinaryWriter writer, Post obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.authorId)
      ..writeString(obj.authorName)
      ..writeString(obj.authorHandle)
      ..writeString(obj.avatarAsset)
      ..writeString(obj.imageAsset)
      ..writeString(obj.description)
      ..writeString(obj.location)
      ..writeInt(obj.likes)
      ..writeInt(obj.shares)
      ..writeInt(obj.comments)
      ..writeBool(obj.liked)
      ..writeList(obj.gallery)
      ..writeInt(obj.createdAt);
  }
}

class FavoriteItemAdapter extends TypeAdapter<FavoriteItem> {
  @override
  final int typeId = 3;

  @override
  FavoriteItem read(BinaryReader reader) {
    return FavoriteItem(
      id: reader.readString(),
      userId: reader.readString(),
      postId: reader.readString(),
      addedAt: reader.readInt(),
    );
  }

  @override
  void write(BinaryWriter writer, FavoriteItem obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.userId)
      ..writeString(obj.postId)
      ..writeInt(obj.addedAt);
  }
}
