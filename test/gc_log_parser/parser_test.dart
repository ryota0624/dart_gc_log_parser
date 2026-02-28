import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

/// テスト用のサンプルGCログ
const sampleLog = '''
main: hard_threshold=8796093022208MB, soft_threshold=70MB, idle_threshold=1MB, reason=initial
[ main         ,  StartCMark(   old space),    1,   0.55,   0.1,   0.0,   0.0,   0.5,   0.5, 0.0, 0.0,   38.8,   38.8,   39.3,   39.3,   0.0,   0.0,   0,   0,   0.0,    0.0, ]
main: hard_threshold=8796093022208MB, soft_threshold=33MB, idle_threshold=2MB, reason=loaded
[ main         ,   MarkSweep(    finalize),    2,   0.55,   4.4,   0.0,   0.0,   0.5,   0.5, 0.0, 0.0,   46.5,   46.3,   46.9,   46.8,   0.0,   0.0,   0,   0,  -0.0,   -0.1, ]
''';

/// テスト対象のCLIを実行し、標準出力を取得する
Future<List<Map<String, dynamic>>> runParserWithInput(String input) async {
  final process = await Process.start(
    'dart',
    ['run', 'bin/gc_log_parser.dart'],
    workingDirectory: Directory.current.path.contains('dart_gc_run')
        ? Directory.current.path
        : 'dart_gc_run',
    runInShell: true,
  );

  // 入力をパイプ
  process.stdin.write(input);
  await process.stdin.close();

  // 出力を取得
  final output = await process.stdout.transform(utf8.decoder).join();
  final lines = output
      .split('\n')
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList();

  // 各行をJSONとしてdecode
  return lines.map((l) => jsonDecode(l) as Map<String, dynamic>).toList();
}

void main() {
  test('configとgc_event両方を正しくパースできる', () async {
    final results = await runParserWithInput(sampleLog);

    expect(results.length, 4);

    // 1行目: config
    expect(results[0]['log_type'], 'config');
    expect(results[0]['isolate'], 'main');
    expect(results[0]['hard_threshold_mb'], 8796093022208);
    expect(results[0]['soft_threshold_mb'], 70);
    expect(results[0]['idle_threshold_mb'], 1);
    expect(results[0]['reason'], 'initial');

    // 2行目: gc_event
    expect(results[1]['log_type'], 'gc_event');
    expect(results[1]['isolate'], 'main');
    expect(results[1]['gc_type'], 'StartCMark');
    expect(results[1]['reason'], 'old space');
    expect(results[1]['gc_number'], 1);
    expect(results[1]['start_sec'], closeTo(0.55, 0.001));
    expect(results[1]['duration_ms'], closeTo(0.1, 0.001));
    expect(results[1]['new_gen']['used_before'], closeTo(0.0, 0.001));
    expect(results[1]['old_gen']['used_before'], closeTo(38.8, 0.001));

    // 3行目: config
    expect(results[2]['log_type'], 'config');
    expect(results[2]['reason'], 'loaded');

    // 4行目: gc_event
    expect(results[3]['log_type'], 'gc_event');
    expect(results[3]['gc_type'], 'MarkSweep');
    expect(results[3]['reason'], 'finalize');
    expect(results[3]['gc_number'], 2);
    expect(results[3]['duration_ms'], closeTo(4.4, 0.001));
    expect(results[3]['old_gen']['used_before'], closeTo(46.5, 0.001));
    expect(results[3]['old_gen']['used_after'], closeTo(46.3, 0.001));
  });
}
