import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/appBloc.dart';
import '../bloc/appState.dart';
import '../models/appUser.dart';
import '../models/post.dart';
import '../widgets.dart';
import 'favoritesScreen.dart';
import 'postDetailScreen.dart';
import 'securityScreen.dart';

class ProfileScreen extends StatefulWidget {
  final String? userId;
  final bool embedded;

  const ProfileScreen({super.key, this.userId, this.embedded = true});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppBloc, AppState>(
      buildWhen: (previous, current) =>
          previous.posts != current.posts ||
          previous.favorites != current.favorites ||
          previous.users != current.users ||
          previous.currentUserId != current.currentUserId,
      builder: (context, app) {
        final user = widget.userId == null
            ? app.currentUser
            : app.userById(widget.userId!);

        final content = user == null
            ? const Center(child: Text('Пользователь не выбран'))
            : _buildProfile(context, app, user);

        if (widget.embedded) return content;
        return Scaffold(body: content);
      },
    );
  }

  Widget _buildProfile(BuildContext context, AppState app, AppUser user) {
    final isOwn = user.id == app.currentUserId;
    final posts = app.postsOf(user.id);
    final saved = app.favoritesOf(user.id);
    final likes = posts.fold<int>(0, (sum, post) => sum + post.likes);
    final cover = posts.isNotEmpty ? posts.first.imageAsset : user.avatarAsset;
    final gallery = posts.expand((post) => post.gallery).toList();

    return SingleChildScrollView(
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              AppImage(
                asset: cover,
                height: 280,
                width: double.infinity,
                fallbackColors: const [Color(0xFFFF8A65), Color(0xFFBF360C)],
              ),
              if (Navigator.canPop(context))
                Positioned(
                  top: 50,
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
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              Positioned(
                bottom: -50,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: AvatarImage(
                    asset: user.avatarAsset,
                    size: 104,
                    bgColor: const Color(0xFFFFCCBC),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 65),

          Text(
            user.name,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            user.handle,
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 10),
          RoleChip(role: user.role),
          const SizedBox(height: 20),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Row(
              children: [
                Expanded(child: _stat('${posts.length}', 'Posts')),
                _vDivider(),
                Expanded(child: _stat('${saved.length}', 'Saved')),
                _vDivider(),
                Expanded(child: _stat(formatCount(likes), 'Likes')),
              ],
            ),
          ),
          const SizedBox(height: 25),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 70),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: ElevatedButton(
                      onPressed: isOwn
                          ? () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => Scaffold(
                                  appBar: AppBar(
                                    backgroundColor: Colors.white,
                                    elevation: 0,
                                    title: const Text('Избранное'),
                                  ),
                                  body: const FavoritesScreen(),
                                ),
                              ),
                            )
                          : () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF6B35),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Follow',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: ElevatedButton(
                      onPressed: isOwn
                          ? () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SecurityScreen(),
                              ),
                            )
                          : () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF0F0F0),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Message',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),

          LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth / 3;
              return Column(
                children: [
                  Row(
                    children: [
                      _tabLabel('Videos', 0, w),
                      _tabLabel('Collections', 1, w),
                      _tabLabel('Saved', 2, w),
                    ],
                  ),
                  Stack(
                    children: [
                      Container(
                        height: 2,
                        width: double.infinity,
                        color: const Color(0xFFE0E0E0),
                      ),
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        left: _tab * w,
                        top: 0,
                        child: Container(
                          height: 2,
                          width: w,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 15),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
            child: _tabContent(posts: posts, gallery: gallery, saved: saved),
          ),
        ],
      ),
    );
  }

  Widget _tabContent({
    required List<Post> posts,
    required List<String> gallery,
    required List<Post> saved,
  }) {
    if (_tab == 2) {
      if (saved.isEmpty) {
        return const EmptyState(
          icon: Icons.bookmark_border,
          title: 'Избранное пусто',
          subtitle:
              'Откройте пост и нажмите закладку — запись сохранится '
              'для пользователя в Hive.',
        );
      }
      return _grid(
        saved
            .map((post) => _gridItem(post.imageAsset, post.likesLabel, post.id))
            .toList(),
      );
    }

    if (_tab == 1) {
      if (gallery.isEmpty) {
        return const EmptyState(
          icon: Icons.photo_library_outlined,
          title: 'Галерея пуста',
          subtitle: 'Добавьте пост — его изображения попадут в коллекции.',
        );
      }
      final owner = posts.isEmpty ? null : posts.first;
      return _grid(
        gallery
            .take(8)
            .map((asset) => _gridItem(asset, '', owner?.id ?? ''))
            .toList(),
      );
    }

    if (posts.isEmpty) {
      return const EmptyState(
        icon: Icons.photo_library_outlined,
        title: 'Постов пока нет',
        subtitle:
            'Администратор может добавить пост центральной '
            'кнопкой «+» внизу экрана.',
      );
    }

    return _grid(
      posts
          .map((post) => _gridItem(post.imageAsset, post.likesLabel, post.id))
          .toList(),
    );
  }

  Widget _grid(List<Widget> children) => GridView.count(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    crossAxisCount: 2,
    crossAxisSpacing: 14,
    mainAxisSpacing: 14,
    childAspectRatio: 0.85,
    children: children,
  );

  Widget _gridItem(String asset, String views, String postId) =>
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: postId.isEmpty
            ? null
            : () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PostDetailScreen(postId: postId),
                ),
              ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppImage(
              asset: asset,
              borderRadius: BorderRadius.circular(18),
              fallbackColors: const [Color(0xFFFF8A65), Color(0xFFBF360C)],
            ),
            if (views.isNotEmpty)
              Positioned(
                bottom: 10,
                left: 10,
                child: Row(
                  children: [
                    const Icon(Icons.favorite, color: Colors.white, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      views,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );

  Widget _tabLabel(String t, int i, double w) {
    final active = _tab == i;
    return SizedBox(
      width: w,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _tab = i),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            t,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: active ? FontWeight.bold : FontWeight.normal,
              color: active ? Colors.black : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }

  Widget _stat(String count, String label) => Column(
    children: [
      Text(
        count,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 4),
      Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
    ],
  );

  Widget _vDivider() =>
      Container(height: 40, width: 1, color: const Color(0xFFE0E0E0));
}
