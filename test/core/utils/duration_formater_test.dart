import 'package:flutter_test/flutter_test.dart';
import 'package:simple_elearning/core/utils/duration_formatter.dart';

void main() {
  test('format menit:detik untuk durasi di bawah satu jam', () {
    expect(formatDuration(Duration.zero), '0:00');
    expect(formatDuration(const Duration(seconds: 59)), '0:59');
    expect(formatDuration(const Duration(seconds: 596)), '9:56');
  });

  test('format jam:menit:detik untuk durasi satu jam atau lebih', () {
    expect(formatDuration(const Duration(hours: 1)), '1:00:00');
    expect(formatDuration(const Duration(seconds: 3725)), '1:02:05');
  });
}