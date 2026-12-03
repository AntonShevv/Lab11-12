import 'package:flutter/material.dart';

import '../data/hiveService.dart';
import '../models/appUser.dart';
import '../models/post.dart';
import '../widgets.dart';
import 'postDetailScreen.dart';
import 'postFormScreen.dart';
import 'profileScreen.dart';
import 'securityScreen.dart';

class DiscoverScreen extends StatelessWidget {
  final VoidCallback onOpenProfile;

  const DiscoverScreen({super.key, required this.onOpenProfile});

  @override
  Widget build(BuildContext context) {
    final service = HiveService.instance;

    return ValueListenableBuilder<int>(
      valueListenable: service.revision,
      builder: (context, _, _) {
        final user = service.currentUser;
        final posts = service.posts;

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onOpenProfile,
                    child: AvatarImage(
                      asset: user?.avatarAsset,
                      size: 44,
                      bgColor: Colors.deepOrange,
                    ),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _showAccountSheet(context),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFFF0F0F0),
                      ),
                      child: const Icon(Icons.notifications_none, size: 24),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),

              const Text(
                'Discover',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 25),

              SizedBox(
                height: 95,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: service.users.length + 1,
                  itemBuilder: (context, i) {
                    if (i == 0) return _addStory(context);
                    return _story(context, service.users[i - 1]);
                  },
                ),
              ),
              const SizedBox(height: 20),

              if (posts.isEmpty)
                EmptyState(
                  icon: Icons.photo_library_outlined,
                  title: 'В Hive пока нет постов',
                  subtitle:
                      'Администратор может добавить пост',
                  actionLabel: service.canManagePosts ? 'Добавить пост' : null,
                  onAction: service.canManagePosts
                      ? () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PostFormScreen(),
                          ),
                        )
                      : null,
                )
              else
                ...posts.map(
                  (post) => Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: PostCard(
                      post: post,
                      onTap: () => _openPost(context, post),
                      onLike: () => service.toggleLike(post),
                    ),
                  ),
                ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  void _openPost(BuildContext context, Post post) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PostDetailScreen(postId: post.id)),
    );
  }

  Widget _addStory(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 14),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (!HiveService.instance.canManagePosts) {
          showAppSnack(context, 'Добавлять посты может только администратор');
          return;
        }
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PostFormScreen()),
        );
      },
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFFFF3E0),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: const Icon(Icons.add, color: Colors.deepOrange, size: 28),
          ),
          const SizedBox(height: 6),
          const Text('Add story', style: TextStyle(fontSize: 11)),
        ],
      ),
    ),
  );

  Widget _story(BuildContext context, AppUser user) => Padding(
    padding: const EdgeInsets.only(right: 10),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProfileScreen(userId: user.id, embedded: false),
        ),
      ),
      child: Column(
        children: [
          AvatarImage(
            asset: user.avatarAsset,
            size: 60,
            borderColor: Colors.deepOrange,
            borderWidth: 2,
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 66,
            child: Text(
              user.name.split(' ').first,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    ),
  );

  void _showAccountSheet(BuildContext context) {
    final service = HiveService.instance;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.lock_outline),
              title: const Text('Ключи и сжатие данных'),
              onTap: () {
                Navigator.pop(sheetContext);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SecurityScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.swap_horiz),
              title: const Text('Сменить пользователя'),
              onTap: () {
                Navigator.pop(sheetContext);
                service.logout();
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
