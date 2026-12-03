import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/appBloc.dart';
import '../bloc/appEvent.dart';
import '../bloc/appState.dart';
import '../bloc/searchBloc.dart';
import '../bloc/searchEvent.dart';
import '../bloc/searchState.dart';
import '../models/appUser.dart';
import '../models/post.dart';
import '../widgets.dart';
import 'postDetailScreen.dart';
import 'postFormScreen.dart';
import 'profileScreen.dart';
import 'securityScreen.dart';

class DiscoverScreen extends StatefulWidget {
  final VoidCallback onOpenProfile;

  const DiscoverScreen({super.key, required this.onOpenProfile});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _syncController(String query) {
    if (_searchController.text == query) return;
    _searchController.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SearchBloc, SearchState>(
      listenWhen: (previous, current) => previous.query != current.query,
      listener: (context, state) => _syncController(state.query),
      child: BlocBuilder<AppBloc, AppState>(
        builder: (context, app) {
          final user = app.currentUser;

          return BlocBuilder<SearchBloc, SearchState>(
            builder: (context, search) {
              final posts = search.filter(app.posts);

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
                          onTap: widget.onOpenProfile,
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
                            child: const Icon(
                              Icons.notifications_none,
                              size: 24,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 25),

                    const Text(
                      'Discover',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),

                    TextField(
                      controller: _searchController,
                      onChanged: (value) => context.read<SearchBloc>().add(
                        SearchQueryChanged(value),
                      ),
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Поиск',
                        prefixIcon: const Icon(Icons.search, size: 20),
                        suffixIcon: search.isActive
                            ? IconButton(
                                tooltip: 'Сбросить фильтр',
                                icon: const Icon(Icons.close, size: 18),
                                onPressed: () => context.read<SearchBloc>().add(
                                  const SearchCleared(),
                                ),
                              )
                            : null,
                        filled: true,
                        fillColor: const Color(0xFFF7F7F7),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    SizedBox(
                      height: 95,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: app.users.length + 1,
                        itemBuilder: (context, i) {
                          if (i == 0) return _addStory(context, app);
                          return _story(context, app.users[i - 1]);
                        },
                      ),
                    ),
                    const SizedBox(height: 20),

                    if (app.posts.isEmpty)
                      EmptyState(
                        icon: Icons.photo_library_outlined,
                        title: 'В Hive пока нет постов',
                        subtitle: 'Администратор может добавить пост',
                        actionLabel: app.canManagePosts
                            ? 'Добавить пост'
                            : null,
                        onAction: app.canManagePosts
                            ? () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const PostFormScreen(),
                                ),
                              )
                            : null,
                      )
                    else if (posts.isEmpty)
                      EmptyState(
                        icon: Icons.search_off,
                        title: 'Ничего не найдено',
                        subtitle:
                            'Общий фильтр «${search.query}» не совпал ни с одним '
                            'постом',
                        actionLabel: 'Сбросить фильтр',
                        onAction: () => context.read<SearchBloc>().add(
                          const SearchCleared(),
                        ),
                      )
                    else
                      ...posts.map(
                        (post) => Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: PostCard(
                            post: post,
                            onTap: () => _openPost(context, post),
                            onLike: () =>
                                context.read<AppBloc>().add(PostLiked(post)),
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _openPost(BuildContext context, Post post) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PostDetailScreen(postId: post.id)),
    );
  }

  Widget _addStory(BuildContext context, AppState app) => Padding(
    padding: const EdgeInsets.only(right: 14),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (!app.canManagePosts) {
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
                context.read<AppBloc>().add(const LoggedOut());
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
