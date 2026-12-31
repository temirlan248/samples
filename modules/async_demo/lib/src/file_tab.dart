import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'file_reader.dart';

class FileTab extends StatefulWidget {
  const FileTab({super.key});

  @override
  State<FileTab> createState() => _FileTabState();
}

class _FileTabState extends State<FileTab> {
  static const _megabytes = 100;

  StreamSubscription<ReadProgress>? _subscription;
  bool _preparing = false;
  double? _progress;
  String _status = 'Файл $_megabytes МБ создастся во временной папке';

  Future<void> _start() async {
    setState(() {
      _preparing = true;
      _progress = null;
      _status = 'Создаём файл…';
    });
    try {
      final file = await createSampleFile(
        File('${Directory.systemTemp.path}/async_demo_sample.txt'),
        megabytes: _megabytes,
      );
      if (!mounted) return;
      _read(file);
    } on FileSystemException catch (error) {
      if (!mounted) return;
      setState(() => _status = 'Ошибка файла: ${error.message}');
    } finally {
      if (mounted) setState(() => _preparing = false);
    }
  }

  void _read(File file) {
    _subscription = readWithProgress(file).listen(
      (progress) => setState(() {
        _progress = progress.fraction;
        _status = 'Прочитано ${(progress.fraction * 100).round()}%';
      }),
      onError: (Object error) => setState(() {
        _subscription = null;
        _status = 'Ошибка чтения: $error';
      }),
      onDone: () => setState(() {
        _subscription = null;
        _status = 'Готово: файл прочитан целиком';
      }),
      cancelOnError: true,
    );
  }

  void _cancel() {
    unawaited(_subscription?.cancel());
    setState(() {
      _subscription = null;
      _status = 'Чтение отменено';
    });
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reading = _subscription != null;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 16,
        children: [
          Text(_status),
          LinearProgressIndicator(value: _preparing ? null : _progress ?? 0),
          FilledButton(
            onPressed: _preparing ? null : (reading ? _cancel : _start),
            child: Text(reading ? 'Отменить' : 'Прочитать файл'),
          ),
        ],
      ),
    );
  }
}
