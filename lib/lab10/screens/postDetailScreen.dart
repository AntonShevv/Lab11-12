import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/appBloc.dart';
import '../bloc/appEvent.dart';
import '../bloc/appState.dart';
import '../models/appUser.dart';
import '../models/post.dart';
import '../widgets.dart';
import 'postFormScreen.dart';
import 'profileScreen.dart';

class PostDetailScreen extends StatefulWidget {
  final String postId;

  const PostDetailScreen({super.key, required this.postId});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  late String _selectedImage;

  @override
  void initState() {
    super.initState();
    _selectedImage =
        context.read<AppBloc>().state.postById(widget.postId)?.imageAsset ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AppBloc, AppState>(
      listenWhen: (previous, current) =>
          previous.lastDeletedPostId != current.lastDeletedPostId,
      listener: (context, state) {
        if (state.lastDeletedPostId == widget.postId &&
            Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      },
      child: BlocBuilder<AppBloc, AppState>(
        buildWhen: (previous, current) =>
            previous.posts != current.posts ||
            previous.favorites != current.favorites ||
            previous.currentUserId != current.currentUserId ||
            previous.users != current.users,
        builder: (context, app) {
          final post = app.postById(widget.postId);

          if (post == null) {
            return Scaffold(
              appBar: AppBar(title: const Text('Пост')),
              body: const Center(child: Text('Пост был удалён из Hive')),
            );
          }

          final favorite = app.isFavorite(post.id);
          final image = post.gallery.contains(_selectedImage)
              ? _selectedImage
              : post.imageAsset;

          return Scaffold(
            body: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      AppImage(
                        asset: image,
                        height: 340,
                        width: double.infinity,
                        fallbackColors: const [
                          Color(0xFFFF8A65),
                          Color(0xFFBF360C),
                        ],
                      ),
                      Positioned(
                        top: 48,
                        left: 20,
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 42,
                            height: 42,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios_new,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 48,
                        right: 20,
                        child: CircleIconButton(
                          icon: favorite
                              ? Icons.bookmark
                              : Icons.bookmark_border,
                          color: favorite
                              ? const Color(0xFFFFC107)
                              : Colors.white,
                          onTap: () => context.read<AppBloc>().add(
                            FavoriteToggled(post.id),
                          ),
                          tooltip: favorite
                              ? 'Убрать из избранного'
                              : 'В избранное',
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProfileScreen(
                                userId: post.authorId,
                                embedded: false,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              AvatarImage(asset: post.avatarAsset, size: 44),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      post.authorName,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      post.authorHandle,
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              RoleChip(
                                role:
                                    app.userById(post.authorId)?.role ??
                                    UserRole.user,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            const Icon(
                              Icons.place_outlined,
                              size: 16,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                post.location,
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          post.description,
                          style: const TextStyle(fontSize: 15, height: 1.5),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7F7F7),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              _stat(post.likesLabel, 'Лайки', post.liked),
                              _divider(),
                              _stat(post.sharesLabel, 'Репосты', false),
                              _divider(),
                              _stat(post.commentsLabel, 'Комментарии', false),
                              _divider(),
                              _stat(
                                '${app.favoriteCount(post.id)}',
                                'В избранном',
                                favorite,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                context.read<AppBloc>().add(PostLiked(post)),
                            icon: Icon(
                              post.liked
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              size: 20,
                            ),
                            label: Text(
                              post.liked ? 'Убрать лайк' : 'Поставить лайк',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: post.liked
                                  ? const Color(0xFFFFEBEE)
                                  : const Color(0xFFFF6B35),
                              foregroundColor: post.liked
                                  ? const Color(0xFFE53935)
                                  : Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 26),
                        const Text(
                          'Галерея',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 96,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: post.gallery.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 10),
                            itemBuilder: (context, i) {
                              final asset = post.gallery[i];
                              final active = asset == image;
                              return GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedImage = asset),
                                child: Container(
                                  width: 96,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: active
                                          ? Colors.deepOrange
                                          : Colors.transparent,
                                      width: 2,
                                    ),
                                  ),
                                  child: AppImage(
                                    asset: asset,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        if (app.canManagePosts) ...[
                          const SizedBox(height: 26),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          PostFormScreen(post: post),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 18,
                                  ),
                                  label: const Text('Редактировать'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.black87,
                                    side: const BorderSide(
                                      color: Color(0xFFE0E0E0),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(22),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      _confirmDelete(context, post),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 18,
                                  ),
                                  label: const Text('Удалить'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFFD32F2F),
                                    side: const BorderSide(
                                      color: Color(0xFFFFCDD2),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(22),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _stat(String value, String label, bool highlighted) => Expanded(
    child: Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: highlighted ? Colors.deepOrange : Colors.black87,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
      ],
    ),
  );

  Widget _divider() =>
      Container(height: 26, width: 1, color: const Color(0xFFE0E0E0));

  Future<void> _confirmDelete(BuildContext context, Post post) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Удалить пост?'),
        content: Text(
          'Запись «${post.description}» будет удалена из бокса posts_box вместе '
          'с отметками избранного.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Удалить',
              style: TextStyle(color: Color(0xFFD32F2F)),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (!context.mounted) return;
    context.read<AppBloc>().add(PostDeleted(post.id));
  }
}
