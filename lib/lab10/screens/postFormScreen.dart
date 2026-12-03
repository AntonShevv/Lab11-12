import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/appBloc.dart';
import '../bloc/appEvent.dart';
import '../bloc/appState.dart';
import '../data/hiveService.dart';
import '../models/post.dart';
import '../widgets.dart';

class PostFormScreen extends StatefulWidget {
  final Post? post;

  const PostFormScreen({super.key, this.post});

  @override
  State<PostFormScreen> createState() => _PostFormScreenState();
}

class _PostFormScreenState extends State<PostFormScreen> {
  late final TextEditingController _description;
  late final TextEditingController _location;
  late final TextEditingController _likes;
  late final TextEditingController _shares;
  late final TextEditingController _comments;
  late String _imageAsset;

  bool get _isEdit => widget.post != null;

  @override
  void initState() {
    super.initState();
    final post = widget.post;
    _description = TextEditingController(text: post?.description ?? '');
    _location = TextEditingController(text: post?.location ?? '');
    _likes = TextEditingController(text: '${post?.likes ?? 0}');
    _shares = TextEditingController(text: '${post?.shares ?? 0}');
    _comments = TextEditingController(text: '${post?.comments ?? 0}');
    _imageAsset = post?.imageAsset ?? HiveService.imageAssets.first;
    context.read<AppBloc>().add(const FormResultConsumed());
  }

  @override
  void dispose() {
    _description.dispose();
    _location.dispose();
    _likes.dispose();
    _shares.dispose();
    _comments.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AppBloc, AppState>(
      listenWhen: (previous, current) =>
          previous.formStatus != current.formStatus,
      listener: (context, state) {
        if (state.formStatus == FormStatus.success) {
          context.read<AppBloc>().add(const FormResultConsumed());
          Navigator.pop(context);
          return;
        }
        if (state.formStatus == FormStatus.failure) {
          showAppSnack(context, state.formError ?? 'Не удалось сохранить пост');
          context.read<AppBloc>().add(const FormResultConsumed());
        }
      },
      child: BlocBuilder<AppBloc, AppState>(
        buildWhen: (previous, current) =>
            previous.formStatus != current.formStatus ||
            previous.currentUserId != current.currentUserId,
        builder: (context, app) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              title: Text(_isEdit ? 'Редактирование поста' : 'Новый пост'),
            ),
            body: !app.canManagePosts
                ? const EmptyState(
                    icon: Icons.lock_outline,
                    title: 'Недостаточно прав',
                    subtitle:
                        'Создавать и изменять посты могут только пользователи '
                        'с ролью администратора.',
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isEdit
                              ? 'Автор: ${widget.post!.authorName}'
                              : 'Автор: ${app.currentUser?.name ?? '—'}',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 18),
                        const _Label('Изображение'),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 96,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: HiveService.imageAssets.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 10),
                            itemBuilder: (context, i) {
                              final asset = HiveService.imageAssets[i];
                              final active = asset == _imageAsset;
                              return GestureDetector(
                                onTap: () =>
                                    setState(() => _imageAsset = asset),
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
                        const SizedBox(height: 22),
                        const _Label('Описание'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _description,
                          maxLines: 4,
                          decoration: _inputDecoration(
                            'Например: Nature\'s beauty is the best remedy…',
                          ),
                        ),
                        const SizedBox(height: 18),
                        const _Label('Локация'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _location,
                          decoration: _inputDecoration('Город, страна'),
                        ),
                        const SizedBox(height: 18),
                        const _Label('Счётчики'),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(child: _counterField('Лайки', _likes)),
                            const SizedBox(width: 10),
                            Expanded(child: _counterField('Репосты', _shares)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _counterField('Комменты', _comments),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: app.isSubmitting ? null : _save,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFF6B35),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            child: app.isSubmitting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    _isEdit
                                        ? 'Сохранить изменения'
                                        : 'Добавить',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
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

  Widget _counterField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: const Color(0xFFF7F7F7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: const Color(0xFFF7F7F7),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
  );

  void _save() {
    final description = _description.text.trim();
    final location = _location.text.trim();

    if (description.isEmpty || location.isEmpty) {
      showAppSnack(context, 'Заполните описание и локацию');
      return;
    }

    context.read<AppBloc>().add(
      PostSubmitted(
        description: description,
        location: location,
        imageAsset: _imageAsset,
        likes: int.tryParse(_likes.text.trim()) ?? 0,
        shares: int.tryParse(_shares.text.trim()) ?? 0,
        comments: int.tryParse(_comments.text.trim()) ?? 0,
        original: widget.post,
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;

  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
    );
  }
}
