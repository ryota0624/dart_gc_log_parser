import 'dart:convert';
import 'dart:io';

void main(List<String> args) async {
  Stream<String> lineStream;

  // 標準入力がパイプでつながれている場合はstdinから、そうでなければファイルから読む
  if (!stdin.hasTerminal) {
    // 標準入力から
    lineStream = stdin.transform(utf8.decoder).transform(const LineSplitter());
  } else {
    // ファイルから
    final logFile = args.isNotEmpty ? args[0] : 'gc.log';
    final file = File(logFile);

    if (!await file.exists()) {
      stderr.writeln('File not found: $logFile');
      exit(1);
    }
    lineStream = file
        .openRead()
        .transform(utf8.decoder)
        .transform(const LineSplitter());
  }

  await for (final line in lineStream) {
    final trimmed = line.trim();
    if (trimmed.isEmpty) continue;

    // 設定変更や理由行: 例) main: hard_threshold=..., soft_threshold=..., idle_threshold=..., reason=...
    final configMatch = RegExp(
      r'^(\w+):\s*hard_threshold=(\d+)MB,\s*soft_threshold=(\d+)MB,\s*idle_threshold=(\d+)MB,\s*reason=([a-zA-Z0-9_]+)',
    ).firstMatch(trimmed);
    if (configMatch != null) {
      final json = {
        'log_type': 'config',
        'isolate': configMatch.group(1),
        'hard_threshold_mb': int.tryParse(configMatch.group(2) ?? ''),
        'soft_threshold_mb': int.tryParse(configMatch.group(3) ?? ''),
        'idle_threshold_mb': int.tryParse(configMatch.group(4) ?? ''),
        'reason': configMatch.group(5),
      };
      print(jsonEncode(json));
      continue;
    }

    // GCイベント行: [ main , StartCMark( old space), ... ]
    // カンマやスペースの揺れに強くするため、splitで分割してパース
    if (trimmed.startsWith('[') && trimmed.endsWith(']')) {
      // 末尾のカンマやスペースを除去し、中身だけ抜き出す
      final content = trimmed.substring(1, trimmed.length - 1).trim();
      // カンマ区切りで分割（複数スペースやタブも許容）
      final parts = content
          .split(RegExp(r',\s*'))
          .map((s) => s.trim())
          .toList();

      // 必要なフィールド数が揃っているか
      if (parts.length >= 22) {
        // 0: isolate, 1: "GCtype(reason)", 2: gc#, 3: start, 4: time, ...
        final gcTypeReason = RegExp(
          r'^([A-Za-z0-9]+)\(\s*([^)]+)\)$',
        ).firstMatch(parts[1]);
        if (gcTypeReason != null) {
          final json = {
            'log_type': 'gc_event',
            'isolate': parts[0],
            'gc_type': gcTypeReason.group(1),
            'reason': gcTypeReason.group(2),
            'gc_number': int.tryParse(parts[2]),
            'start_sec': double.tryParse(parts[3]),
            'duration_ms': double.tryParse(parts[4]),
            'new_gen': {
              'used_before': double.tryParse(parts[5]),
              'used_after': double.tryParse(parts[6]),
              'capacity_before': double.tryParse(parts[7]),
              'capacity_after': double.tryParse(parts[8]),
              'external_before': double.tryParse(parts[9]),
              'external_after': double.tryParse(parts[10]),
            },
            'old_gen': {
              'used_before': double.tryParse(parts[11]),
              'used_after': double.tryParse(parts[12]),
              'capacity_before': double.tryParse(parts[13]),
              'capacity_after': double.tryParse(parts[14]),
              'external_before': double.tryParse(parts[15]),
              'external_after': double.tryParse(parts[16]),
            },
            'store_buffer': {
              'before': int.tryParse(parts[17]),
              'after': int.tryParse(parts[18]),
            },
            'delta_used': {
              'new': double.tryParse(parts[19]),
              'old': double.tryParse(parts[20]),
            },
          };
          print(jsonEncode(json));
          continue;
        }
      }
    }

    // ヘッダー行やその他はスキップ
  }
}
