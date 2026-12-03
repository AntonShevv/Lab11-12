import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/hiveService.dart';
import '../models/post.dart';
import '../state/appState.dart';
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
  bool _saving = false;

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
    final allowed = context.select<AppState, bool>((s) => s.canManagePosts);
    final authorName = context.select<AppState, String?>(
      (s) => s.currentUser?.name,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(_isEdit ? 'Редактирование поста' : 'Новый пост'),
      ),
      body: !allowed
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
                        : 'Автор: ${authorName ?? '—'}',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 18),
                  const _Label('Изображение'),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 96,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: HiveService.imageAssets.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, i) {
                        final asset = HiveService.imageAssets[i];
                        final active = asset == _imageAsset;
                        return GestureDetector(
                          onTap: () => setState(() => _imageAsset = asset),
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
                      Expanded(child: _counterField('Комменты', _comments)),
                    ],
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF6B35),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: Text(
                        _saving
                            ? 'Сохранение…'
                            : _isEdit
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

  Future<void> _save() async {
    final description = _description.text.trim();
    final location = _location.text.trim();

    if (description.isEmpty || location.isEmpty) {
      showAppSnack(context, 'Заполните описание и локацию');
      return;
    }

    setState(() => _saving = true);
    final app = context.read<AppState>();
    final likes = int.tryParse(_likes.text.trim()) ?? 0;
    final shares = int.tryParse(_shares.text.trim()) ?? 0;
    final comments = int.tryParse(_comments.text.trim()) ?? 0;

    try {
      if (_isEdit) {
        final original = widget.post!;
        final gallery = [
          _imageAsset,
          ...original.gallery.where((a) => a != _imageAsset),
        ];
        await app.updatePost(
          original.copyWith(
            description: description,
            location: location,
            imageAsset: _imageAsset,
            likes: likes,
            shares: shares,
            comments: comments,
            gallery: gallery,
          ),
        );
      } else {
        await app.createPost(
          description: description,
          location: location,
          imageAsset: _imageAsset,
          likes: likes,
          shares: shares,
          comments: comments,
        );
      }
      if (!mounted) return;
      Navigator.pop(context);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      showAppSnack(context, '$error');
    }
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
