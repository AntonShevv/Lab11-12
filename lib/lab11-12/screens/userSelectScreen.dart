import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/appBloc.dart';
import '../bloc/appEvent.dart';
import '../bloc/appState.dart';
import '../models/appUser.dart';
import '../widgets.dart';

class UserSelectScreen extends StatelessWidget {
  const UserSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Выберите пользователя',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 34),
              BlocBuilder<AppBloc, AppState>(
                buildWhen: (previous, current) =>
                    previous.users != current.users ||
                    previous.currentUserId != current.currentUserId,
                builder: (context, state) {
                  return Column(
                    children: [
                      ...state.users.map((user) => _UserTile(user: user)),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  final AppUser user;

  const _UserTile({required this.user});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.read<AppBloc>().add(UserSelected(user.id)),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFEDEDED)),
          ),
          child: Row(
            children: [
              AvatarImage(asset: user.avatarAsset, size: 54),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            user.name,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        RoleChip(role: user.role),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${user.handle} · ${user.bio}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Изменить роль',
                onPressed: () => _showRoleSheet(context),
                icon: const Icon(Icons.manage_accounts_outlined, size: 20),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  void _showRoleSheet(BuildContext context) {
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
            const SizedBox(height: 16),
            Text(
              'Роль: ${user.name}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ...UserRole.values.map(
              (role) => ListTile(
                title: Text(role.label),
                subtitle: Text(
                  role.canManagePosts
                      ? 'Может создавать, редактировать и удалять посты'
                      : 'Просмотр ленты и избранного',
                  style: const TextStyle(fontSize: 11),
                ),
                trailing: role == user.role
                    ? const Icon(Icons.check, color: Colors.deepOrange)
                    : null,
                onTap: () {
                  Navigator.pop(sheetContext);
                  BlocProvider.of<AppBloc>(context)
                      .add(UserRoleChanged(user.id, role));
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
