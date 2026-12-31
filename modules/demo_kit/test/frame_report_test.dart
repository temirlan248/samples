import 'package:demo_kit/demo_kit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  FrameReport report(int milliseconds) => FrameReport(
    total: Duration.zero,
    worstPause: Duration(milliseconds: milliseconds),
  );

  test('обычный кадр: пропусков нет', () {
    expect(report(16).missedFrames, 0);
    expect(report(16).isFrozen, isFalse);
  });

  test('секунда без кадров', () {
    expect(report(1000).missedFrames, 59);
    expect(report(1000).isFrozen, isTrue);
  });
}
