import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/appBloc.dart';
import '../bloc/appEvent.dart';
import '../bloc/appState.dart';
import '../bloc/searchBloc.dart';
import '../bloc/searchEvent.dart';
import '../bloc/searchState.dart';
import '../models/post.dart';
import '../widgets.dart';
import 'postDetailScreen.dart';
import 'postFormScreen.dart';

class ManagePostsScreen extends StatelessWidget {
  const ManagePostsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppBloc, AppState>(
      buildWhen: (previous, current) =>
          previous.posts != current.posts ||
          previous.currentUserId != current.currentUserId,
      builder: (context, app) {
        if (!app.canManagePosts) {
          return const EmptyState(
            icon: Icons.lock_outline,
            title: 'Раздел только для администратора',
            subtitle: 'Смените пользователя на роль администратора',
          );
        }

        return BlocBuilder<SearchBloc, SearchState>(
          builder: (context, search) {
            final posts = search.filter(app.posts);

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Управление',
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            search.isActive
                                ? 'Найдено: ${posts.length} из ${app.posts.length}'
                                : 'Постов: ${posts.length}',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PostFormScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Добавить'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF6B35),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ],
                ),
                if (search.isActive) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.filter_alt_outlined,
                        size: 16,
                        color: Colors.deepOrange,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Фильтр из ленты: «${search.query}»',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.read<SearchBloc>().add(
                          const SearchCleared(),
                        ),
                        child: const Text('Сбросить'),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 18),
                if (posts.isEmpty)
                  EmptyState(
                    icon: Icons.note_add_outlined,
                    title: search.isActive
                        ? 'Под фильтр ничего не подошло'
                        : 'Пока нет ни одного поста',
                    subtitle: search.isActive
                        ? 'Сбросьте фильтр или измените запрос'
                        : 'Добавьте первую запись',
                    actionLabel: search.isActive
                        ? 'Сбросить фильтр'
                        : 'Добавить пост',
                    onAction: search.isActive
                        ? () => context.read<SearchBloc>().add(
                            const SearchCleared(),
                          )
                        : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PostFormScreen(),
                            ),
                          ),
                  )
                else
                  ...posts.map(
                    (post) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ManageTile(post: post),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class _ManageTile extends StatelessWidget {
  final Post post;

  const _ManageTile({required this.post});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PostDetailScreen(postId: post.id),
              ),
            ),
            child: SizedBox(
              width: 64,
              height: 64,
              child: AppImage(
                asset: post.imageAsset,
                borderRadius: BorderRadius.circular(14),
              ),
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
                  post.location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.grey, fontSize: 11),
                ),
                const SizedBox(height: 4),
                Text(
                  '${post.authorName} · ${post.likesLabel} лайков',
                  style: const TextStyle(color: Colors.grey, fontSize: 11),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Редактировать',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => PostFormScreen(post: post)),
            ),
            icon: const Icon(Icons.edit_outlined, size: 20),
          ),
          IconButton(
            tooltip: 'Удалить',
            onPressed: () => _confirmDelete(context),
            icon: const Icon(
              Icons.delete_outline,
              size: 20,
              color: Color(0xFFD32F2F),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Удалить пост?'),
        content: const Text('Данный пост будет удален'),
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
