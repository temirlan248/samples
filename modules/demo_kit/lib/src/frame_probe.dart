import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Измеряет самую долгую паузу между кадрами.
///
/// Тикер срабатывает на каждом кадре. Если поток с Dart-кодом занят,
/// кадров нет, и пауза до следующего срабатывания растёт.
class FrameProbe {
  FrameProbe(TickerProvider vsync) {
    _ticker = vsync.createTicker(_onTick)..start();
  }

  late final Ticker _ticker;
  final _sinceFrame = Stopwatch()..start();
  Duration _worst = Duration.zero;

  void _onTick(Duration _) {
    if (_sinceFrame.elapsed > _worst) _worst = _sinceFrame.elapsed;
    _sinceFrame.reset();
  }

  /// Выполняет [action] и возвращает его время и худшую паузу за это время.
  Future<FrameReport> measure(Future<void> Function() action) async {
    // Даём показать состояние «считаем», иначе его не будет видно.
    await SchedulerBinding.instance.endOfFrame;
    await SchedulerBinding.instance.endOfFrame;
    _worst = Duration.zero;
    _sinceFrame.reset();

    final total = Stopwatch()..start();
    await action();
    total.stop();

    // Пауза попадёт в отчёт только на следующем кадре.
    await SchedulerBinding.instance.endOfFrame;
    return FrameReport(total: total.elapsed, worstPause: _worst);
  }

  void dispose() => _ticker.dispose();
}

class FrameReport {
  const FrameReport({required this.total, required this.worstPause});

  final Duration total;
  final Duration worstPause;

  /// При 60 кадрах в секунду на кадр есть 16,7 мс.
  int get missedFrames {
    final frames = (worstPause.inMicroseconds / 16667).round() - 1;
    return frames < 0 ? 0 : frames;
  }

  /// Паузу до 100 мс человек почти не замечает.
  bool get isFrozen => worstPause.inMilliseconds > 100;
}

/// Строка с результатом одного замера.
class FrameReportTile extends StatelessWidget {
  const FrameReportTile({super.key, required this.name, required this.report});

  final String name;
  final FrameReport report;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = report.isFrozen ? colors.error : const Color(0xFF2E7D32);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        report.isFrozen ? Icons.ac_unit : Icons.check_circle,
        color: color,
      ),
      title: Text(name),
      subtitle: Text(
        'Расчёт: ${report.total.inMilliseconds} мс\n'
        'Экран стоял: ${report.worstPause.inMilliseconds} мс, '
        'пропущено кадров: ${report.missedFrames}',
        style: TextStyle(color: color),
      ),
    );
  }
}

/// Живой индикатор: пока кадры идут, он крутится.
class PulseIndicator extends StatelessWidget {
  const PulseIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      spacing: 16,
      children: [
        SizedBox.square(dimension: 32, child: CircularProgressIndicator()),
        Expanded(child: Text('Крутится, пока главный поток свободен')),
      ],
    );
  }
}
