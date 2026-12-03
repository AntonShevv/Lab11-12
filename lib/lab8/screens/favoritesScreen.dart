import 'package:flutter/material.dart';

import '../data/hiveService.dart';
import '../models/post.dart';
import '../widgets.dart';
import 'postDetailScreen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = HiveService.instance;

    return ValueListenableBuilder<int>(
      valueListenable: service.revision,
      builder: (context, _, _) {
        final favorites = service.favoritePosts;
        final user = service.currentUser;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
          children: [
            const Text(
              'Избранное',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              user == null
                  ? 'Выберите пользователя'
                  : '',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 18),
            if (favorites.isEmpty)
              const EmptyState(
                icon: Icons.bookmark_border,
                title: 'Избранное пусто',
                subtitle:
                    '',
              )
            else
              ...favorites.map(
                (post) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _FavoriteTile(post: post),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _FavoriteTile extends StatelessWidget {
  final Post post;

  const _FavoriteTile({required this.post});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PostDetailScreen(postId: post.id)),
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFEDEDED)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              height: 64,
              child: AppImage(
                asset: post.imageAsset,
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${post.authorName} · ${post.location}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${post.likesLabel} лайков',
                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Убрать из избранного',
              onPressed: () => HiveService.instance.removeFavorite(post.id),
              icon: const Icon(
                Icons.bookmark,
                color: Color(0xFFFFC107),
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
