import 'package:flutter/material.dart';

import '../data/hiveService.dart';
import '../widgets.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  final HiveService _service = HiveService.instance;

  String _correctKey = '…';
  WrongKeyResult? _wrongKeyResult;
  CompressionStats? _stats;
  String? _decompressed;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _stats = _service.lastCompression;
    _loadKeyPreview();
  }

  Future<void> _loadKeyPreview() async {
    final preview = await _service.correctKeyPreview();
    if (!mounted) return;
    setState(() => _correctKey = preview);
  }

  Future<void> _runWrongKeyDemo() async {
    setState(() => _running = true);
    final result = await _service.readWithWrongKey();
    if (!mounted) return;
    setState(() {
      _wrongKeyResult = result;
      _running = false;
    });
    showAppSnack(context, 'Боксы переоткрыты с правильным ключом');
  }

  Future<void> _compress() async {
    setState(() => _running = true);
    final stats = await _service.compressPosts();
    if (!mounted) return;
    setState(() {
      _stats = stats;
      _running = false;
    });
  }

  void _showDecompressed() {
    final json = _service.readCompressedSnapshot();
    if (json == null) {
      showAppSnack(context, 'Сначала сожмите данные');
      return;
    }
    final preview = json;
    setState(() => _decompressed = preview);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: _service.revision,
      builder: (context, _, _) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            title: const Text('Безопасность и данные'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
            children: [
              _sectionCard(
                title: 'Шифрование',
                children: [
                  const SizedBox(height: 14),
                  _infoRow('Ключ', _correctKey),
                  _infoRow('Хранилище ключа', _service.keyStorageLabel),
                  _infoRow('Постов', '${_service.postsBox.length}')
                ],
              ),
              const SizedBox(height: 16),
              _sectionCard(
                title: 'Второй ключ',
                children: [
                  const SizedBox(height: 14),
                  if (_wrongKeyResult != null) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _wrongKeyResult!.failed
                            ? const Color(0xFFFFF1F0)
                            : const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                _wrongKeyResult!.failed
                                    ? Icons.error_outline
                                    : Icons.check_circle_outline,
                                size: 18,
                                color: _wrongKeyResult!.failed
                                    ? const Color(0xFFD32F2F)
                                    : const Color(0xFF2E7D32),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _wrongKeyResult!.failed
                                      ? 'Данные недоступны'
                                      : 'Ключ подошёл',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _wrongKeyResult!.message,
                            style: const TextStyle(fontSize: 12, height: 1.4),
                          ),
                          const SizedBox(height: 10),
                          _infoRow(
                            'Правильный ключ',
                            _wrongKeyResult!.correctKeyPreview,
                          ),
                          _infoRow(
                            'Неправильный ключ',
                            _wrongKeyResult!.wrongKeyPreview,
                          ),
                          _infoRow(
                            'Прочитано записей',
                            '${_wrongKeyResult!.readableItems}',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: _running ? null : _runWrongKeyDemo,
                      label: const Text(
                        'Сгенерировать второй ключ и прочитать',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2C2C2C),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
              const SizedBox(height: 16),
              _sectionCard(
                title: 'Сжатие данных',
                children: [
                  const SizedBox(height: 14),
                  if (_stats != null) ...[
                    _infoRow('Исходный размер', _formatBytes(_stats!.rawBytes)),
                    _infoRow(
                      'После gzip',
                      _formatBytes(_stats!.compressedBytes),
                    ),
                    _infoRow('Записей', '${_stats!.items}'),
                  ] else
                    const Text(
                      'Сжатие ещё не выполнялось.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: ElevatedButton.icon(
                            onPressed: _running ? null : _compress,
                            label: const Text('Сжать'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFF6B35),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(22),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: OutlinedButton.icon(
                            onPressed: _showDecompressed,
                            label: const Text('Прочитать'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.black87,
                              side: const BorderSide(color: Color(0xFFE0E0E0)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(22),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_decompressed != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F7F7),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Распакованный снимок данных',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _decompressed!,
                            style: const TextStyle(fontSize: 11, height: 1.35),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
           
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes Б';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} КБ';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} МБ';
  }
}
